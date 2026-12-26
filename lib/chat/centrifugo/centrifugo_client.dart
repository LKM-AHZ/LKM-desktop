import 'dart:async';
import 'dart:convert';

import 'package:centrifuge/centrifuge.dart' as cf;
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/chat_cache_epoch.dart';
import 'package:island/chat/transport/chat_transport.dart';
import 'package:island/chat/transport/chat_device.dart';

/// Centrifugo delivers wakeups; ordered catch-up and all writes use PG REST.
class CentrifugoClient implements ChatTransport {
  CentrifugoClient({
    required this.endpoint,
    required this.api,
    cf.Client Function(String, cf.ClientConfig)? createClient,
    Future<String> Function()? deviceId,
  }) : _createClient =
           createClient ?? ((url, config) => cf.createClient(url, config)),
       _deviceId = deviceId ?? chatDeviceId;

  final cf.Client Function(String, cf.ClientConfig) _createClient;
  final Future<String> Function() _deviceId;

  final Uri endpoint;
  final ApiClient api;
  final _events = StreamController<ChatEvent>.broadcast();
  final _rooms = <String>{};
  final _subscriptions = <String, cf.Subscription>{};
  final _cursors = <String, int>{};
  final _durable = <String, int>{};
  final _acknowledged = <String, Set<int>>{};
  final _waiting = <String, Completer<void>>{};
  final _waitingSeq = <String, int>{};
  final _dirtyCursors = <String, int>{};
  String _sessionId = const Uuid().v4();
  int _cursorEpoch = 0;
  SharedPreferences? _preferences;
  Timer? _saveTimer;
  Future<void> _saves = Future<void>.value();
  final _present = <String, Map<String, Set<String>>>{};
  final _roomListeners = <String, List<StreamSubscription<dynamic>>>{};
  final _syncs = <String, Future<void>>{};
  final _syncAgain = <String>{};
  final _listeners = <StreamSubscription<dynamic>>[];
  cf.Client? _client;
  String? _connectionId;
  String? _uid;
  Timer? _heartbeat;
  bool _closed = false;
  bool _realtimeReady = false;
  Future<void>? _discovery;

  @override
  String? get userId => _uid;
  @override
  bool get isConnected => _client?.state == cf.State.connected;
  @override
  Stream<ChatEvent> get events => _events.stream;

  Future<String> _token() async {
    final data = _map(
      await api.post(
        '/auth/centrifugo/connect-token',
        body: {'device_id': await _deviceId()},
      ),
    );
    final account = data['account_id'] as String;
    if (_uid != null && _uid != account) {
      unawaited(close());
      throw StateError('Chat identity changed');
    }
    _uid = account;
    return data['token'] as String;
  }

