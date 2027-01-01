import 'api_client.dart';

/// Fields shared by every content read; kept in one place so the GraphQL
/// selection tracks the backend schema once.
const String _itemFields =
    'id contentType boardId authorId authorName publisher department '
    'columnId columnTitle qaQuestionId slug title excerpt summary cover '
    'keywords content tags status isPinned isFeatured viewCount likeCount '
    'commentCount bookmarkCount forwardCount readingTime createdAt '
    'publishedAt version';

const String _itemQuery =
    'query ContentItem(\$id: ID!) { contentItem(id: \$id) { $_itemFields } }';

const String _itemsQuery =
    'query ContentItems(\$page: Int!, \$pageSize: Int!, \$boardId: ID, '
    '\$contentType: String, \$authorId: ID) { contentItems(page: \$page, '
    'pageSize: \$pageSize, '
    'boardId: \$boardId, contentType: \$contentType, authorId: \$authorId) { '
    'items { $_itemFields } total page pages } }';

const String _commentsQuery =
    'query ContentComments(\$itemId: ID!, \$page: Int!, \$pageSize: Int!) { '
    'contentComments(itemId: \$itemId, page: \$page, pageSize: \$pageSize) { '
    'items { id contentId authorId authorName content floorNumber parentId '
    'likeCount liked createdAt } total page pages } }';

/// Detail-page interaction buttons: server truth for "did I like/save this",
/// without re-fetching the body. Anonymous visitors still get the counts.
const String _viewerStateQuery =
    'query ContentViewerState(\$contentId: ID!) { '
    'contentViewerState(contentId: \$contentId) { liked favorited '
    'likeCount bookmarkCount } }';

const String _boardsQuery =
    'query Boards { boards { id slug title description parentId status isPublic } }';

/// Server-side hot topics ranking (like×2 + comment×3 within `days`), the
/// single source of truth for the compact search landing "本周热议".
const String _hotTopicsQuery =
    'query ContentHotTopics(\$days: Int!, \$limit: Int!) { '
    'contentHotTopics(days: \$days, limit: \$limit) { $_itemFields } }';

/// The GraphQL endpoint lives at the server root, not under `/api/v1`.
String graphqlUrlFor(ApiClient client) {
  final base = client.baseUrl;
  final origin = base.endsWith(kApiPathPrefix)
      ? base.substring(0, base.length - kApiPathPrefix.length)
      : base;
  return '$origin/graphql/v1';
}

/// POSTs one GraphQL query and unwraps the `{data, errors}` body.
///
/// Shared by [ContentApi] and the columns reader so the error mapping and the
/// root-level URL stay in one place.
Future<Map<String, dynamic>> graphqlRequest(
  ApiClient client,
  String query,
  Map<String, dynamic> variables,
) async {
  final body = await client.post(
    graphqlUrlFor(client),
    body: {'query': query, 'variables': variables},
  );
  if (body is! Map) {
    throw ApiException(
      code: ApiCode.internalError,
      message: 'GraphQL 响应格式错误',
      path: '/graphql/v1',
    );
  }
  final errors = body['errors'];
  if (errors is List && errors.isNotEmpty) {
    final first = errors.first;
    final message = first is Map ? '${first['message'] ?? ''}' : '$first';
    throw ApiException(
      code: ApiCode.internalError,
      message: message.isEmpty ? 'GraphQL 请求失败' : message,
      path: '/graphql/v1',
    );
  }
  final data = body['data'];
  return data is Map ? Map<String, dynamic>.from(data) : const {};
}

/// A forum board (`status == active` is the only postable state).
class LkmBoard {
  const LkmBoard({
    required this.id,
    required this.slug,
    required this.title,
    required this.status,
    this.description,
    this.parentId,
    this.isPublic = true,
  });

  final String id;
  final String slug;
  final String title;
  final String? description;
  final String status;
  final String? parentId;
  final bool isPublic;

  bool get isActive => status == 'active';

  factory LkmBoard.fromJson(Map<String, dynamic> json) => LkmBoard(
    id: '${json['id'] ?? ''}',
    slug: '${json['slug'] ?? ''}',
    title: '${json['title'] ?? ''}',
    status: '${json['status'] ?? ''}',
    description: json['description'] as String?,
    parentId: json['parentId'] as String?,
    isPublic: json['isPublic'] != false,
  );
}

