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

/// One LKM account resolved from a Tinode uid.
class ChatProfile {
  const ChatProfile({
    required this.tinodeUid,
    required this.accountId,
    required this.name,
    this.username,
    this.avatarUrl,
  });

  final String tinodeUid;
  final String accountId;
  final String name;
  final String? username;
  final String? avatarUrl;
}

/// LKM-side chat business endpoints (identity, invites, reports).
///
/// Tinode carries messages/rooms; these calls cover what only the LKM backend
/// knows: which account a Tinode uid belongs to, and the approval queue.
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
      final uid = row['tinode_uid'];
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
      body: {'tinode_uids': unique},
    );
    if (data is! List) return const {};
    return {
      for (final row in data.whereType<Map>())
        if (row['tinode_uid'] is String)
          row['tinode_uid'] as String: ChatProfile(
            tinodeUid: row['tinode_uid'] as String,
            accountId: '${row['account_id']}',
            name: '${row['name'] ?? row['username'] ?? ''}',
            username: row['username'] as String?,
            avatarUrl: row['avatar_url'] as String?,
          ),
    };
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
}

final chatSupportApiProvider = Provider<ChatSupportApi>((ref) {
  return ChatSupportApi(ref.watch(lkmApiSessionProvider).client);
});
