import 'package:island/core/mock/mock_config.dart';

/// Canned responses for the endpoints the app needs to boot and render.
///
/// Shapes follow the service contract, not the client's Dart types: field
/// names are `snake_case` (the SDK's `json_serializable` runs with
/// `field_rename: snake`), and only the endpoints that genuinely answer
/// **without** the `{code, message, data}` envelope are marked bare.
///
/// Add a fixture by appending an entry to [mockRoutes]; the interceptor matches
/// on method + path and falls back to [unmatched] for everything else.
class MockFixtures {
  MockFixtures._();

  static final DateTime _now = DateTime.now();

  static String _iso(DateTime value) => value.toUtc().toIso8601String();

  // ---------------------------------------------------------------- account

  /// `GET /stargate/accounts/me` — **bare**, no envelope.
  ///
  /// `UserInfoNotifier._requestUser` reads this through the raw Dio and hands
  /// `response.data` straight to `SnAccount.fromJson`, so wrapping it in an
  /// envelope would make the parse fail and strand the startup splash. The
  /// service deliberately answers bare here (see the module docstring in
  /// `LKM-service/app/modules/interaction/stargate_accounts_router.py`).
  static Map<String, dynamic> account() {
    final profile = <String, dynamic>{
      'id': kMockUserId,
      'bio': 'Mock account for offline UI work.',
      'picture': null,
      'background': null,
      'verification': null,
      'active_badge': null,
      'username_color': null,
      'links': const <dynamic>[],
      'experience': 1280,
      'level': 7,
      'social_credits': 100.0,
      'social_credits_level': 1,
      'leveling_progress': 0.42,
      'created_at': _iso(_now),
      'updated_at': _iso(_now),
      'deleted_at': null,
    };
    return <String, dynamic>{
      'id': kMockUserId,
      'name': kMockUsername,
      'nick': 'Mock User',
      'language': 'zh_CN',
      'region': '',
      'is_superuser': true,
      'automated_id': null,
      'profile': profile,
      'perk_subscription': null,
      'badges': const <dynamic>[],
      'contacts': const <dynamic>[],
      'activated_at': _iso(_now),
      'created_at': _iso(_now),
      'updated_at': _iso(_now),
      'deleted_at': null,
    };
  }

  // ------------------------------------------------------------------ auth

  /// `POST /auth/refresh` — enveloped, read by `ApiSession._pairFromEnvelope`.
  ///
  /// The mock token is minted with a one-year expiry, so a refresh should never
  /// actually be attempted; this exists so a forced refresh (or a fixture edit
  /// that shortens the expiry) degrades into a re-login loop instead of an
  /// unhandled exception.
  static Map<String, dynamic> tokenPair() {
    final access = buildMockJwt(subject: kMockUserId);
    final refresh = buildMockJwt(
      subject: kMockUserId,
      validFor: const Duration(days: 365),
    );
    return <String, dynamic>{
      'access_token': access,
      'refresh_token': refresh,
    };
  }

  /// `GET /health` — enveloped; `LkmServerProbe` reads `status` + dependencies.
  ///
  /// Answering `ok` keeps the settings screen from reporting the mock server as
  /// unreachable, so a server-address probe during mock work reads as healthy.
  static Map<String, dynamic> health() => <String, dynamic>{
    'status': 'ok',
    'db': {'status': 'ok'},
    'redis': {'status': 'ok'},
    'auth': {'status': 'ok'},
  };

  // ------------------------------------------------------------------ lists

  /// An empty page, the shape `ApiClient.getPage` understands.
  ///
  /// `items`/`total`/`page`/`pages` rather than a bare `[]`, so paginated
  /// screens render their empty state instead of throwing on a shape mismatch.
  static Map<String, dynamic> emptyPage() => <String, dynamic>{
    'items': const <dynamic>[],
    'total': 0,
    'page': 1,
    'pages': 1,
  };

  /// Wraps [data] in the service's success envelope.
  static Map<String, dynamic> envelope(Object? data) => <String, dynamic>{
    'code': 0,
    'message': 'ok',
    'data': data,
    'request_id': 'mock',
  };
}

/// One canned endpoint.
///
/// [bare] means the response body is [body] verbatim; otherwise it is wrapped
/// in the `{code, message, data}` envelope the `ApiClient` unwraps. Getting this
/// wrong is the most common fixture bug — a bare endpoint answered with an
/// envelope parses into garbage rather than failing loudly.
class MockRoute {
  const MockRoute({
    required this.method,
    required this.path,
    required this.body,
    this.bare = false,
    this.statusCode = 200,
    this.totalHeader,
  });

  final String method;

  /// Path **relative to the Dio base URL**, without a leading `/api/v1` —
  /// e.g. `/stargate/accounts/me`.
  final String path;

  final Object? Function() body;
  final bool bare;
  final int statusCode;

  /// Value for the `X-Total` header, for endpoints that paginate via headers.
  final String? totalHeader;

  bool matches(String method, String path) {
    if (this.method.toUpperCase() != method.toUpperCase()) return false;
    final actual = path.split('?').first;
    if (actual == this.path) return true;
    // `/stargate/accounts/{name}` style endpoints: match on the prefix when the
    // fixture path ends with a wildcard segment.
    if (this.path.endsWith('/*')) {
      final prefix = this.path.substring(0, this.path.length - 1);
      return actual.startsWith(prefix);
    }
    return false;
  }
}

/// Every endpoint the mock server answers.
///
/// Deliberately short: a mock run only needs enough to get past the startup
/// splash and render the shells. Anything else falls through to
/// `MockFixtures.envelope(null)`, and the interceptor logs the path so the
/// missing fixture is obvious.
final List<MockRoute> mockRoutes = <MockRoute>[
  MockRoute(
    method: 'GET',
    path: '/stargate/accounts/me',
    body: MockFixtures.account,
    bare: true,
  ),
  MockRoute(
    method: 'GET',
    path: '/stargate/accounts/*',
    body: MockFixtures.account,
    bare: true,
  ),
  MockRoute(
    method: 'GET',
    path: '/health',
    body: MockFixtures.health,
  ),
  MockRoute(
    method: 'POST',
    path: '/auth/refresh',
    body: MockFixtures.tokenPair,
  ),
];