/// One unified content row (`discussion` / `article` / `column_post` /
/// `blog_post`). The detail page is the first surface that needs the body,
/// which the REST contract does not expose.
class LkmContentItem {
  const LkmContentItem({
    required this.id,
    required this.contentType,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.authorName,
    required this.tags,
    required this.viewCount,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
    this.authorId,
    this.boardId,
    this.publisher,
    this.cover,
    this.columnTitle = '',
    this.slug,
    this.publishedAt,
    this.bookmarkCount = 0,
    this.forwardCount = 0,
    this.isPinned = false,
    this.isFeatured = false,
  });

  final String id;
  final String contentType;
  final String? boardId;
  final String? authorId;
  final String authorName;
  final String? publisher;
  final String columnTitle;
  final String? slug;
  final String title;
  final String excerpt;

  /// Markdown body.
  final String content;
  final List<String> tags;
  final String? cover;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final int bookmarkCount;
  final int forwardCount;
  final bool isPinned;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime? publishedAt;

  factory LkmContentItem.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse('${json['createdAt'] ?? ''}');
    final tags = json['tags'];
    return LkmContentItem(
      id: '${json['id'] ?? ''}',
      contentType: '${json['contentType'] ?? ''}',
      boardId: json['boardId'] as String?,
      authorId: json['authorId'] as String?,
      authorName: '${json['authorName'] ?? ''}',
      publisher: json['publisher'] as String?,
      columnTitle: '${json['columnTitle'] ?? ''}',
      slug: json['slug'] as String?,
      title: '${json['title'] ?? ''}',
      excerpt: '${json['excerpt'] ?? ''}',
      content: '${json['content'] ?? ''}',
      tags: tags is List
          ? tags.whereType<String>().toList(growable: false)
          : const [],
      cover: json['cover'] as String?,
      viewCount: _asInt(json['viewCount']),
      likeCount: _asInt(json['likeCount']),
      commentCount: _asInt(json['commentCount']),
      bookmarkCount: _asInt(json['bookmarkCount']),
      forwardCount: _asInt(json['forwardCount']),
      isPinned: json['isPinned'] == true,
      isFeatured: json['isFeatured'] == true,
      createdAt: (created ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal(),
      publishedAt: DateTime.tryParse('${json['publishedAt'] ?? ''}')?.toLocal(),
    );
  }

  static int _asInt(Object? value) => value is num ? value.toInt() : 0;
}

/// [GraphQL `contentViewerState`] initial values for the detail actions row.
class LkmViewerState {
  const LkmViewerState({
    required this.liked,
    required this.favorited,
    required this.likeCount,
    required this.bookmarkCount,
  });

  final bool liked;
  final bool favorited;
  final int likeCount;
  final int bookmarkCount;

  factory LkmViewerState.fromJson(Map<String, dynamic> json) {
    return LkmViewerState(
      liked: json['liked'] == true,
      favorited: json['favorited'] == true,
      likeCount: LkmContentItem._asInt(json['likeCount']),
      bookmarkCount: LkmContentItem._asInt(json['bookmarkCount']),
    );
  }
}

class LkmContentComment {
  const LkmContentComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.floorNumber,
    required this.likeCount,
    required this.liked,
    required this.createdAt,
    this.parentId,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final int floorNumber;
  final String? parentId;
  final int likeCount;
  final bool liked;
  final DateTime createdAt;

  factory LkmContentComment.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse('${json['createdAt'] ?? ''}');
    return LkmContentComment(
      id: '${json['id'] ?? ''}',
      authorId: '${json['authorId'] ?? ''}',
      authorName: '${json['authorName'] ?? ''}',
      content: '${json['content'] ?? ''}',
      floorNumber: _asInt(json['floorNumber']),
      parentId: json['parentId'] as String?,
      likeCount: _asInt(json['likeCount']),
      liked: json['liked'] == true,
      createdAt: (created ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal(),
    );
  }

  LkmContentComment copyWith({int? likeCount, bool? liked}) {
    return LkmContentComment(
      id: id,
      authorId: authorId,
      authorName: authorName,
      content: content,
      floorNumber: floorNumber,
      likeCount: likeCount ?? this.likeCount,
      liked: liked ?? this.liked,
      createdAt: createdAt,
      parentId: parentId,
    );
  }

