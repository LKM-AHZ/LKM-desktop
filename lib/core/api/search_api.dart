import 'api_client.dart';

/// One hit of `GET /search` — the same projection as a content list row, so
/// cards can reuse the feed presentation.
class SearchHit {
  const SearchHit({
    required this.id,
    required this.contentType,
    required this.title,
    required this.excerpt,
    required this.authorName,
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.createdAt,
    this.boardId,
    this.slug,
    this.authorId,
    this.publishedAt,
    this.description = '',
    this.tags = const [],
    this.progress,
    this.articleCount,
    this.followerCount,
  });

  final String id;
  final String contentType;
  final String? boardId;
  final String title;
  final String excerpt;
  final String? slug;
  final String? authorId;
  final String authorName;
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final DateTime? publishedAt;
  final DateTime createdAt;

  /// Directory-hit extras (board/project/column); empty on content hits.
  final String description;
  final List<String> tags;
  final int? progress;
  final int? articleCount;
  final int? followerCount;

  factory SearchHit.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse('${json['created_at'] ?? ''}');
    return SearchHit(
      id: '${json['id'] ?? ''}',
      contentType: '${json['content_type'] ?? ''}',
      boardId: json['board_id'] as String?,
      title: '${json['title'] ?? ''}',
      excerpt: '${json['excerpt'] ?? ''}',
      slug: json['slug'] as String?,
      authorId: json['author_id'] as String?,
      authorName: '${json['author_name'] ?? ''}',
      likeCount: _asInt(json['like_count']),
      commentCount: _asInt(json['comment_count']),
      viewCount: _asInt(json['view_count']),
      publishedAt: DateTime.tryParse(
        '${json['published_at'] ?? ''}',
      )?.toLocal(),
      createdAt: (created ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal(),
      description: '${json['description'] ?? ''}',
      tags: json['tags'] is List
          ? (json['tags'] as List).whereType<String>().toList(growable: false)
          : const <String>[],
      progress: _asNullableInt(json['progress']),
      articleCount: _asNullableInt(json['article_count']),
      followerCount: _asNullableInt(json['follower_count']),
    );
  }

  static int? _asNullableInt(Object? value) =>
      value is num ? value.toInt() : null;

  static int _asInt(Object? value) => value is num ? value.toInt() : 0;
}

class SearchApi {
  const SearchApi(this._client);

  final ApiClient _client;

  Future<ApiPage<SearchHit>> search(
    String query, {
    String? contentType,
    int page = 1,
    int limit = 20,
  }) {
    return _client.getPage(
      '/search',
      query: {
        'q': query,
        'page': '$page',
        'limit': '$limit',
        'content_type': ?contentType,
      },
      parseItem: SearchHit.fromJson,
    );
  }
}
