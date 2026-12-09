import 'dart:convert';

/// Whether the app runs against in-process fixtures instead of a real server.
///
/// Enable with `--dart-define=USE_MOCK_API=true`. It is a compile-time
/// constant, so a release build that does not pass the define cannot reach any
/// of the mock code paths at all.
///
/// This exists so UI work does not need the LKM-service stack running: the
/// app boots signed in as a fake account and every request is answered from
/// `lib/core/mock/fixtures.dart`.
const bool kMockApiEnabled = bool.fromEnvironment('USE_MOCK_API');

/// Whether to talk to an external third-party mock server instead of the
/// in-process fixtures.
///
/// Enable with `--dart-define=MOCK_EXTERNAL=true`, optionally together with
/// `--dart-define=MOCK_SERVER_URL=http://127.0.0.1:4010` (Prism) or
/// `http://127.0.0.1:8080` (WireMock). In this mode the Dio interceptor is
/// **not** installed, so requests reach the mock server; the fake signed-in
/// session and the loopback WebSocket are still used, because neither mock
/// server implements token signing or the realtime gateway.
const bool kMockExternalEnabled = bool.fromEnvironment('MOCK_EXTERNAL');

/// Base URL of the external mock server (only read when
/// [kMockExternalEnabled]). Matches `tools/mock/mock.sh` defaults.
const String kMockServerUrl = String.fromEnvironment(
  'MOCK_SERVER_URL',
  defaultValue: 'http://127.0.0.1:4010',
);

/// Whether this run needs the fake signed-in session, whichever mock transport
/// is in use (in-process fixtures or an external server).
const bool kMockSessionEnabled = kMockApiEnabled || kMockExternalEnabled;

/// Whether unmatched requests should be answered instead of failing.
///
/// A mock run is only useful if an endpoint nobody wrote a fixture for does
/// not blow the screen up. With this on, unknown paths get an empty envelope
/// and a log line naming the path, which is the list of fixtures still to
/// write. Turn it off (`--dart-define=MOCK_STRICT=true`) to make every
/// unhandled path surface as a 404 instead.
const bool kMockLenient = !bool.fromEnvironment('MOCK_STRICT');

/// Artificial latency before a fixture is returned.
///
/// Zero by default, which makes navigation feel instant and keeps widget tests
/// deterministic. Pass e.g. `--dart-define=MOCK_DELAY_MS=400` to see loading
/// states, skeletons and shimmer placeholders that a real network would show.
const int kMockDelayMs = int.fromEnvironment('MOCK_DELAY_MS', defaultValue: 0);

/// The account id every mock response is built around.
///
/// Seeded into the fake token's `user_id` claim, so `ApiSession.userId` — which
/// several screens compare against a fetched account — resolves to this value
/// and matches the account fixture rather than reading as somebody else.
const String kMockUserId = '00000000-0000-4000-8000-000000000001';

/// Username the mock account answers to, used by `/stargate/accounts/{name}`.
const String kMockUsername = 'mockuser';

/// Builds an unsigned JWT carrying the claims the client actually reads.
///
/// Nothing verifies it: `decodeJwtExpiry` only needs `exp` to know when to
/// refresh, and `ApiSession.userId` reads `user_id`/`sub`. A real server would
/// reject this token, which is exactly why the mock interceptor also has to
/// short-circuit every request — see `mock_interceptor.dart`.
String buildMockJwt({
  required String subject,
  Duration validFor = const Duration(days: 365),
}) {
  String segment(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');

  final expiresAt = DateTime.now().add(validFor);
  final header = segment({'alg': 'none', 'typ': 'JWT'});
  final payload = segment({
    'sub': subject,
    'user_id': subject,
    'exp': expiresAt.millisecondsSinceEpoch ~/ 1000,
    'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
  });
  // The signature is never checked client-side; an empty one keeps this
  // obviously fake and makes it impossible to mistake for a captured token.
  return '$header.$payload.';
}
