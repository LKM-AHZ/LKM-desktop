import 'api_client.dart';

/// One resource quota (`GET /quotas/me`). A null [limit] means unlimited.
class QuotaItem {
  const QuotaItem({
    required this.resource,
    required this.used,
    this.limit,
    this.remaining,
  });

  final String resource;
  final int used;
  final int? limit;
  final int? remaining;

  factory QuotaItem.fromJson(Map<String, dynamic> json) => QuotaItem(
    resource: '${json['resource'] ?? ''}',
    used: json['used'] is num ? (json['used'] as num).toInt() : 0,
    limit: json['limit'] is num ? (json['limit'] as num).toInt() : null,
    remaining: json['remaining'] is num
        ? (json['remaining'] as num).toInt()
        : null,
  );
}

/// `/quotas/me` — per-resource usage against the server-configured limits.
class QuotaApi {
  const QuotaApi(this._client);

  final ApiClient _client;

  Future<List<QuotaItem>> mine() async {
    final data = await _client.getObject('/quotas/me');
    final raw = data['items'];
    if (raw is! List) return const [];
    return [
      for (final row in raw.whereType<Map>())
        QuotaItem.fromJson(Map<String, dynamic>.from(row)),
    ];
  }
}