  static int _asInt(Object? value) => value is num ? value.toInt() : 0;
}

class LkmCommentPage {
  const LkmCommentPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pages,
  });

  final List<LkmContentComment> items;
  final int total;
  final int page;
  final int pages;

  bool get hasMore => page < pages;

  factory LkmCommentPage.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return LkmCommentPage(
      items: items is List
          ? items
                .whereType<Map>()
                .map(
                  (e) =>
                      LkmContentComment.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList(growable: false)
          : const [],
      total: _asInt(json['total']),
      page: _asInt(json['page']),
      pages: _asInt(json['pages']),
    );
  }

  static int _asInt(Object? value) => value is num ? value.toInt() : 0;
}

/// One row of the viewer's favorites / reading history. `at` is `created_at`
/// for favorites and `viewed_at` for history.
class LkmSavedItem {
  const LkmSavedItem({
    required this.contentId,
    required this.contentType,
    required this.title,
    this.slug,
    this.boardId,
    this.at,
  });

  final String contentId;
  final String contentType;
  final String title;
  final String? slug;
  final String? boardId;
  final DateTime? at;

  factory LkmSavedItem.fromJson(Map<String, dynamic> json) => LkmSavedItem(
    contentId: '${json['content_id'] ?? ''}',
    contentType: '${json['content_type'] ?? ''}',
    title: '${json['title'] ?? ''}',
    slug: json['slug'] as String?,
    boardId: json['board_id'] as String?,
    at: DateTime.tryParse(
      '${json['created_at'] ?? json['viewed_at'] ?? ''}',
    )?.toLocal(),
  );
}

/// One followed board (`GET /content/boards/me/following`).
class LkmFollowBoard {
  const LkmFollowBoard({required this.boardId, required this.title});

  final String boardId;
  final String title;

  factory LkmFollowBoard.fromJson(Map<String, dynamic> json) => LkmFollowBoard(
    boardId: '${json['board_id'] ?? ''}',
    title: '${json['title'] ?? ''}',
  );
}

