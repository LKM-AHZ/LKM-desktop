import 'dart:async';

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

import 'package:island/chat/backend/chat_backend.dart';
import 'package:island/chat/backend/chat_models.dart';
import 'package:island/chat/backend/chat_support_api.dart';
import 'package:island/chat/tinode/tinode_provider.dart';
import 'package:island/core/network.dart';

/// A Dio client whose only job is the old `/messager/chat/*` REST surface,
/// answered from Tinode by [ChatBackend].
///
/// The chat module was written against that REST contract; keeping the same
/// paths and payload shapes here means the UI, sync services and local
/// database stay untouched while the transport changes underneath.
final chatApiProvider = Provider<Dio>((ref) {
  // Reuse the app client so URL overrides, logging and tests keep working;
  // only `/messager/chat` is answered here.
  final dio = ref.watch(apiClientProvider);
  if (dio.interceptors.whereType<ChatApiInterceptor>().isEmpty) {
    dio.interceptors.add(ChatApiInterceptor(ref));
  }
  return dio;
});

class _ApiResult {
  const _ApiResult(this.data, {this.headers});

  final dynamic data;
  final Map<String, Object?>? headers;
}

class ChatApiInterceptor extends Interceptor {
  ChatApiInterceptor(this._ref);

  final Ref _ref;