  @override
  Future<String> connect(String accessToken) async {
    _preferences = await SharedPreferences.getInstance();
    await _preferences!.reload();
    _cursorEpoch = _preferences!.getInt(chatCacheEpochKey) ?? 0;
    final client = _createClient(
      endpoint.toString(),
      cf.ClientConfig(
        getToken: (_) => _token(),
        name: 'lkm-desktop',
        version: 'centrifugo-v1',
      ),
    );
    _client = client;
    _listeners.add(
      client.connecting.listen((_) {
        _connectionId = null;
        // Bound JWTs must never be re-used on a different connection. Removal
        // unregisters synchronously; SDK reconnect will see no old subscriptions.
        for (final sub in _subscriptions.values.toList()) {
          _background(client.removeSubscription(sub));
        }
        _subscriptions.clear();
        for (final listeners in _roomListeners.values) {
          for (final listener in listeners) {
            _background(listener.cancel());
          }
        }
        _roomListeners.clear();
        _present.clear();
        _emit(const ChatEvent('closed', {}));
      }),
    );
    _listeners.add(
      client.connected.listen((event) {
        _connectionId = event.client;
        _emit(const ChatEvent('connected', {}));
        _background(_discover());
      }),
    );
    _listeners.add(
      client.disconnected.listen((_) {
        _connectionId = null;
        _emit(const ChatEvent('closed', {}));
      }),
    );
    _listeners.add(
      client.publication.listen((event) {
        final data = _decode(event.data);
        final room = data['room_id']?.toString();
        // Room-level changes (announcement, mute-all, membership) are pushed to
        // each member's own channel. Surface them so an open room can refresh
        // instead of waiting for the next rebuild.
        if (data['event'] == 'room_changed' && room != null) {
          _emit(ChatEvent('room_changed', {'room_id': room}));
        }
        if (room != null && _rooms.contains(room)) _background(_sync(room));
        _background(_discover());
      }),
    );
    await client.connect();
    await client.ready().timeout(const Duration(seconds: 20));
    if (_closed) throw StateError('Chat session closed');
    _heartbeat = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isConnected) return;
      _background(_discover());
      final connection = _connectionId;
      if (connection != null) {
        _background(
          api
              .post('/chat/presence/heartbeat', body: {'client_id': connection})
              .then((_) {}),
        );
      }
    });
    return _uid!;
  }

  void _emit(ChatEvent event) {
    if (!_closed) _events.add(event);
  }

  void _background(Future<void> future) {
    unawaited(
      future.catchError((Object error) {
        // Report failure without advancing the room cursor; periodic discovery retries.
        _emit(const ChatEvent('sync_error', {}));
      }),
    );
  }

  Future<void> _discover() =>
      _discovery ??= _discoverRooms().whenComplete(() => _discovery = null);

  Future<void> _discoverRooms() async {
    final rows = _list(await api.get('/chat/rooms'));
    if (_closed || !isConnected) return;
    final active = {for (final row in rows) '${row['topic']}'};
    for (final removed in _rooms.difference(active).toList()) {
      await leave(removed);
    }
    for (final room in active) {
      _rooms.add(room);
      await _subscribeRoom(room);
      await _sync(room);
    }
    _emit(ChatEvent('meta', {'topic': 'me', 'sub': rows}));
  }

  Future<void> _subscribeRoom(String room) async {
    final client = _client;
    if (_closed || client == null || _connectionId == null) return;
    if (_subscriptions.containsKey(room)) return;
    final sub = client.newSubscription(
      'room:$room',
      cf.SubscriptionConfig(
        recoverable: true,
        positioned: true,
        joinLeave: true,
        getToken: (_) async {
          final connection = _connectionId;
          if (connection == null) throw StateError('Chat disconnected');
          final result = _map(
            await api.post(
              '/chat/rooms/${Uri.encodeComponent(room)}/subscription-token',
              body: {'client_id': connection},
            ),
          );
          return result['token'] as String;
        },
      ),
    );
    _subscriptions[room] = sub;
    final listeners = _roomListeners.putIfAbsent(room, () => []);
    listeners.add(
      sub.join.listen((event) {
        final uid = _decode(
          event.chanInfo ?? event.connInfo ?? [],
        )['account_id']?.toString();
        if (uid == null) return;
        _present
            .putIfAbsent(room, () => {})
            .putIfAbsent(uid, () => {})
            .add(event.client);
        _emit(ChatEvent('pres', {'topic': room, 'src': uid, 'what': 'on'}));
      }),
    );
    listeners.add(
      sub.leave.listen((event) {
        final uid = _decode(
          event.chanInfo ?? event.connInfo ?? [],
        )['account_id']?.toString();
        if (uid == null) return;
        final connections = _present[room]?[uid];
        connections?.remove(event.client);
        if (connections == null || connections.isEmpty) {
          _emit(ChatEvent('pres', {'topic': room, 'src': uid, 'what': 'off'}));
        }
      }),
    );
    listeners.add(
      sub.publication.listen((event) {
        final data = _decode(event.data);
        switch (data['event']) {
          case 'read':
            _emit(
              ChatEvent('info', {
                'topic': room,
                'what': 'read',
                'from': data['account_id'],
                'seq': data['seq'],
                'read_at': data['read_at'],
              }),
            );
          case 'typing':
            _emit(
              ChatEvent('info', {
                'topic': room,
                'what': 'kp',
                'from': data['account_id'],
              }),
            );
          default:
            _background(_sync(room));
        }
      }),
    );
    listeners.add(sub.subscribed.listen((_) => _background(_sync(room))));
    try {
      await sub.subscribe();
      await sub.ready().timeout(const Duration(seconds: 20));
      final snapshot = await sub.presence();
      final online = <String, Set<String>>{};
      for (final entry in snapshot.clients.entries) {
        final info = entry.value;
        final uid = _decode(
          info.chanInfo ?? info.connInfo ?? [],
        )['account_id']?.toString();
        if (uid != null) online.putIfAbsent(uid, () => {}).add(entry.key);
      }
      if (!identical(_subscriptions[room], sub)) return;
      _present[room] = online;
      for (final uid in online.keys) {
        _emit(ChatEvent('pres', {'topic': room, 'src': uid, 'what': 'on'}));
      }
    } catch (_) {
      if (identical(_subscriptions[room], sub)) {
        _subscriptions.remove(room);
        _roomListeners.remove(room);
      }
      for (final listener in listeners) {
        await listener.cancel();
      }
      await client.removeSubscription(sub);
      rethrow;
    }
  }

  Future<void> _sync(String room) {
    final running = _syncs[room];
    if (running != null) {
      _syncAgain.add(room);
      return running;
    }
    return _syncs.putIfAbsent(
      room,
      () => _catchUp(room).whenComplete(() => _syncs.remove(room)),
    );
  }

  @override
  void startRealtime() {
    _realtimeReady = true;
    _background(_discover());
  }

  Future<void> _catchUp(String room) async {
    if (!_realtimeReady) return;
    await _preferences?.reload();
    final epoch = _preferences?.getInt(chatCacheEpochKey) ?? 0;
    if (epoch != _cursorEpoch) {
      _cursorEpoch = epoch;
      _sessionId = const Uuid().v4();
      _cursors.clear();
      _durable.clear();
      _acknowledged.clear();
      _dirtyCursors.clear();
      for (final wait in _waiting.values) {
        if (!wait.isCompleted) {
          wait.completeError(StateError('Chat cache reset'));
        }
      }
    }
    final saved = _preferences?.getInt(_cursorKey(room)) ?? 0;
    _durable.putIfAbsent(room, () => saved);
    _cursors.putIfAbsent(room, () => saved);
    while (!_closed && _rooms.contains(room)) {
      _syncAgain.remove(room);
      final cursor = _cursors[room] ?? 0;
      final all = _map(
        await api.post(
          '/chat/sync',
          body: {
            'cursors': {room: cursor},
          },
        ),
      );
      final result = _map(all[room]);
      final rows = _list(result['messages']);
      for (final row in rows) {
        if (_closed || !_rooms.contains(room)) return;
        final seq = (row['seq'] as num).toInt();
        if (seq <= (_cursors[room] ?? 0)) continue;
        _emit(
          ChatEvent('data', {..._frame(row), 'transport_session': _sessionId}),
        );
        _cursors[room] = seq;
      }
      if (rows.isNotEmpty) {
        final target = _cursors[room]!;
        if ((_durable[room] ?? 0) < target) {
          final wait = Completer<void>();
          _waiting[room] = wait;
          _waitingSeq[room] = target;
          try {
            await wait.future.timeout(const Duration(seconds: 30));
          } catch (_) {
            _cursors[room] = _durable[room] ?? 0;
            _acknowledged.remove(room);
            rethrow;
          } finally {
            if (identical(_waiting[room], wait)) {
              _waiting.remove(room);
              _waitingSeq.remove(room);
            }
          }
        }
      }
      if (result['has_more'] != true) {
        if (_syncAgain.remove(room)) continue;
        return;
      }
      if ((_cursors[room] ?? 0) <= cursor) {
        throw StateError('Chat sync did not advance');
      }
    }
  }

  String _cursorKey(String room) {
    final scope = sha256.convert(utf8.encode('$endpoint|$_uid'));
    return 'lkm_chat_seq_v1:$scope:$_cursorEpoch:$room';
  }

  @override
  bool ownsSession(String session) => !_closed && session == _sessionId;

  /// Called only after the global message pipeline has committed the local row.
  @override
  void acknowledge(String room, int seq, String session) {
    if (_closed || session != _sessionId || seq <= (_durable[room] ?? 0)) {
      return;
    }
    final pending = _acknowledged.putIfAbsent(room, () => {});
    pending.add(seq);
    var cursor = _durable[room] ?? 0;
    while (pending.remove(cursor + 1)) {
      cursor++;
    }
    _durable[room] = cursor;
    _dirtyCursors[room] = cursor;
    if (cursor >= (_waitingSeq[room] ?? 0)) {
      final wait = _waiting[room];
      if (wait != null && !wait.isCompleted) wait.complete();
    }
    _saveTimer ??= Timer(const Duration(milliseconds: 100), () {
      _saveTimer = null;
      _flushCursors();
    });
  }

  @override
  void retryFromDurable(String room, String session) {
    if (_closed || session != _sessionId) return;
    _cursors[room] = _durable[room] ?? 0;
    _acknowledged.remove(room);
    final wait = _waiting[room];
    if (wait != null && !wait.isCompleted) {
      wait.completeError(StateError('Local chat persistence failed'));
    }
  }

  void _flushCursors() {
    final values = {
      for (final entry in _dirtyCursors.entries)
        _cursorKey(entry.key): entry.value,
    };
    _dirtyCursors.clear();
    _saves = _saves
        .then((_) async {
          for (final entry in values.entries) {
            await _preferences?.setInt(entry.key, entry.value);
          }
        })
        .catchError((Object error) {
          // The DB is already durable. A failed preferences write replays old rows
          // after restart; it must never skip an uncommitted message.
          _emit(const ChatEvent('sync_error', {}));
        });
  }

  @override
  Future<ChatCommandResult> subscribe(
    String topic, {
    bool create = false,
    Map<String, dynamic>? public,
    Map<String, dynamic>? private,
    int historyLimit = 0,
    bool presence = false,
  }) async {
    if (create || topic == 'new' || topic.startsWith('usr')) {
      final room = _map(
        await api.post(
          '/chat/rooms',
          body: {
            'public': public ?? {},
            if (topic.startsWith('usr')) 'peer_id': topic,
          },
        ),
      );
      topic = room['topic'] as String;
    } else {
      await api.post('/chat/rooms/${Uri.encodeComponent(topic)}/join');
    }
    _rooms.add(topic);
    await _subscribeRoom(topic);
    await _sync(topic);
    return _ok(topic);
  }

  @override
  Future<ChatMessage> send(String topic, Map<String, dynamic> content) async {
    final key = content['x_client_message_id']?.toString();
    final type = content['x_type']?.toString() ?? 'text';
    final row = _map(
      await api.post(
        '/chat/rooms/${Uri.encodeComponent(topic)}/messages',
        body: {
          'client_msg_id': type.startsWith('messages.')
              ? 'event:${sha256.convert(utf8.encode(jsonEncode(content)))}'
              : (key == null || key.isEmpty ? const Uuid().v4() : key),
          'kind': type.startsWith('messages.') ? 'edit' : 'message',
          'payload': content,
        },
      ),
    );
    return ChatMessage.fromJson(topic, _frame(row));
  }

  @override
  Future<ChatMessage?> message(String messageId) async {
    final row = _map(
      await api.get('/chat/messages/${Uri.encodeComponent(messageId)}'),
    );
    return ChatMessage.fromJson('${row['room_id']}', _frame(row));
  }

  @override
  Future<void> recall(String messageId) async {
    await api.post('/chat/messages/${Uri.encodeComponent(messageId)}/recall');
  }

  @override
  Future<List<ChatMessage>> history(
    String topic, {
    int limit = 100,
    int? before,
    int? since,
  }) async {
    final rows = _list(
      await api.get(
        '/chat/rooms/${Uri.encodeComponent(topic)}/messages',
        query: {
          'limit': limit,
          'before_seq': ?before,
          if (since != null) 'after_seq': since - 1,
        },
      ),
    );
    final result = [
      for (final row in rows) ChatMessage.fromJson(topic, _frame(row)),
    ];
    result.sort((a, b) => a.seq.compareTo(b.seq));
    return result;
  }

  @override
  Future<Map<String, dynamic>?> meta(String topic, String what) async {
    if (topic == 'me') return {'sub': await api.get('/chat/rooms')};
    if (what == 'sub') return {'sub': await subscribers(topic)};
    return _map(await api.get('/chat/rooms/${Uri.encodeComponent(topic)}'));
  }

  @override
  Future<List<Map<String, dynamic>>> subscribers(String topic) async {
    // 服务端成员接口是分页的（默认 100/页，上限 500）。一次性只取第一页会让
    // 大群的成员列表、@ 选择器都只看到前 100 个人，所以这里翻到底。
    const take = 500;
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final page = _list(
        await api.get(
          '/chat/rooms/${Uri.encodeComponent(topic)}/members',
          query: {'offset': offset, 'take': take},
        ),
      );
      rows.addAll(page);
      if (page.length < take) break;
      offset += page.length;
    }
    for (final member in rows) {
      _emit(
        ChatEvent('pres', {
          'topic': topic,
          'src': member['user'],
          'what': member['online'] == true ? 'on' : 'off',
        }),
      );
    }
    return rows;
  }

  @override
  Future<ChatCommandResult> setDesc(
    String topic, {
    Map<String, dynamic>? public,
    Map<String, dynamic>? private,
    List<String>? tags,
  }) async {
    await api.patch(
      '/chat/rooms/${Uri.encodeComponent(topic)}',
      body: {
        'public': {...?public, 'tags': ?tags},
      },
    );
    return _ok(topic);
  }

  @override
  Future<ChatCommandResult> addSubscriber(
    String topic,
    String userId, {
    String mode = 'JRWPAS',
  }) async {
    await api.put(
      '/chat/rooms/${Uri.encodeComponent(topic)}/members/${Uri.encodeComponent(userId)}',
    );
    return _ok(topic);
  }

  @override
  Future<ChatCommandResult> removeSubscriber(
    String topic,
    String userId,
  ) async {
    await api.delete(
      '/chat/rooms/${Uri.encodeComponent(topic)}/members/${Uri.encodeComponent(userId)}',
    );
    return _ok(topic);
  }

  @override
  Future<ChatCommandResult> deleteTopic(
    String topic, {
    bool hard = false,
  }) async {
    await api.delete(
      '/chat/rooms/${Uri.encodeComponent(topic)}',
      query: {'hard': hard},
    );
    return leave(topic);
  }

  @override
  Future<ChatCommandResult> leave(String topic) async {
    _rooms.remove(topic);
    _present.remove(topic);
    for (final listener
        in _roomListeners.remove(topic) ?? <StreamSubscription<dynamic>>[]) {
      await listener.cancel();
    }
    final sub = _subscriptions.remove(topic);
    if (sub != null) await _client?.removeSubscription(sub);
    return _ok(topic);
  }

  @override
  void markRead(String topic, int seq) => _background(
    api
        .post(
          '/chat/rooms/${Uri.encodeComponent(topic)}/read',
          body: {'seq': seq},
        )
        .then((_) {}),
  );
  @override
  void typing(String topic) => _background(
    api.post('/chat/rooms/${Uri.encodeComponent(topic)}/typing').then((_) {}),
  );

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _heartbeat?.cancel();
    _saveTimer?.cancel();
    _flushCursors();
    await _saves;
    for (final wait in _waiting.values) {
      if (!wait.isCompleted) wait.complete();
    }
    for (final listeners in _roomListeners.values) {
      for (final listener in listeners) {
        await listener.cancel();
      }
    }
    _roomListeners.clear();
    for (final listener in _listeners) {
      await listener.cancel();
    }
    await _client?.close();
    await _events.close();
  }

  static ChatCommandResult _ok(String topic) =>
      ChatCommandResult(code: 200, text: 'ok', topic: topic);
  static Map<String, dynamic> _map(Object? raw) =>
      raw is Map ? Map<String, dynamic>.from(raw) : {};
  static List<Map<String, dynamic>> _list(Object? raw) => raw is List
      ? [for (final row in raw.whereType<Map>()) Map<String, dynamic>.from(row)]
      : [];
  static Map<String, dynamic> _decode(List<int> data) {
    try {
      return _map(jsonDecode(utf8.decode(data)));
    } catch (_) {
      return {};
    }
  }

  static Map<String, dynamic> _frame(Map<String, dynamic> row) => {
    'mid': row['id'],
    'topic': row['room_id'],
    'from': row['sender_id'],
    'seq': row['seq'],
    'ts': row['created_at'],
    'content': row['deleted_at'] != null
        ? {
            'x_type': 'messages.delete',
            'x_meta': {'message_id': row['id']},
          }
        : row['payload'],
  };
}