/// One viewer board application (`/content/boards/applications/me`).
class LkmBoardApplication {
  const LkmBoardApplication({
    required this.id,
    required this.title,
    required this.slug,
    required this.status,
    this.reviewNote,
    this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final String status;
  final String? reviewNote;
  final DateTime? createdAt;

  factory LkmBoardApplication.fromJson(Map<String, dynamic> json) =>
      LkmBoardApplication(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        slug: '${json['slug'] ?? ''}',
        status: '${json['status'] ?? ''}',
        reviewNote: json['review_note'] as String?,
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
      );
}

/// One board/tag/column subscription (`GET /interaction/me/subscriptions`).
class LkmSubscriptionItem {
  const LkmSubscriptionItem({
    required this.targetType,
    required this.targetId,
    required this.notifyLevel,
    this.at,
  });

  final String targetType;
  final String targetId;
  final String notifyLevel;
  final DateTime? at;

  factory LkmSubscriptionItem.fromJson(Map<String, dynamic> json) =>
      LkmSubscriptionItem(
        targetType: '${json['target_type'] ?? ''}',
        targetId: '${json['target_id'] ?? ''}',
        notifyLevel: '${json['notify_level'] ?? 'all'}',
        at: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
      );
}

/// Reads content detail over GraphQL and writes comments over REST — the same
/// split the website uses (`src/lib/api/modules/content.ts`).
class ContentApi {
  const ContentApi(this._client);

  final ApiClient _client;

  String get graphqlUrl => graphqlUrlFor(_client);

  Future<LkmContentItem?> item(String id) async {
    final data = await _graphql(_itemQuery, {'id': id});
    final raw = data['contentItem'];
    if (raw is! Map) return null;
    return LkmContentItem.fromJson(Map<String, dynamic>.from(raw));
  }

  /// Published content page, optionally narrowed to one board.
  Future<ApiPage<LkmContentItem>> items({
    String? boardId,
    String? contentType,
    String? authorId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final data = await _graphql(_itemsQuery, {
      'boardId': boardId,
      'contentType': contentType,
      'authorId': authorId,
      'page': page,
      'pageSize': pageSize,
    });
    final raw = data['contentItems'];
    if (raw is! Map) return const ApiPage.empty();
    final items = raw['items'];
    final parsed = items is List
        ? items
              .whereType<Map>()
              .map((e) => LkmContentItem.fromJson(Map<String, dynamic>.from(e)))
              .toList(growable: false)
        : const <LkmContentItem>[];
    int asInt(Object? value) => value is num ? value.toInt() : 0;
    return ApiPage(
      items: parsed,
      total: asInt(raw['total']) == 0 ? parsed.length : asInt(raw['total']),
      page: asInt(raw['page']) == 0 ? page : asInt(raw['page']),
      pages: asInt(raw['pages']) == 0 ? page : asInt(raw['pages']),
    );
  }

  /// Server-ranked hot topics; falls back to an empty list on failure.
  Future<List<LkmContentItem>> hotTopics({int days = 7, int limit = 10}) async {
    final data = await _graphql(_hotTopicsQuery, {
      'days': days,
      'limit': limit,
    });
    final raw = data['contentHotTopics'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => LkmContentItem.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<LkmCommentPage> comments(
    String itemId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final data = await _graphql(_commentsQuery, {
      'itemId': itemId,
      'page': page,
      'pageSize': pageSize,
    });
    final raw = data['contentComments'];
    if (raw is! Map) {
      return const LkmCommentPage(items: [], total: 0, page: 1, pages: 0);
    }
    return LkmCommentPage.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> addComment(
    String itemId,
    String content, {
    String? parentId,
  }) async {
    await _client.post(
      '/content/items/$itemId/comments',
      body: {'content': content, 'parent_id': ?parentId},
    );
  }

  Future<List<LkmBoard>> boards() async {
    final data = await _graphql(_boardsQuery, const {});
    final raw = data['boards'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => LkmBoard.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  /// `GET /interaction/me/favorites` — the viewer's saved content.
  Future<ApiPage<LkmSavedItem>> favorites({int page = 1, int limit = 20}) =>
      _client.getPage(
        '/interaction/me/favorites',
        query: {'page': page, 'limit': limit},
        parseItem: LkmSavedItem.fromJson,
      );

  /// `GET /interaction/me/history` — recently viewed content.
  Future<ApiPage<LkmSavedItem>> history({int page = 1, int limit = 20}) =>
      _client.getPage(
        '/interaction/me/history',
        query: {'page': page, 'limit': limit},
        parseItem: LkmSavedItem.fromJson,
      );

  /// `GET /interaction/me/likes` — content the viewer liked.
  Future<ApiPage<LkmSavedItem>> likes({int page = 1, int limit = 20}) =>
      _client.getPage(
        '/interaction/me/likes',
        query: {'page': page, 'limit': limit},
        parseItem: LkmSavedItem.fromJson,
      );

  /// `GET /content/boards/me/following` — followed boards.
  Future<List<LkmFollowBoard>> followingBoards() => _client.getList(
    '/content/boards/me/following',
    parseItem: LkmFollowBoard.fromJson,
  );

  /// `POST/DELETE /content/boards/{id}/follow`.
  Future<bool> setBoardFollow(String boardId, {required bool follow}) async {
    final path = '/content/boards/$boardId/follow';
    final data = follow ? await _client.post(path) : await _client.delete(path);
    return data is Map && data['following'] == true;
  }

  /// `GET /content/boards/applications/me` — viewer board applications.
  Future<List<LkmBoardApplication>> myBoardApplications() {
    return _client.getList(
      '/content/boards/applications/me',
      parseItem: LkmBoardApplication.fromJson,
    );
  }

  /// `POST /content/boards/applications` — request a new board.
  Future<void> applyBoard({
    required String title,
    required String description,
    required String reason,
    required String slug,
  }) async {
    await _client.post(
      '/content/boards/applications',
      body: {
        'title': title,
        'description': description,
        'reason': reason,
        'slug': slug,
      },
    );
  }

  /// Creates a discussion post and returns its id. Forum posts are currently
  /// the only content write shape this client calls; articles/columns/blog/QA
  /// write surfaces are not wired in the desktop.
  Future<String> createDiscussion({
    required String boardId,
    required String title,
    required String content,
    List<String> tags = const [],
  }) async {
    final body = await _client.post(
      '/content/items',
      body: {
        'content_type': 'discussion',
        'board_id': boardId,
        'title': title,
        'content': content,
        'tags': tags,
      },
    );
    final id = body is Map ? body['id'] : null;
    if (id == null) {
      throw ApiException(
        code: ApiCode.internalError,
        message: '创建内容后未返回 id',
        path: '/content/items',
      );
    }
    return '$id';
  }

  Future<void> deleteItem(String contentId) async {
    await _client.delete('/content/items/$contentId');
  }

  Future<LkmViewerState?> viewerState(String contentId) async {
    final data = await _graphql(_viewerStateQuery, {'contentId': contentId});
    final raw = data['contentViewerState'];
    if (raw is! Map) return null;
    return LkmViewerState.fromJson(Map<String, dynamic>.from(raw));
  }

  /// Returns the server's new like count (like/unlike are exclusive REST verbs).
  Future<int> like(String contentId) async {
    final body = await _client.post('/content/items/$contentId/like');
    return _count(body, 'like_count');
  }

  Future<int> unlike(String contentId) async {
    final body = await _client.delete('/content/items/$contentId/like');
    return _count(body, 'like_count');
  }

  /// Returns the server's new bookmark count after favoriting/unfavoriting.
  Future<int> favorite(String contentId, {required bool favorited}) async {
    final path = '/interaction/favorites/$contentId';
    final body = favorited
        ? await _client.post(path)
        : await _client.delete(path);
    return _count(body, 'bookmark_count');
  }

  /// Called after the link is copied; returns the new forward count.
  Future<int> forward(String contentId) async {
    final body = await _client.post('/content/items/$contentId/forward');
    return _count(body, 'forward_count');
  }

  /// Fire-and-forget view bookkeeping; the caller decides whether to log.
  Future<void> reportView(String contentId) async {
    await _client.post('/interaction/views/$contentId');
  }

  Future<int> likeComment(String itemId, String commentId) async {
    final body = await _client.post(
      '/content/items/$itemId/comments/$commentId/like',
    );
    return _count(body, 'like_count');
  }

  Future<int> unlikeComment(String itemId, String commentId) async {
    final body = await _client.delete(
      '/content/items/$itemId/comments/$commentId/like',
    );
    return _count(body, 'like_count');
  }

  /// `GET /interaction/watches/{id}` — whether the viewer follows this post.
  Future<bool> watchState(String contentId) async {
    final data = await _client.get('/interaction/watches/$contentId');
    return data is Map && data['watching'] == true;
  }

  /// `POST/DELETE /interaction/watches/{id}` — follow updates of one post.
  Future<bool> setWatch(String contentId, {required bool watch}) async {
    final path = '/interaction/watches/$contentId';
    final data = watch
        ? await _client.post(path, query: {'notify_level': 'all'})
        : await _client.delete(path);
    return data is Map && data['watching'] == true;
  }

  /// `GET /interaction/me/watches` — posts the viewer watches.
  Future<ApiPage<LkmSavedItem>> watchedPosts({int page = 1, int limit = 20}) =>
      _client.getPage(
        '/interaction/me/watches',
        query: {'page': page, 'limit': limit},
        parseItem: LkmSavedItem.fromJson,
      );

  /// `POST/DELETE /interaction/subscriptions` — board/tag/column updates.
  Future<bool> setSubscription({
    required String targetType,
    required String targetId,
    required bool subscribe,
    String notifyLevel = 'all',
  }) async {
    final body = {
      'target_type': targetType,
      'target_id': targetId,
      'notify_level': notifyLevel,
    };
    final data = subscribe
        ? await _client.post('/interaction/subscriptions', body: body)
        : await _client.delete('/interaction/subscriptions', body: body);
    return data is Map && data['subscribed'] == true;
  }

  /// `GET /interaction/me/subscriptions` — board/tag/column subscriptions.
  Future<List<LkmSubscriptionItem>> subscriptions() async {
    final data = await _client.get('/interaction/me/subscriptions');
    final raw = data is Map ? data['items'] : null;
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          LkmSubscriptionItem.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<void> report({
    required String targetType,
    required String targetId,
    required String reason,
  }) async {
    await _client.post(
      '/content/reports',
      body: {
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
      },
    );
  }

  static int _count(Object? body, String field) {
    if (body is Map && body[field] is num) return (body[field] as num).toInt();
    return 0;
  }

  Future<Map<String, dynamic>> _graphql(
    String query,
    Map<String, dynamic> variables,
  ) => graphqlRequest(_client, query, variables);
}
