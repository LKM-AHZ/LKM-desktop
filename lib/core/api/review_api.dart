import 'api_client.dart';

/// One pending board/column/project application, normalised across the three
/// domain payloads so the admin review tab renders them with one widget.
class ReviewApplication {
  const ReviewApplication({
    required this.id,
    required this.title,
    required this.summary,
    required this.reason,
    required this.status,
    this.slug,
    this.applicantId,
    this.createdAt,
  });

  final String id;
  final String title;
  final String summary;
  final String reason;
  final String status;
  final String? slug;
  final String? applicantId;
  final DateTime? createdAt;

  factory ReviewApplication.fromBoard(Map<String, dynamic> json) =>
      ReviewApplication(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        summary: '${json['description'] ?? ''}',
        reason: '${json['reason'] ?? ''}',
        status: '${json['status'] ?? ''}',
        slug: json['slug'] as String?,
        applicantId: json['applicant_id'] as String?,
        createdAt: _asDate(json['created_at']),
      );

  factory ReviewApplication.fromColumn(Map<String, dynamic> json) =>
      ReviewApplication(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        summary: '${json['description'] ?? ''}',
        reason: '${json['reason'] ?? ''}',
        status: '${json['status'] ?? ''}',
        applicantId: json['user_id'] as String?,
        createdAt: _asDate(json['created_at']),
      );

  factory ReviewApplication.fromProject(Map<String, dynamic> json) =>
      ReviewApplication(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        summary: '${json['summary'] ?? ''}',
        reason: '${json['description'] ?? ''}',
        status: '${json['status'] ?? ''}',
        applicantId: json['applicant_id'] as String?,
        createdAt: _asDate(json['created_at']),
      );
}

/// One article awaiting review (`GET /articles/pending`).
class PendingArticle {
  const PendingArticle({
    required this.slug,
    required this.title,
    required this.description,
    this.categoryTitle = '',
    this.published,
  });

  final String slug;
  final String title;
  final String description;
  final String categoryTitle;
  final DateTime? published;

  factory PendingArticle.fromJson(Map<String, dynamic> json) => PendingArticle(
    slug: '${json['slug'] ?? ''}',
    title: '${json['title'] ?? ''}',
    description: '${json['description'] ?? ''}',
    categoryTitle: '${json['category_title'] ?? ''}',
    published: _asDate(json['published']),
  );
}

DateTime? _asDate(Object? raw) =>
    DateTime.tryParse('${raw ?? ''}')?.toLocal();

/// Read side of the admin review queues.
///
/// The four lists are bearer-authenticated (the reviewer's own LKM session);
/// approving/rejecting applications is a 2FA admin-console action and lives
/// on [AdminApi], which replays the `admin_session` cookie.
class ReviewApi {
  const ReviewApi(this._client);

  final ApiClient _client;

  /// `GET /content/boards/applications` — pending board applications.
  Future<ApiPage<ReviewApplication>> boardApplications({
    int page = 1,
    int limit = 20,
    String status = 'pending',
  }) => _client.getPage(
    '/content/boards/applications',
    query: {'page': page, 'limit': limit, 'status': status},
    parseItem: ReviewApplication.fromBoard,
  );

  /// `GET /content/columns/applications` — pending column applications.
  Future<ApiPage<ReviewApplication>> columnApplications({
    int page = 1,
    int limit = 20,
    String status = 'pending',
  }) => _client.getPage(
    '/content/columns/applications',
    query: {'page': page, 'limit': limit, 'status': status},
    parseItem: ReviewApplication.fromColumn,
  );

  /// `GET /projects/applications` — pending project applications.
  Future<ApiPage<ReviewApplication>> projectApplications({
    int page = 1,
    int limit = 20,
    String status = 'pending',
  }) => _client.getPage(
    '/projects/applications',
    query: {'page': page, 'limit': limit, 'status': status},
    parseItem: ReviewApplication.fromProject,
  );

  /// `GET /articles/pending` — articles awaiting publication review.
  Future<ApiPage<PendingArticle>> pendingArticles({
    int page = 1,
    int limit = 20,
  }) => _client.getPage(
    '/articles/pending',
    query: {'page': page, 'limit': limit},
    parseItem: PendingArticle.fromJson,
  );

  /// `POST /articles/{slug}/review` — approve (publish) or reject.
  Future<void> reviewArticle(String slug, {required bool approve}) =>
      _client.post(
        '/articles/${Uri.encodeComponent(slug)}/review',
        body: {'approve': approve},
      );
}
