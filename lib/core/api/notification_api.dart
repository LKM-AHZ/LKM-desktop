import 'api_client.dart';

/// One in-app notification (`GET /notification/me`).
class LkmNotification {
  const LkmNotification({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.actorId,
    this.targetId,
    this.readAt,
  });

  final String id;
  final String type;
  final String? actorId;
  final String? targetId;
  final Map<String, dynamic> payload;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null;

  LkmNotification withReadAt(DateTime value) => LkmNotification(
    id: id,
    type: type,
    payload: payload,
    createdAt: createdAt,
    actorId: actorId,
    targetId: targetId,
    readAt: value,
  );

  factory LkmNotification.fromJson(Map<String, dynamic> json) {
    final payload = json['payload'];
    final createdAt = DateTime.tryParse('${json['created_at'] ?? ''}');
    return LkmNotification(
      id: '${json['id'] ?? ''}',
      type: '${json['type'] ?? ''}',
      actorId: json['actor_id'] as String?,
      targetId: json['target_id'] as String?,
      payload: payload is Map ? Map<String, dynamic>.from(payload) : const {},
      readAt: DateTime.tryParse('${json['read_at'] ?? ''}')?.toLocal(),
      createdAt: (createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .toLocal(),
    );
  }
}

/// One per-type push switch (`GET/PUT /notification/me/preferences`).
///
/// The service returns every known type, defaulting missing rows to enabled.
class LkmNotificationPreference {
  const LkmNotificationPreference({
    required this.type,
    required this.enabled,
  });

  final String type;
  final bool enabled;

  LkmNotificationPreference copyWith({bool? enabled}) =>
      LkmNotificationPreference(type: type, enabled: enabled ?? this.enabled);

  factory LkmNotificationPreference.fromJson(Map<String, dynamic> json) {
    return LkmNotificationPreference(
      type: '${json['type'] ?? ''}',
      enabled: json['enabled'] != false,
    );
  }
}

/// `/notification` endpoints for the signed-in account.
class NotificationApi {
  const NotificationApi(this._client);

  final ApiClient _client;

  Future<ApiPage<LkmNotification>> list({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  }) {
    return _client.getPage(
      '/notification/me',
      query: {
        'page': '$page',
        'limit': '$limit',
        if (unreadOnly) 'unread': 'true',
      },
      parseItem: LkmNotification.fromJson,
    );
  }

  Future<int> unreadCount() async {
    final data = await _client.getObject('/notification/me/unread-count');
    final count = data['unread'];
    return count is num ? count.toInt() : 0;
  }

  /// Marks [ids] read, or everything when [all] is true. Returns the count the
  /// server actually updated (ids that were already read are not counted).
  Future<int> markRead({List<String> ids = const [], bool all = false}) async {
    final data = await _client.post(
      '/notification/me/read',
      body: {'ids': ids, 'all': all},
    );
    final updated = data is Map ? data['updated'] : null;
    return updated is num ? updated.toInt() : 0;
  }

  /// `GET /notification/me/preferences` — every known type plus its switch.
  Future<List<LkmNotificationPreference>> preferences() async {
    final data = await _client.getObject('/notification/me/preferences');
    return _parsePreferences(data);
  }

  /// `PUT /notification/me/preferences` — partial update; the service returns
  /// the full preference set after applying it.
  Future<List<LkmNotificationPreference>> setPreferences(
    Map<String, bool> updates,
  ) async {
    final data = await _client.put(
      '/notification/me/preferences',
      body: {
        'items': [
          for (final entry in updates.entries)
            {'type': entry.key, 'enabled': entry.value},
        ],
      },
    );
    return _parsePreferences(
      data is Map ? Map<String, dynamic>.from(data) : const {},
    );
  }

  /// `DELETE /notification/me/tokens?token=…` — unregisters one push token.
  Future<int> deleteToken(String token) async {
    final data = await _client.delete(
      '/notification/me/tokens',
      query: {'token': token},
    );
    final updated = data is Map ? data['updated'] : null;
    return updated is num ? updated.toInt() : 0;
  }

  static List<LkmNotificationPreference> _parsePreferences(
    Map<String, dynamic> data,
  ) {
    final items = data['items'];
    if (items is! List) return const [];
    return [
      for (final row in items.whereType<Map>())
        LkmNotificationPreference.fromJson(Map<String, dynamic>.from(row)),
    ];
  }
}