  ChatBackend get _backend => _ref.read(chatBackendProvider);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    if (!path.startsWith('/messager/chat')) {
      return handler.next(options);
    }
    // Signed-out (or tests without a chat transport): keep the original
    // network path so the old fixtures still answer.
    if (_ref.read(tinodeClientProvider).value == null) {
      return handler.next(options);
    }
    try {
      final result = await _handle(options);
      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: result.data,
          headers: result.headers == null
              ? null
              : Headers.fromMap({
                  for (final entry in result.headers!.entries)
                    entry.key: ['${entry.value}'],
                }),
        ),
      );
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 400,
            data: {'message': '$error'},
          ),
        ),
      );
    }
  }

  Future<_ApiResult> _handle(RequestOptions options) async {
    final method = options.method.toUpperCase();
    final path = options.path;
    final body = switch (options.data) {
      final Map value => Map<String, dynamic>.from(value),
      _ => const <String, dynamic>{},
    };

    if (path == '/messager/chat/messages/search' && method == 'GET') {
      final q = options.queryParameters;
      final result = await _ref
          .read(chatSupportApiProvider)
          .searchMessages(
            query: '${q['query'] ?? ''}',
            roomIds: switch (q['room_ids']) {
              final List list => [for (final v in list) '$v'],
              final String value when value.isNotEmpty => [value],
              _ => null,
            },
            sender: q['sender'] as String?,
            after: DateTime.tryParse('${q['after'] ?? ''}'),
            before: DateTime.tryParse('${q['before'] ?? ''}'),
            offset: int.tryParse('${q['offset'] ?? 0}') ?? 0,
            take: int.tryParse('${q['take'] ?? 20}') ?? 20,
          );
      return _ApiResult(result.items, headers: {'X-Total': '${result.total}'});
    }
    if (path == '/messager/chat/summary' && method == 'GET') {
      return _ApiResult(await _backend.summaries());
    }
    if (path == '/messager/chat/unread' && method == 'GET') {
      var total = 0;
      for (final room in await _backend.rooms()) {
        total += _backend.unreadOf('${room['id']}');
      }
      return _ApiResult(total);
    }
    if (path == '/messager/chat/read-all' && method == 'POST') {
      await _backend.rooms();
      _backend.markAllRead();
      return const _ApiResult(null);
    }
    if (path == '/messager/chat/invites' && method == 'GET') {
      return _ApiResult(await _listInvites());
    }
    if (path == '/messager/chat/rooms/sync' && method == 'POST') {
      final rooms = await _withMls(await _backend.rooms());
      final summaries = await _backend.summaries();
      return _ApiResult({
        'changes': [
          for (final room in rooms) {'room_id': room['id'], 'room': room},
        ],
        'summaries': [
          for (final entry in summaries.entries)
            {'room_id': entry.key, ...entry.value},
        ],
        'groups': await _ref.read(chatSupportApiProvider).listGroups(),
        'current_timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }
    if (path == '/messager/chat/sync' && method == 'POST') {
      return _ApiResult(await _globalSync(body));
    }
    if (path == '/messager/chat' && method == 'GET') {
      return _ApiResult(await _withMls(await _backend.rooms()));
    }
    if (path == '/messager/chat' && method == 'POST') {
      return _ApiResult(
        await _backend.createRoom(
          name: '${body['name'] ?? ''}',
          public: {
            if (body['description'] != null)
              'note': '${body['description']}',
            if (body['is_public'] != null)
              'is_public': body['is_public'] == true,
          },
        ),
      );
    }
    if (path == '/messager/chat/direct' && method == 'POST') {
      final accountId = '${body['related_user_id'] ?? body['account_id'] ?? ''}';
      final uid = await _ref.read(chatSupportApiProvider).resolveUid(accountId);
      if (uid == null) {
        throw StateError('对方尚未开通聊天');
      }
      return _ApiResult(await _backend.directRoom(tinodeBareUid(uid)));
    }
    if (path == '/messager/chat/messages/search' && method == 'GET') {
      // Cross-room full-text search needs a server index Tinode does not
      // expose; per-room search keeps working from the local database.
      return const _ApiResult([]);
    }
    if (path == '/messager/chat/groups') {
      final support = _ref.read(chatSupportApiProvider);
      if (method == 'GET') return _ApiResult(await support.listGroups());
      if (method == 'POST') return _ApiResult(await support.createGroup(body));
      return const _ApiResult(null);
    }
    if (path.startsWith('/messager/chat/groups/')) {
      final groupId = Uri.decodeComponent(
        path.substring('/messager/chat/groups/'.length),
      );
      final support = _ref.read(chatSupportApiProvider);
      if (method == 'PATCH') {
        return _ApiResult(await support.updateGroup(groupId, body));
      }
      if (method == 'DELETE') {
        await support.deleteGroup(groupId);
        return const _ApiResult(null);
      }
      return const _ApiResult(null);
    }
    final inviteCreateMatch = RegExp(
      r'^/messager/chat/invites/([^/]+)$',
    ).firstMatch(path);
    if (inviteCreateMatch != null && method == 'POST') {
      final roomId = Uri.decodeComponent(inviteCreateMatch.group(1)!);
      await _ref
          .read(chatSupportApiProvider)
          .createInvite(
            roomId: roomId,
            userId: '${body['related_user_id'] ?? ''}',
            roomName: body['room_name']?.toString(),
            role: (body['role'] as num?)?.toInt() ?? 0,
          );
      return const _ApiResult(null);
    }
    final inviteMatch = RegExp(
      r'^/messager/chat/invites/([^/]+)/(accept|decline)$',
    ).firstMatch(path);
    if (inviteMatch != null && method == 'POST') {
      final topic = Uri.decodeComponent(inviteMatch.group(1)!);
      final accept = inviteMatch.group(2) == 'accept';
      // Join first: if Tinode refuses the topic, the invite must stay pending
      // so the user can retry instead of losing it.
      if (accept && !_backend.usesAuthoritativeChat) await _backend.subscribe(topic);
      await _ref
          .read(chatSupportApiProvider)
          .respondInvite(topic, accept: accept);
      if (accept && _backend.usesAuthoritativeChat) await _backend.subscribe(topic);
      return const _ApiResult(null);
    }
    if (path.startsWith('/messager/chat/realtime/')) {
      return _ApiResult(await _handleRealtime(path, method));
    }
    if (path.startsWith('/messager/chat/accounts/me/status')) {
      return _ApiResult({
        'account_id': _backend.selfUid ?? '',
        'has_active_subscriptions': true,
        'has_any_web_socket_connection': true,
        'push_notifications_may_send_for_unsubscribed_rooms': false,
        'subscriptions': const [],
      });
    }

    final match = RegExp(
      r'^/messager/chat/([^/]+)(?:/(.*))?$',
    ).firstMatch(path);
    if (match == null) throw UnsupportedError('未知聊天接口 $path');
    final topic = Uri.decodeComponent(match.group(1)!);
    final rest = match.group(2) ?? '';

    if (rest.isEmpty) {
      switch (method) {
        case 'GET':
          final room = await _backend.room(topic);
          if (room == null) throw StateError('聊天室不存在');
          return _ApiResult((await _withMls([room])).first);
        case 'PATCH':
        case 'PUT':
          await _backend.updateRoom(
            topic,
            name: body['name']?.toString(),
            description: body['description']?.toString(),
            isPublic: body['is_public'] is bool
                ? body['is_public'] as bool
                : null,
          );
          final updated = await _backend.room(topic);
          return _ApiResult(
            updated == null ? const {} : (await _withMls([updated])).first,
          );
        case 'DELETE':
          await _backend.deleteRoom(topic);
          return const _ApiResult(null);
      }
    }

    if (rest == 'members' && method == 'GET') {
      return _ApiResult(
        await _withMemberStates(topic, await _backend.members(topic)),
      );
    }
    if (rest == 'members' && method == 'POST') {
      await _backend.subscribe(topic);
      return _ApiResult(_backend.selfMember(topic));
    }
    if (rest == 'members/me' && method == 'GET') {
      return _ApiResult(_backend.selfMember(topic));
    }
    if (rest == 'members/me' && method == 'POST') {
      await _backend.subscribe(topic);
      return _ApiResult(_backend.selfMember(topic));
    }
    if (rest == 'members/me' && method == 'DELETE') {
      await _backend.unsubscribe(topic);
      return const _ApiResult(null);
    }
    if (rest == 'members/online' && method == 'GET') {
      return _ApiResult(_backend.onlineStatus(topic));
    }
    if (rest == 'autocomplete') return const _ApiResult([]);
    if (rest == 'members/me/notify' || rest == 'members/me/profile') {
      final uid = _backend.selfUid;
      if (uid != null) {
        final support = _ref.read(chatSupportApiProvider);
        if (rest == 'members/me/notify' && method == 'PATCH') {
          await support.patchMemberState(topic, uid, {
            if (body.containsKey('notify_level'))
              'notify_level': body['notify_level'],
            if (body.containsKey('break_until'))
              'break_until': body['break_until'],
          });
        } else if (rest == 'members/me/profile' && method == 'PATCH') {
          await support.patchMemberState(topic, uid, {'nick': body['nick']});
        } else if (rest == 'members/me/profile' && method == 'DELETE') {
          await support.clearMemberNick(topic, uid);
        }
      }
      final self = _backend.selfMember(topic);
      return _ApiResult(await _withMemberStates(topic, [self]));
    }
    if (rest == 'mls/enable' && method == 'POST') {
      await _ref.read(chatSupportApiProvider).enableMls(topic);
      return const _ApiResult(null);
    }
    if (rest == 'devices/me/joined' && method == 'POST') {
      await _ref.read(chatSupportApiProvider).registerMlsDevice(
        roomId: topic,
        deviceId: '${body['mls_device_id'] ?? ''}',
        epoch: body['epoch'] is num ? (body['epoch'] as num).toInt() : 0,
      );
      return const _ApiResult(null);
    }
    final memberMatch = RegExp(
      r'^members/([^/]+)(?:/timeout)?$',
    ).firstMatch(rest);
    if (memberMatch != null && rest.endsWith('/timeout')) {
      final uid = memberMatch.group(1)!;
      final support = _ref.read(chatSupportApiProvider);
      if (method == 'POST') {
        await support.setTimeout(topic, uid, '${body['timeout_until']}');
        return const _ApiResult(null);
      }
      if (method == 'DELETE') {
        await support.clearTimeout(topic, uid);
        return const _ApiResult(null);
      }
    }
    if (memberMatch != null && method == 'DELETE') {
      await _backend.removeMember(topic, memberMatch.group(1)!);
      return const _ApiResult(null);
    }
    if (rest.endsWith('/group')) {
      await _ref.read(chatSupportApiProvider).setRoomGroup(
        topic,
        body['group_id']?.toString(),
      );
      return const _ApiResult(null);
    }

    if (rest == 'messages') {
      if (method == 'GET') {
        final offset =
            int.tryParse('${options.queryParameters['offset'] ?? 0}') ?? 0;
        final take =
            int.tryParse('${options.queryParameters['take'] ?? 20}') ?? 20;
        final page = await _backend.fetchMessages(
          topic,
          offset: offset,
          take: take,
        );
        return _ApiResult(
          [
            for (final message in page.messages)
              {...message.toJson(), 'room_sequence': _seqOf(message.id)},
          ],
          headers: {'x-total': page.totalCount},
        );
      }
      if (method == 'POST') {
        final sent = await _backend.send(topic, body);
        return _ApiResult(sent.toJson());
      }
    }

    if (rest == 'messages/voice' || rest == 'messages/placeholder') {
      throw UnsupportedError('语音与占位消息暂不可用');
    }

    final messageMatch = RegExp(
      r'^messages/([^/]+)(?:/(.*))?$',
    ).firstMatch(rest);
    if (messageMatch != null) {
      final messageId = Uri.decodeComponent(messageMatch.group(1)!);
      final sub = messageMatch.group(2) ?? '';
      if (sub.isEmpty) {
        switch (method) {
          case 'GET':
            final message = await _backend.fetchMessage(topic, messageId);
            if (message == null) throw StateError('消息不存在');
            return _ApiResult(message.toJson());
          case 'PATCH':
          case 'PUT':
            final updated = await _backend.sendEvent(
              topic,
              type: 'messages.update',
              content: '${body['content'] ?? ''}',
              meta: {
                'message_id': messageId,
                ...?(body['meta'] as Map?)?.cast<String, dynamic>(),
              },
            );
            return _ApiResult(updated.toJson());
          case 'DELETE':
            final deleted = await _backend.sendEvent(
              topic,
              type: 'messages.delete',
              meta: {'message_id': messageId},
            );
            await _backend.deleteMessage(topic, messageId);
            return _ApiResult(deleted.toJson());
        }
      }
      if (sub == 'reactions' && method == 'POST') {
        final attitude = body['attitude'];
        final symbol = '${body['symbol'] ?? ''}';
        final added = attitude is num ? attitude > 0 : true;
        final event = await _backend.sendEvent(
          topic,
          type: added ? 'messages.reaction.added' : 'messages.reaction.removed',
          meta: {
            'message_id': messageId,
            'symbol': symbol,
            'attitude': attitude,
          },
        );
        return _ApiResult(event.toJson());
      }
      if (sub == 'thread' && method == 'GET') {
        final page = await _backend.fetchMessages(topic, offset: 0, take: 200);
        return _ApiResult([
          for (final message in page.messages)
            if (message.threadId == messageId) message.toJson(),
        ]);
      }
    }

    if (rest == 'pins') {
      if (method == 'GET') {
        final includeExpired =
            options.queryParameters['include_expired'] == true ||
            '${options.queryParameters['include_expired']}' == 'true';
        try {
          final response = await _ref.read(accountDioProvider).get(
            '/chat/rooms/$topic/pins',
            queryParameters: {'include_expired': includeExpired},
          );
          return _ApiResult(response.data);
        } catch (_) {
          // LKM 置顶表不可用时退回事件重放，保持离线/旧部署可用。
          return _ApiResult(await _reconstructPins(topic));
        }
      }
      if (method == 'POST') {
        final messageId = '${body['message_id'] ?? ''}';
        // 服务端保留消息快照，读端不再受「最近 200 条事件」窗口限制。
        final snapshot = await _messageSnapshot(topic, messageId);
        try {
          await _ref.read(accountDioProvider).post(
            '/chat/rooms/$topic/pins',
            data: {
              'message_id': messageId,
              'expires_at': ?body['expires_at'],
              'message': ?snapshot,
            },
          );
        } catch (_) {
          // 即使 LKM 不可用，在线端仍从 Tinode 事件实时看到置顶。
        }
        await _backend.sendEvent(
          topic,
          type: 'messages.pinned',
          meta: {'message_id': messageId, ...body},
        );
        return const _ApiResult(null);
      }
    }
    if (rest.startsWith('pins/') && method == 'DELETE') {
      final pinId = rest.substring('pins/'.length);
      // 服务端 pin id 与 message_id 不同；删除返回值带回 message_id 供事件回填。
      var eventMessageId = pinId;
      try {
        final response = await _ref
            .read(accountDioProvider)
            .delete('/chat/rooms/$topic/pins/$pinId');
        final data = response.data;
        if (data is Map && data['message_id'] != null) {
          eventMessageId = '${data['message_id']}';
        }
      } catch (_) {
        // 旧部署的 pin id 就是 message id，事件照发。
      }
      await _backend.sendEvent(
        topic,
        type: 'messages.unpinned',
        meta: {'message_id': eventMessageId},
      );
      return const _ApiResult(null);
    }

    if (rest == 'sync' && method == 'POST') {
      return _ApiResult(await _roomSync(topic, body));
    }

    throw UnsupportedError('未知聊天接口 $path');
  }

  /// Old `/messager/chat/realtime/*` → LKM LiveKit call endpoints.
  Future<Object?> _handleRealtime(String path, String method) async {
    const prefix = '/messager/chat/realtime/';
    final parts = path
        .substring(prefix.length)
        .split('/')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;
    final roomId = Uri.decodeComponent(parts.first);
    final support = _ref.read(chatSupportApiProvider);
    if (parts.length == 1) {
      if (method == 'DELETE') {
        await support.endCall(roomId);
        return null;
      }
      return support.currentCall(roomId);
    }
    final action = parts[1];
    if (action == 'join') return support.joinCall(roomId);
    if (action == 'participants') return support.callParticipants(roomId);
    if (parts.length >= 3) {
      final uid = Uri.decodeComponent(parts[2]);
      switch (action) {
        case 'mute':
          await support.setCallMuted(roomId, uid, muted: true);
          return null;
        case 'unmute':
          await support.setCallMuted(roomId, uid, muted: false);
          return null;
        case 'kick':
          await support.kickCallParticipant(roomId, uid);
          return null;
        case 'invite':
          await support.inviteToCall(roomId, uid);
          return null;
      }
    }
    return null;
  }

  /// Overlays the LKM room-MLS flags onto Tinode rooms.
  Future<List<Map<String, dynamic>>> _withMls(
    List<Map<String, dynamic>> rooms,
  ) async {
    if (rooms.isEmpty) return rooms;
    try {
      final states = await _ref.read(chatSupportApiProvider).roomsMls();
      final byId = {for (final state in states) '${state['room_id']}': state};
      return [
        for (final room in rooms) _applyMls(room, byId['${room['id']}']),
      ];
    } catch (_) {
      return rooms;
    }
  }

  Map<String, dynamic> _applyMls(
    Map<String, dynamic> room,
    Map<String, dynamic>? state,
  ) {
    final mode = state?['encryption_mode'];
    if (state == null || mode is! num || mode <= 0) return room;
    return {
      ...room,
      'encryption_mode': mode.toInt(),
      'mls_group_id': state['mls_group_id'],
    };
  }

  /// Overlays LKM member state (notify / break / timeout / room nick).
  Future<List<Map<String, dynamic>>> _withMemberStates(
    String topic,
    List<Map<String, dynamic>> members,
  ) async {
    if (members.isEmpty) return members;
    try {
      final states = await _ref
          .read(chatSupportApiProvider)
          .memberStates(topic);
      final byUid = {for (final state in states) '${state['account_id']}': state};
      return [
        for (final member in members)
          _applyMemberState(member, byUid['${member['account_id']}']),
      ];
    } catch (_) {
      return members;
    }
  }

  Map<String, dynamic> _applyMemberState(
    Map<String, dynamic> member,
    Map<String, dynamic>? state,
  ) {
    if (state == null) return member;
    final notify = state['notify'];
    final nick = state['nick'];
    final account = member['account'];
    return {
      ...member,
      if (notify is num) 'notify': notify.toInt(),
      'break_until': state['break_until'] ?? member['break_until'],
      'timeout_until': state['timeout_until'] ?? member['timeout_until'],
      if (nick is String && nick.isNotEmpty) 'nick': nick,
      if (nick is String && nick.isNotEmpty && account is Map)
        'account': {
          ...Map<String, dynamic>.from(account),
          'nick': nick,
        },
    };
  }

  /// Backend invite rows → the `SnChatMember` shape the invites sheet reads.
  Future<List<Map<String, dynamic>>> _listInvites() async {
    final invites = await _ref.read(chatSupportApiProvider).listInvites();
    final out = <Map<String, dynamic>>[];
    for (final invite in invites) {
      final room =
          await _backend.room(invite.roomId) ??
          chatRoomJson({
            'topic': invite.roomId,
            'public': {'fn': invite.roomName ?? ''},
          }, selfUid: _backend.selfUid);
      final createdAt = invite.createdAt.toIso8601String();
      final inviter = invite.inviterName ?? invite.inviterId;
      out.add({
        'id': invite.id,
        'chat_room_id': invite.roomId,
        'chat_room': room,
        'account_id': invite.inviterId,
        'account': chatAccountJson(
          uid: invite.inviterId,
          name: inviter,
        ),
        'nick': invite.inviterName,
        'notify': 3,
        'joined_at': null,
        'leave_at': null,
        'confirmed_at': null,
        'break_until': null,
        'timeout_until': null,
        'chat_group_id': null,
        'chat_group': null,
        'last_read_at': null,
        'status': null,
        'created_at': createdAt,
        'updated_at': createdAt,
        'deleted_at': null,
      });
    }
    return out;
  }

  static int? _seqOf(String messageId) {
    final index = messageId.lastIndexOf(':');
    return index < 0 ? null : int.tryParse(messageId.substring(index + 1));
  }

  /// Finds the `SnChatMessage` JSON for [messageId] in the recent page, so a
  /// pin can carry its snapshot to the server-side pin store.
  Future<Map<String, dynamic>?> _messageSnapshot(
    String topic,
    String messageId,
  ) async {
    if (messageId.isEmpty) return null;
    try {
      final page = await _backend.fetchMessages(topic, offset: 0, take: 200);
      for (final message in page.messages) {
        if (message.id == messageId) return message.toJson();
      }
    } catch (_) {
      // 快照只是优化：找不到就让服务端只存 id。
    }
    return null;
  }

  /// Fallback: replays pin/unpin events from recent history into a pin set.
  ///
  /// 正常路径读 LKM 的 `chat_message_pins`；只有 LKM 不可用时才回退到 Tinode
  /// 事件重放。[fetchMessages] returns newest first, hence the reverse walk.
  Future<List<Map<String, dynamic>>> _reconstructPins(String topic) async {
    // ponytail: only the latest 200 rows are scanned, so a pin whose events
    // fall outside that window is invisible. Page deeper or keep a server-side
    // pin table if long-lived pins become common.
    final page = await _backend.fetchMessages(topic, offset: 0, take: 200);
    final messagesById = {
      for (final message in page.messages) message.id: message,
    };
    final pins = <String, Map<String, dynamic>>{};
    for (final event in page.messages.reversed) {
      final messageId = event.meta['message_id']?.toString();
      if (messageId == null || messageId.isEmpty) continue;
      if (event.type == 'messages.pinned') {
        final summary = messagesById[messageId];
        final expiresAt = _pinExpiresAt(event.meta['expires_at']);
        pins[messageId] = {
          'id': messageId,
          'message_id': messageId,
          'chat_room_id': topic,
          'pinned_by_member_id': event.senderId,
          'expires_at': ?expiresAt,
          'created_at': event.createdAt.toIso8601String(),
          'updated_at': event.updatedAt.toIso8601String(),
          if (summary != null) 'message': summary.toJson(),
        };
      } else if (event.type == 'messages.unpinned') {
        pins.remove(messageId);
      }
    }
    return pins.values.toList(growable: false);
  }

  /// Normalizes a pin expiry (epoch millis or ISO string) back to ISO, the
  /// shape [SnChatMessagePin.fromJson] expects.
  static String? _pinExpiresAt(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        raw.toInt(),
        isUtc: true,
      ).toIso8601String();
    }
    final value = raw.toString();
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toUtc().toIso8601String();
    final millis = int.tryParse(value);
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            millis,
            isUtc: true,
          ).toIso8601String();
  }

  Future<Map<String, dynamic>> _roomSync(
    String topic,
    Map<String, dynamic> body,
  ) async {
    final sequences = <int>[
      for (final value in (body['missing_sequences'] as List? ?? const []))
        if (int.tryParse('$value') case final int seq) seq,
    ];
    for (final range
        in (body['missing_sequence_ranges'] as List? ?? const [])) {
      if (range is! Map) continue;
      final start = int.tryParse('${range['start_sequence']}');
      final end = int.tryParse('${range['end_sequence']}');
      if (start == null || end == null) continue;
      for (var seq = start; seq <= end; seq++) {
        sequences.add(seq);
      }
    }
    final messages = <Map<String, dynamic>>[];
    for (final seq in sequences) {
      final found = await _backend.fetchMessage(topic, '$topic:$seq');
      if (found == null) continue;
      messages.add({...found.toJson(), 'room_sequence': seq});
    }
    return {
      'messages': messages,
      'current_timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Capture the boundary before fetching: a message arriving in an already
  /// scanned topic must remain eligible on the next pass.
  Future<Map<String, dynamic>> _globalSync(Map<String, dynamic> body) async {
    final cursor = int.tryParse('${body['last_sync_timestamp'] ?? 0}') ?? 0;
    final syncStartedAt = DateTime.now().millisecondsSinceEpoch;
    final rooms = await _backend.rooms();
    final messages = <SnChatMessage>[];
    for (final room in rooms) {
      messages.addAll(
        await _backend.messagesAfterTimestamp('${room['id']}', cursor),
      );
    }
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return {
      'messages': [for (final message in messages) message.toJson()],
      'current_timestamp': syncStartedAt,
      'total_count': messages.length,
    };
  }
}
