import 'dart:async';
import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

import 'package:island/chat/backend/chat_models.dart';
import 'package:island/chat/backend/chat_support_api.dart';
import 'package:island/chat/transport/chat_transport.dart';
import 'package:island/chat/transport/chat_provider.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/users_api.dart';

/// One page of history, newest first, in the shape the message sync service
/// expects from the old REST endpoint.
class ChatMessagePage {
  const ChatMessagePage({
    required this.messages,
    required this.totalCount,
    required this.hasMore,
  });

  final List<SnChatMessage> messages;
  final int totalCount;
  final bool hasMore;
}

/// The one chat backend: chat rooms, messages and membership, translated
/// into the shapes the Solar chat pipeline already consumes.
///
/// Everything the UI and sync services used to read from `/messager/chat/*`
/// goes through here, so the rest of the chat module stays unchanged.
class ChatBackend {
  ChatBackend(this._ref);

  final Ref _ref;
  final _logger = Logger('ChatBackend');

  /// Latest subscription rows from `get me what=sub`, keyed by topic.
  final Map<String, Map<String, dynamic>> _subs = {};

  /// `topic → uid → member json`, filled from subscriber rows.
  final Map<String, Map<String, Map<String, dynamic>>> _members = {};

  /// `topic → uids` currently online, from chat `pres` frames.
  final Map<String, Set<String>> _online = {};
  ChatTransport? _watchedClient;
  StreamSubscription<ChatEvent>? _clientEvents;

  /// `topic → highest seq` so pagination does not need a meta round trip.
  final Map<String, int> _maxSeq = {};

  ChatTransport get _client {
    final client = _ref.read(chatClientProvider).value;
    if (client == null) {
      throw StateError('聊天服务尚未登录');
    }
    return client;
  }

  String? get selfUid {
    final client = _ref.read(chatClientProvider).value;
    return client?.userId == null ? null : chatUid(client!.userId!);
  }

  /// Signed-in member's display name/avatar, used to label outgoing messages
  /// so other clients can show a name without a second lookup.
  String get selfName => _ref.read(chatSelfProfileProvider).name;
  String? get selfAvatar => _ref.read(chatSelfProfileProvider).avatar;

