import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';

/// A pending room invitation from the LKM backend.
class ChatInvite {
  const ChatInvite({
    required this.id,
    required this.roomId,
    required this.inviterId,
    required this.role,
    required this.createdAt,
    this.roomName,
    this.inviterName,
  });

  final String id;
  final String roomId;
  final String inviterId;
  final int role;
  final DateTime createdAt;
  final String? roomName;
  final String? inviterName;
}

/// One LKM account resolved from a chat uid.
class ChatProfile {
  const ChatProfile({
    required this.chatUid,
    required this.accountId,
    required this.name,
    this.username,
    this.avatarUrl,
  });

  final String chatUid;
  final String accountId;
  final String name;
  final String? username;
  final String? avatarUrl;
}

/// LKM-side chat business endpoints (identity, invites, reports).
///
/// The chat backend carries messages/rooms; these calls cover what only the LKM backend
/// knows: which account a chat uid belongs to, and the approval queue.
class ChatSupportApi {
  ChatSupportApi(this._client);

  final ApiClient _client;

  Future<List<SnAccount>> searchAccounts(String query) async {
    if (query.trim().isEmpty) return const [];
    final data = await _client.get(
      '/chat/users/search',
      query: {'query': query},
    );
    if (data is! List) return const [];
    return [
      for (final row in data.whereType<Map>())
        SnAccount.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  Future<String?> resolveUid(String accountId) async {
    final data = await _client.post(
      '/chat/uids/resolve',
      body: {
        'account_ids': [accountId],
      },
    );
    if (data is! List) return null;
    for (final row in data.whereType<Map>()) {
      if ('${row['account_id']}' != accountId) continue;
      final uid = row['chat_uid'];
      return uid is String && uid.isNotEmpty ? uid : null;
    }
    return null;
  }

  Future<Map<String, ChatProfile>> resolveProfiles(List<String> uids) async {
    final unique = {
      for (final uid in uids)
        if (uid.isNotEmpty) uid,
    }.toList();
    if (unique.isEmpty) return const {};
    final data = await _client.post(
      '/chat/profiles/resolve',
      body: {'chat_uids': unique},
    );
    if (data is! List) return const {};
    return {
      for (final row in data.whereType<Map>())
        if (row['chat_uid'] is String)
          row['chat_uid'] as String: ChatProfile(
            chatUid: row['chat_uid'] as String,
            accountId: '${row['account_id']}',
            name: '${row['name'] ?? row['username'] ?? ''}',
            username: row['username'] as String?,
            avatarUrl: row['avatar_url'] as String?,
          ),
    };
  }

  /// 上报本地已解密的明文消息到服务端搜索索引（E2EE 消息跳过）。幂等 upsert，
  /// 失败不应影响消息同步。
  Future<void> indexMessages(List<SnChatMessage> messages) async {
    final rows = [
      for (final message in messages)
        if (message.encryptionMeta == null &&
            (message.content?.trim().isNotEmpty ?? false))
          {
            'room_id': message.chatRoomId,
            'message_id': message.id,
            'sender_uid': message.senderId,
            'content': message.content,
            'sent_at': message.createdAt.toUtc().toIso8601String(),
            'message': message.toJson(),
          },
    ];
    for (var i = 0; i < rows.length; i += 200) {
      final end = i + 200 > rows.length ? rows.length : i + 200;
      await _client.post(
        '/chat/messages/index',
        body: {'messages': rows.sublist(i, end)},
      );
    }
  }

  /// 跨房间消息搜索（按房间分组返回原始消息 JSON + 总数）。
  Future<({List<Map<String, dynamic>> items, int total})> searchMessages({
    required String query,
    List<String>? roomIds,
    String? sender,
    DateTime? after,
    DateTime? before,
    int offset = 0,
    int take = 20,
  }) async {
    final page = await _client.getPage<Map<String, dynamic>>(
      '/chat/messages/search',
      query: {
        'query': query,
        'offset': offset,
        'take': take,
        if (roomIds != null && roomIds.isNotEmpty) 'room_ids': roomIds,
        if (sender != null && sender.isNotEmpty) 'sender': sender,
        if (after != null) 'after': after.toUtc().toIso8601String(),
        if (before != null) 'before': before.toUtc().toIso8601String(),
      },
      parseItem: (row) => row,
    );
    return (items: page.items, total: page.total);
  }

  Future<List<ChatInvite>> listInvites() async {
    final data = await _client.get('/chat/invites');
    if (data is! List) return const [];
    return [
      for (final row in data.whereType<Map>())
        ChatInvite(
          id: '${row['id']}',
          roomId: '${row['room_id']}',
          inviterId: '${row['inviter_id']}',
          role: row['role'] is num ? (row['role'] as num).toInt() : 0,
          createdAt:
              DateTime.tryParse('${row['created_at']}')?.toUtc() ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
          roomName: row['room_name'] as String?,
          inviterName: row['inviter_name'] as String?,
        ),
    ];
  }

  Future<void> createInvite({
    required String roomId,
    required String userId,
    String? roomName,
    int role = 0,
  }) async {
    await _client.post(
      '/chat/invites',
      body: {
        'room_id': roomId,
        'user_id': userId,
        'role': role,
        'room_name': roomName,
      },
    );
  }

  Future<void> respondInvite(String roomId, {required bool accept}) async {
    await _client.post(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/invites/'
      '${accept ? 'accept' : 'decline'}',
    );
  }

  Future<void> reportMessage({
    required String roomId,
    required String messageId,
    required String reason,
    String? detail,
  }) async {
    await _client.post(
      '/chat/reports',
      body: {
        'room_id': roomId,
        'message_id': messageId,
        'reason': reason,
        if (detail != null && detail.isNotEmpty) 'detail': detail,
      },
    );
  }

  /// Marks the room as MLS-encrypted; the room JSON then carries
  /// `encryption_mode = 3`.
  Future<void> enableMls(String roomId) async {
    await _client.post('/chat/rooms/${Uri.encodeComponent(roomId)}/mls/enable');
  }

  /// Registers this MLS device as a member of the room's group so the server
  /// can fan out future commits to it.
  Future<void> registerMlsDevice({
    required String roomId,
    required String deviceId,
    required int epoch,
  }) async {
    await _client.post(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/devices/me/joined',
      body: {'mls_device_id': deviceId, 'epoch': epoch},
    );
  }

  /// Resolves display profiles by LKM account id (chat sender repair).
  Future<Map<String, ChatProfile>> resolveProfilesByAccountIds(
    List<String> accountIds,
  ) async {
    final unique = {
      for (final id in accountIds)
        if (id.isNotEmpty) id,
    };
    if (unique.isEmpty) return const {};
    final data = await _client.post(
      '/chat/profiles/resolve',
      body: {'account_ids': unique.toList()},
    );
    if (data is! List) return const {};
    return _profilesById(data, (row) => '${row['account_id']}');
  }

  // ── Room groups ─────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> listGroups() async {
    final data = await _client.get('/chat/groups');
    return [
      for (final row in (data is List ? data : const []))
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  Future<Map<String, dynamic>> createGroup(Map<String, Object?> body) async {
    final data = await _client.post('/chat/groups', body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateGroup(
    String groupId,
    Map<String, Object?> body,
  ) async {
    final data = await _client.patch(
      '/chat/groups/${Uri.encodeComponent(groupId)}',
      body: body,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteGroup(String groupId) async {
    await _client.delete('/chat/groups/${Uri.encodeComponent(groupId)}');
  }

  Future<void> setRoomGroup(String roomId, String? groupId) async {
    await _client.patch(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/group',
      body: {'group_id': groupId},
    );
  }

  // ── Member state / timeout / MLS ────────────────────────────────────────
  Future<List<Map<String, dynamic>>> memberStates(String roomId) async {
    final data = await _client.get(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/state',
    );
    return [
      for (final row in (data is List ? data : const []))
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  Future<Map<String, dynamic>> patchMemberState(
    String roomId,
    String uid,
    Map<String, Object?> body,
  ) async {
    final data = await _client.patch(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/state',
      body: body,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> clearMemberNick(String roomId, String uid) async {
    await _client.delete(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/nick',
    );
  }

  Future<void> setTimeout(String roomId, String uid, String untilIso) async {
    await _client.post(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/timeout',
      body: {'timeout_until': untilIso},
    );
  }

  Future<void> clearTimeout(String roomId, String uid) async {
    await _client.delete(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/timeout',
    );
  }

  /// Promotes [uid] to admin or demotes them back to member. Owner-only.
  Future<void> setMemberRole(String roomId, String uid, SnChatRole role) async {
    await _client.patch(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/role',
      body: {'role': role.name},
    );
  }

  /// Hands the room to [uid]; the previous owner stays on as an admin.
  Future<void> transferOwnership(String roomId, String uid) async {
    await _client.post(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/members/'
      '${Uri.encodeComponent(uid)}/transfer',
    );
  }

  /// Publishes (or, with an empty string, withdraws) the room announcement.
  /// Owner and admins only; the server enforces it.
  Future<Map<String, dynamic>> setAnnouncement(
    String roomId,
    String text,
  ) async {
    final data = await _client.put(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/announcement',
      body: {'announcement': text},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Turns the room-wide mute on or off. Members cannot send while it is on;
  /// owner and admins are unaffected.
  Future<Map<String, dynamic>> setMuteAll(
    String roomId, {
    required bool enabled,
  }) async {
    final data = await _client.put(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/mute-all',
      body: {'enabled': enabled},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Searches public rooms by group number (digits, exact) or name (fuzzy).
  /// Private and direct rooms never appear, even when the number is known.
  ///
  /// The REST client hands back the body only, so paging is driven by page
  /// size: a full page means there may be more.
  Future<({List<Map<String, dynamic>> items, bool hasMore})> searchRooms({
    required String query,
    int offset = 0,
    int take = 20,
  }) async {
    if (query.trim().isEmpty) {
      return (items: const <Map<String, dynamic>>[], hasMore: false);
    }
    final data = await _client.get(
      '/chat/rooms/search',
      query: {'query': query.trim(), 'offset': offset, 'take': take},
    );
    final items = [
      for (final row in (data is List ? data : const []))
        if (row is Map) Map<String, dynamic>.from(row),
    ];
    return (items: items, hasMore: items.length >= take);
  }

  Future<Map<String, dynamic>> roomMls(String roomId) async {
    final data = await _client.get(
      '/chat/rooms/${Uri.encodeComponent(roomId)}/mls',
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> roomsMls() async {
    final data = await _client.get('/chat/rooms/mls');
    return [
      for (final row in (data is List ? data : const []))
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  // ── Calls (LiveKit) ─────────────────────────────────────────────────────
  Future<Map<String, dynamic>> joinCall(String roomId) async {
    final data = await _client.get(
      '/chat/realtime/${Uri.encodeComponent(roomId)}/join',
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> callParticipants(String roomId) async {
    final data = await _client.get(
      '/chat/realtime/${Uri.encodeComponent(roomId)}/participants',
    );
    return [
      for (final row in (data is List ? data : const []))
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  Future<Map<String, dynamic>?> currentCall(String roomId) async {
    try {
      final data = await _client.get(
        '/chat/realtime/${Uri.encodeComponent(roomId)}',
      );
      return data is Map ? Map<String, dynamic>.from(data) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> endCall(String roomId) async {
    await _client.delete('/chat/realtime/${Uri.encodeComponent(roomId)}');
  }

  Future<void> setCallMuted(
    String roomId,
    String uid, {
    required bool muted,
  }) async {
    await _client.post(
      '/chat/realtime/${Uri.encodeComponent(roomId)}/'
      '${muted ? 'mute' : 'unmute'}/${Uri.encodeComponent(uid)}',
    );
  }

  Future<void> kickCallParticipant(String roomId, String uid) async {
    await _client.post(
      '/chat/realtime/${Uri.encodeComponent(roomId)}/'
      'kick/${Uri.encodeComponent(uid)}',
    );
  }

  Future<void> inviteToCall(String roomId, String uid) async {
    await _client.post(
      '/chat/realtime/${Uri.encodeComponent(roomId)}/'
      'invite/${Uri.encodeComponent(uid)}',
    );
  }
}

Map<String, ChatProfile> _profilesById(
  List<dynamic> rows,
  String Function(Map<String, dynamic>) keyOf,
) {
  final out = <String, ChatProfile>{};
  for (final row in rows) {
    if (row is! Map) continue;
    final map = Map<String, dynamic>.from(row);
    final key = keyOf(map);
    if (key.isEmpty) continue;
    out[key] = ChatProfile(
      chatUid: '${map['chat_uid'] ?? ''}',
      accountId: '${map['account_id'] ?? ''}',
      name: '${map['name'] ?? map['username'] ?? ''}',
      username: map['username'] as String?,
      avatarUrl: map['avatar_url'] as String?,
    );
  }
  return out;
}

final chatSupportApiProvider = Provider<ChatSupportApi>((ref) {
  return ChatSupportApi(ref.watch(lkmApiSessionProvider).client);
});
