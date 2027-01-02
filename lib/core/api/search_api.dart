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

  /// Strict tag-member search (`GET /search?tag=`); `q` is ignored by the
  /// server when `tag` is present.
  Future<ApiPage<SearchHit>> searchByTag(
    String tag, {
    String? contentType,
    int page = 1,
    int limit = 20,
  }) {
    return _client.getPage(
      '/search',
      query: {
        'tag': tag,
        'page': '$page',
        'limit': '$limit',
        'content_type': ?contentType,
      },
      parseItem: SearchHit.fromJson,
    );
  }

  /// Per-scope hit counts for the scope tab strip (gap 4).
  Future<SearchCounts> counts(String query) async {
    final data = await _client.getObject('/search/counts', query: {'q': query});
    return SearchCounts.fromJson(data);
  }

  /// Tag stats: strict hit count + frequently co-occurring tags (gap 3).
  Future<SearchTagStats> tagStats(String tag) async {
    final data = await _client.getObject(
      '/search/tag-stats',
      query: {'tag': tag},
    );
    return SearchTagStats.fromJson(data);
  }

  /// Landing rankings (gap 5) — server-side sourcing, no local resorting.
  Future<List<SearchHit>> featuredColumns({int limit = 10}) {
    return _client.getList(
      '/search/featured-columns',
      query: {'limit': '$limit'},
      parseItem: SearchHit.fromJson,
    );
  }

  Future<List<SearchHit>> premiumContent({int limit = 10, int? days}) {
    return _client.getList(
      '/search/premium',
      query: {'limit': '$limit', 'days': ?days?.toString()},
      parseItem: SearchHit.fromJson,
    );
  }

  Future<List<SearchActivePerson>> activePeople({int limit = 5, int days = 7}) {
    return _client.getList(
      '/search/active-people',
      query: {'limit': '$limit', 'days': '$days'},
      parseItem: SearchActivePerson.fromJson,
    );
  }

  Future<List<SearchHit>> recommendations({int limit = 6}) {
    return _client.getList(
      '/search/recommendations',
      query: {'limit': '$limit'},
      parseItem: SearchHit.fromJson,
    );
  }

  /// Type-ahead suggestions: content title hits + tag candidates (gap 7).
  Future<List<SearchSuggestion>> suggest(String query, {int limit = 8}) {
    return _client.getList(
      '/search/suggest',
      query: {'q': query, 'limit': '$limit'},
      parseItem: SearchSuggestion.fromJson,
    );
  }
}

/// Per-scope hit counts returned by `GET /search/counts`. Accounts and chat
/// info are not server-countable (dedicated endpoints / private conversations).
class SearchCounts {
  const SearchCounts({
    required this.content,
    required this.contentByType,
    required this.libraryFile,
    required this.board,
    required this.project,
    required this.column,
  });

  final int content;
  final Map<String, int> contentByType;
  final int libraryFile;
  final int board;
  final int project;
  final int column;

  factory SearchCounts.fromJson(Map<String, dynamic> json) {
    final byType = <String, int>{};
    final raw = json['content_by_type'];
    if (raw is Map) {
      for (final entry in raw.entries) {
        byType['${entry.key}'] = entry.value is num
            ? (entry.value as num).toInt()
            : 0;
      }
    }
    int asInt(String key) => json[key] is num ? (json[key] as num).toInt() : 0;
    return SearchCounts(
      content: asInt('content'),
      contentByType: byType,
      libraryFile: asInt('library_file'),
      board: asInt('board'),
      project: asInt('project'),
      column: asInt('column'),
    );
  }

  /// Total for the "全部" scope: all published content + public files.
  int get all => content + libraryFile;

  int byType(String type) => contentByType[type] ?? 0;
}

class SearchTagCount {
  const SearchTagCount({required this.tag, required this.count});

  final String tag;
  final int count;

  factory SearchTagCount.fromJson(Map<String, dynamic> json) => SearchTagCount(
    tag: '${json['tag'] ?? ''}',
    count: json['count'] is num ? (json['count'] as num).toInt() : 0,
  );
}

class SearchTagStats {
  const SearchTagStats({
    required this.tag,
    required this.contentCount,
    required this.relatedTags,
  });

  final String tag;
  final int contentCount;
  final List<SearchTagCount> relatedTags;

  factory SearchTagStats.fromJson(Map<String, dynamic> json) => SearchTagStats(
    tag: '${json['tag'] ?? ''}',
    contentCount: json['content_count'] is num
        ? (json['content_count'] as num).toInt()
        : 0,
    relatedTags: json['related_tags'] is List
        ? (json['related_tags'] as List)
              .whereType<Map>()
              .map((item) => SearchTagCount.fromJson(Map.from(item)))
              .toList(growable: false)
        : const <SearchTagCount>[],
  );
}

class SearchActivePerson {
  const SearchActivePerson({
    required this.accountId,
    required this.name,
    required this.contentCount,
    required this.engagement,
  });

  final String accountId;
  final String name;
  final int contentCount;
  final int engagement;

  factory SearchActivePerson.fromJson(Map<String, dynamic> json) =>
      SearchActivePerson(
        accountId: '${json['account_id'] ?? ''}',
        name: '${json['name'] ?? ''}',
        contentCount: json['content_count'] is num
            ? (json['content_count'] as num).toInt()
            : 0,
        engagement: json['engagement'] is num
            ? (json['engagement'] as num).toInt()
            : 0,
      );
}

class SearchSuggestion {
  const SearchSuggestion({
    required this.kind,
    required this.text,
    required this.hint,
    this.contentId,
  });

  /// `content` (title hit, opens the detail page) or `tag` (switches to tag
  /// search).
  final String kind;
  final String text;
  final String hint;
  final String? contentId;

  bool get isTag => kind == 'tag';

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) =>
      SearchSuggestion(
        kind: '${json['kind'] ?? ''}',
        text: '${json['text'] ?? ''}',
        hint: '${json['hint'] ?? ''}',
        contentId: json['content_id'] as String?,
      );
}