  // ── Rooms ────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> rooms() async {
    await _ensureClient();
    final client = _client;
    final meta = await client.meta('me', 'sub');
    final rows = meta?['sub'];
    if (rows is! List) return [for (final sub in _subs.values) sub];
    _subs.clear();
    _maxSeq.clear();
    for (final raw in rows.whereType<Map>()) {
      final sub = Map<String, dynamic>.from(raw);
      final topic = '${sub['topic'] ?? ''}';
      if (topic.isEmpty || topic == 'me') continue;
      _subs[topic] = sub;
      _maxSeq[topic] = _int(sub['seq']);
      _rememberSelf(sub, topic);
    }
    return [
      for (final sub in _subs.values) chatRoomJson(sub, selfUid: selfUid),
    ];
  }

  Future<Map<String, dynamic>?> room(String topic) async {
    await _ensureClient();
    final client = _client;
    try {
      final desc = await client.meta(topic, 'desc');
      final public = _asMap(desc?['public']) ?? {};
      final cached = _subs[topic] ?? {};
      final merged = <String, dynamic>{
        ...cached,
        'topic': topic,
        'public': {..._asMap(cached['public']) ?? {}, ...public},
        if (desc?['owner'] != null) 'owner': desc!['owner'],
      };
      _subs[topic] = merged;
      return chatRoomJson(merged, selfUid: selfUid);
    } catch (error) {
      _logger.info('describe $topic failed: $error');
      final cached = _subs[topic];
      return cached == null ? null : chatRoomJson(cached, selfUid: selfUid);
    }
  }

  /// Subscribes to the topic so its messages stream in. Idempotent on the
  /// server side.
  Future<void> subscribe(String topic) async {
    await _ensureClient();
    await _client.subscribe(topic, presence: true);
  }

  Future<void> unsubscribe(String topic) async {
    await _ensureClient();
    _online.remove(topic);
    await _client.leave(topic);
  }

  Future<void> deleteRoom(String topic) async {
    await _ensureClient();
    final meta = await _client.meta(topic, 'desc');
    await _client.deleteTopic(topic, hard: meta?['owner'] == selfUid);
    _subs.remove(topic);
    _members.remove(topic);
    _online.remove(topic);
  }

  // ── Members ──────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> members(String topic) async {
    await _ensureClient();
    final rows = await _client.subscribers(topic);
    final byUid = _members.putIfAbsent(topic, () => {});
    for (final sub in rows) {
      final member = chatMemberJson(sub, topic: topic, selfUid: selfUid);
      byUid['${member['id']}'] = member;
      final seq = _int(sub['seq']);
      if (seq > (_maxSeq[topic] ?? 0)) _maxSeq[topic] = seq;
    }
    await _enrichProfiles(topic, byUid.values);
    return byUid.values.toList(growable: false);
  }

  /// Members of [topic], reused from the last fetch when there is one.
  ///
  /// The @ picker calls this on every keystroke; refetching a large room per
  /// character would mean paging the whole member list again and again.
  Future<List<Map<String, dynamic>>> memberDirectory(String topic) async {
    final cached = _members[topic];
    if (cached != null && cached.isNotEmpty) {
      return cached.values.toList(growable: false);
    }
    return members(topic);
  }

  /// Whatever the directory already holds for [topic], without fetching.
  ///
  /// Used on the synchronous send path: a mention that cannot be resolved
  /// because the room was never opened simply notifies nobody.
  List<Map<String, dynamic>> memberDirectoryCached(String topic) =>
      _members[topic]?.values.toList(growable: false) ?? const [];

  /// Online members of [topic], from chat presence.
  Map<String, dynamic> onlineStatus(String topic) {
    final uids = _online[topic] ?? const <String>{};
    final names = <String>[];
    final accounts = <Map<String, dynamic>>[];
    for (final uid in uids) {
      final member = memberFor(topic, uid);
      final account = _asMap(member['account']) ?? const {};
      final name = '${member['nick'] ?? account['name'] ?? uid}';
      names.add(name);
      accounts.add({'id': uid, 'name': name, 'nick': name});
    }
    return {
      'online_count': uids.length,
      'online_user_names': names,
      'online_accounts': accounts,
    };
  }

  Map<String, dynamic> memberFor(String topic, String uid) {
    final normalized = chatUid(uid);
    return _members[topic]?[normalized] ??
        chatMemberJson(
          {'topic': topic, 'user': normalized, 'public': {}},
          topic: topic,
          selfUid: selfUid,
        );
  }

  Map<String, dynamic> selfMember(String topic) {
    final uid = selfUid;
    if (uid == null) {
      return chatMemberJson({'topic': topic, 'user': ''}, topic: topic);
    }
    final existing = _members[topic]?[uid];
    if (existing != null) return existing;
    final profile = _ref.read(chatSelfProfileProvider);
    return chatMemberJson(
      {
        'topic': topic,
        'user': uid,
        'public': {
          if (profile.name.isNotEmpty) 'fn': profile.name,
          if (profile.avatar != null) 'photo': {'ref': profile.avatar},
        },
      },
      topic: topic,
      selfUid: uid,
    );
  }

  /// Unread count of one topic, from the subscription's seq/read pair.
  int unreadOf(String topic) {
    final unread = unreadSeqFor(topic) - _int(_subs[topic]?['read']);
    return unread > 0 ? unread : 0;
  }

  /// Highest seq of [topic], the value a read receipt carries.
  int unreadSeqFor(String topic) =>
      _maxSeq[topic] ?? _int(_subs[topic]?['seq']);

  /// One realtime frame translated into the Solar message JSON shape.
  Map<String, dynamic> messageJsonFor(ChatMessage message) {
    if (message.seq > (_maxSeq[message.topic] ?? 0)) {
      _maxSeq[message.topic] = message.seq;
    }
    return chatMessageJson(
      message,
      memberFor: (uid) => memberFor(message.topic, uid),
    );
  }

  Future<Map<String, Map<String, dynamic>>> summaries() async {
    await _ensureClient();
    final rooms = <String, Map<String, dynamic>>{};
    for (final topic in _subs.keys) {
      final last = await _lastMessage(topic);
      final unread = unreadOf(topic);
      rooms[topic] = {
        'unread_count': unread,
        'has_unread': unread > 0,
        'last_message': last,
      };
    }
    return rooms;
  }

  // ── Messages ─────────────────────────────────────────────────────────────

  /// History page. `offset` counts back from the newest message, matching the
  /// old REST contract.
  Future<ChatMessagePage> fetchMessages(
    String topic, {
    required int offset,
    required int take,
  }) async {
    await _ensureClient();
    final client = _client;
    if (!_subs.containsKey(topic)) await rooms();
    final total = _maxSeq[topic];
    if (total == null || total <= 0) {
      // A topic opened by deep link before the subscription list was read:
      // page backwards without a seq bound and report what we saw.
      final raw = await client.history(topic, limit: offset + take);
      final page = raw.reversed.skip(offset).take(take).toList();
      return ChatMessagePage(
        messages: [for (final message in page) _toRemote(topic, message)],
        totalCount: raw.length,
        hasMore: raw.length >= offset + take,
      );
    }
    if (offset >= total) {
      return ChatMessagePage(
        messages: const [],
        totalCount: total,
        hasMore: false,
      );
    }
    final before = total - offset + 1;
    final raw = await client.history(topic, limit: take, before: before);
    final messages = [
      for (final message in raw.reversed)
        SnChatMessage.fromJson(
          chatMessageJson(message, memberFor: (uid) => memberFor(topic, uid)),
        ),
    ];
    return ChatMessagePage(
      messages: messages,
      totalCount: total,
      hasMore: offset + messages.length < total,
    );
  }

  /// Fetch all history newer than the sync boundary, paging by sequence so
  /// deleted messages do not make an offset skip over undelivered rows.
  Future<List<SnChatMessage>> messagesAfterTimestamp(
    String topic,
    int timestamp,
  ) async {
    await _ensureClient();
    final result = <SnChatMessage>[];
    int? before;
    while (true) {
      final page = await _client.history(topic, limit: 100, before: before);
      if (page.isEmpty) break;
      var oldestSequence = page.first.seq;
      var reachedBoundary = false;
      for (final message in page) {
        if (message.seq < oldestSequence) oldestSequence = message.seq;
        final remote = _toRemote(topic, message);
        if (remote.createdAt.millisecondsSinceEpoch < timestamp) {
          reachedBoundary = true;
        } else {
          result.add(remote);
        }
      }
      if (reachedBoundary || oldestSequence <= 1) break;
      if (before != null && oldestSequence >= before) {
        // Do not advance the global cursor past history we could not scan.
        throw StateError('Chat history cursor did not advance');
      }
      before = oldestSequence;
    }
    return result;
  }

  Future<SnChatMessage?> fetchMessage(String topic, String messageId) async {
    await _ensureClient();
    final row = await _client.message(messageId);
    return row == null ? null : _toRemote(topic, row);
  }

  Future<SnChatMessage?> fetchSequence(String topic, int seq) async {
    await _ensureClient();
    final rows = await _client.history(
      topic,
      since: seq,
      before: seq + 1,
      limit: 1,
    );
    return rows.isEmpty ? null : _toRemote(topic, rows.single);
  }

  Future<SnChatMessage> send(String topic, Map<String, dynamic> payload) async {
    await _ensureClient();
    final content = chatContentFromPayload(
      payload,
      senderName: selfName,
      senderAvatar: selfAvatar,
    );
    final message = await _client.send(topic, content);
    return _toRemote(topic, message, fallbackContent: content);
  }

  /// Creates a transient upload placeholder row that the sender finalizes
  /// into a real message once the attachments finish uploading. Requires the
  /// server's `chat_placeholder` capability.
  Future<SnChatMessage> createPlaceholder(String topic, String kind) async {
    await _ensureClient();
    final message = await _client.send(
      topic,
      chatContentFromPayload(
        {
          'type': 'placeholder',
          'content': '',
          'meta': {'placeholder_kind': kind},
        },
        senderName: selfName,
        senderAvatar: selfAvatar,
      ),
    );
    return _toRemote(topic, message);
  }

  /// Publishes an event row (reaction, pin, edit, delete…) as a message so
  /// other clients replay it through the same realtime pipeline.
  Future<SnChatMessage> sendEvent(
    String topic, {
    required String type,
    Map<String, dynamic> meta = const {},
    String content = '',
    String? clientMessageId,
    String? repliedMessageId,
    String? threadId,
    String? forwardedMessageId,
    List<Map<String, dynamic>> embeds = const [],
  }) {
    return send(topic, {
      'type': type,
      'content': content,
      'meta': meta,
      'client_message_id': ?clientMessageId,
      'replied_message_id': ?repliedMessageId,
      'thread_id': ?threadId,
      'forwarded_message_id': ?forwardedMessageId,
      if (embeds.isNotEmpty) 'embeds': embeds,
    });
  }

  Future<void> deleteMessage(String topic, String messageId) async {
    await _ensureClient();
    await _client.recall(messageId);
  }

  Future<List<Map<String, dynamic>>> messagesSince(
    String topic,
    int sinceSeq, {
    int limit = 200,
  }) async {
    await _ensureClient();
    final raw = await _client.history(topic, limit: limit, since: sinceSeq + 1);
    return [
      for (final message in raw)
        chatMessageJson(message, memberFor: (uid) => memberFor(topic, uid)),
    ];
  }

  bool acceptsStoredSession(String session) {
    final client = _ref.read(chatClientProvider).value;
    return client?.ownsSession(session) ?? false;
  }

  void acknowledgeStored(String room, int seq, String session) {
    final client = _ref.read(chatClientProvider).value;
    client?.acknowledge(room, seq, session);
  }

  void retryStored(String room, String session) {
    final client = _ref.read(chatClientProvider).value;
    client?.retryFromDurable(room, session);
  }

  void markRead(String topic, int seq) {
    final client = _ref.read(chatClientProvider).value;
    client?.markRead(topic, seq);
  }

  void markAllRead() {
    for (final entry in _subs.entries) {
      markRead(entry.key, _int(entry.value['seq']));
    }
  }

  void typing(String topic) {
    final client = _ref.read(chatClientProvider).value;
    client?.typing(topic);
  }

  Future<Map<String, dynamic>> createRoom({
    required String name,
    Map<String, dynamic>? public,
    Map<String, dynamic>? private,
    List<String> tags = const [],
  }) async {
    await _ensureClient();
    final ctrl = await _client.subscribe(
      'new',
      create: true,
      public: {'fn': name, ...?public},
      private: private,
    );
    final topic = ctrl.topic ?? '';
    if (tags.isNotEmpty && topic.isNotEmpty) {
      await _client.setDesc(topic, tags: tags);
    }
    final created = await room(topic);
    return created ?? chatRoomJson({'topic': topic}, selfUid: selfUid);
  }

  /// Opens (or creates) a direct chat with a chat user.
  Future<Map<String, dynamic>> directRoom(String uid) async {
    await _ensureClient();
    final peer = chatUid(uid);
    final subscribed = await _client.subscribe(peer, presence: true);
    final topic = subscribed.topic ?? peer;
    final created = await room(topic);
    return created ??
        chatRoomJson({'topic': topic, 'public': {}}, selfUid: selfUid);
  }

  Future<void> addMember(String topic, String uid) async {
    await _ensureClient();
    await _client.addSubscriber(topic, chatUid(uid));
  }

  Future<void> removeMember(String topic, String uid) async {
    await _ensureClient();
    await _client.removeSubscriber(topic, chatUid(uid));
  }

  Future<void> updateRoom(
    String topic, {
    String? name,
    String? description,
    bool? isPublic,
  }) async {
    await _ensureClient();
    await _client.setDesc(
      topic,
      public: {'fn': ?name, 'note': ?description, 'is_public': ?isPublic},
    );
    _subs[topic] = {
      ...?_subs[topic],
      'topic': topic,
      'public': {
        ...?_asMap(_subs[topic]?['public']),
        'fn': ?name,
        'note': ?description,
      },
    };
  }

  // ── Internals ────────────────────────────────────────────────────────────

  Future<void> _ensureClient() async {
    final client = await _ref.read(chatClientProvider.future);
    // The provider mints a new client after a reconnect; re-attach so presence
    // keeps flowing instead of listening to the dead connection.
    if (client != null && !identical(client, _watchedClient)) {
      _watchedClient = client;
      _online.clear();
      await _clientEvents?.cancel();
      _clientEvents = client.events.listen(_onClientEvent);
    }
  }

  /// Pulls LKM display names/avatars for chat uids and patches the cached
  /// member rows, so later messages reuse the enriched account.
  Future<void> _enrichProfiles(
    String topic,
    Iterable<Map<String, dynamic>> members,
  ) async {
    final uids = [
      for (final member in members) '${member['account_id'] ?? ''}',
    ];
    if (uids.isEmpty) return;
    try {
      final profiles = await _ref
          .read(chatSupportApiProvider)
          .resolveProfiles(uids);
      if (profiles.isEmpty) return;
      for (final member in members) {
        final uid = '${member['account_id'] ?? ''}';
        final profile = profiles[uid];
        if (profile == null) continue;
        final account =
            Map<String, dynamic>.from(_asMap(member['account']) ?? const {})
              ..['id'] = profile.accountId
              ..['name'] = profile.name
              ..['nick'] = profile.name;
        final profileMap = Map<String, dynamic>.from(
          _asMap(account['profile']) ?? const {},
        );
        if (profile.avatarUrl != null && profile.avatarUrl!.isNotEmpty) {
          profileMap['picture'] = {'id': '', 'url': profile.avatarUrl};
        }
        account['profile'] = profileMap;
        member['account'] = account;
        if (profile.name.isNotEmpty) member['nick'] = profile.name;
        _members[topic]?[uid] = member;
      }
    } catch (error) {
      _logger.info('profile enrichment failed: $error');
    }
  }

  void _onClientEvent(ChatEvent event) {
    if (event.kind == 'closed') {
      _online.clear();
      return;
    }
    if (event.kind == 'meta' && event.payload['topic'] == 'me') {
      final rows = event.payload['sub'];
      if (rows is List) {
        final active = <String>{};
        for (final raw in rows.whereType<Map>()) {
          final sub = Map<String, dynamic>.from(raw);
          final room = '${sub['topic'] ?? ''}';
          if (room.isEmpty) continue;
          active.add(room);
          _subs[room] = sub;
          _maxSeq[room] = _int(sub['seq']);
        }
        _subs.removeWhere((room, _) => !active.contains(room));
      }
      return;
    }
    if (event.kind == 'info' && event.payload['what'] == 'read') {
      if (event.payload['from'] == selfUid) {
        final room = '${event.payload['topic']}';
        final sub = _subs[room];
        if (sub != null && _int(event.payload['seq']) > _int(sub['read'])) {
          sub['read'] = _int(event.payload['seq']);
        }
      }
      return;
    }
    if (event.kind != 'pres') return;
    final topic = '${event.payload['topic'] ?? ''}';
    final src = '${event.payload['src'] ?? ''}';
    if (topic.isEmpty || src.isEmpty) return;
    final what = '${event.payload['what'] ?? ''}';
    final online = _online.putIfAbsent(topic, () => <String>{});
    switch (what) {
      case 'on':
        online.add(chatUid(src));
      case 'off':
        online.remove(chatUid(src));
    }
  }

  SnChatMessage _toRemote(
    String topic,
    ChatMessage message, {
    Map<String, dynamic>? fallbackContent,
  }) {
    final effective = message.content.isEmpty && fallbackContent != null
        ? ChatMessage(
            topic: message.topic,
            from: message.from.isEmpty ? (selfUid ?? '') : message.from,
            seq: message.seq,
            ts: message.ts,
            content: fallbackContent,
            id: message.id,
          )
        : message;
    return SnChatMessage.fromJson(
      chatMessageJson(effective, memberFor: (uid) => memberFor(topic, uid)),
    );
  }

  Future<Map<String, dynamic>?> _lastMessage(String topic) async {
    final max = _maxSeq[topic];
    if (max == null || max <= 0) return null;
    try {
      final raw = await _client.history(topic, limit: 1, before: max + 1);
      if (raw.isEmpty) return null;
      return chatMessageJson(
        raw.last,
        memberFor: (uid) => memberFor(topic, uid),
      );
    } catch (_) {
      return null;
    }
  }

  void _rememberSelf(Map<String, dynamic> sub, String topic) {
    final public = _asMap(sub['public']);
    if (public == null) return;
    final user = sub['user']?.toString();
    if (user == null) return;
    final existing = _members.putIfAbsent(topic, () => {});
    existing[chatUid(user)] = chatMemberJson(
      {...sub, 'user': user},
      topic: topic,
      selfUid: selfUid,
    );
  }
}

Map<String, dynamic>? _asMap(dynamic raw) {
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is String && raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
  return null;
}

int _int(dynamic raw, [int fallback = 0]) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse('${raw ?? ''}') ?? fallback;
}

/// The signed-in chat identity as other clients should see it.
class ChatSelfProfile {
  const ChatSelfProfile({required this.uid, required this.name, this.avatar});

  final String? uid;
  final String name;
  final String? avatar;
}

final chatBackendProvider = Provider<ChatBackend>(ChatBackend.new);

/// The signed-in chat uid, the identity chat rows compare against.
/// Awaits the identity instead of reading whatever is cached, for callers that
/// already run inside an async flow (a sync read sees `loading` in tests).
Future<String?> resolveChatSelfId(Ref ref) async {
  return (await ref.read(chatClientProvider.future))?.userId;
}

final chatSelfIdProvider = Provider<String?>((ref) {
  final client = ref.watch(chatClientProvider).value;
  final uid = client?.userId;
  return uid;
});

final chatSelfProfileProvider = Provider<ChatSelfProfile>((ref) {
  final client = ref.watch(chatClientProvider).value;
  final account = ref.watch(lkmMeProvider).value;
  final uid = client?.userId;
  final name = account?.displayName.trim() ?? '';
  return ChatSelfProfile(
    uid: uid == null ? null : chatUid(uid),
    name: name.isEmpty ? (uid ?? '我') : name,
    avatar: account == null
        ? null
        : userAvatarUrl(
            ref.watch(lkmServerUrlProvider),
            account.id,
            account.avatar,
          ),
  );
});
