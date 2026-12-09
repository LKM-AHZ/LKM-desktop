import 'dart:convert';

/// Whether to talk to an external third-party mock server.
///
/// Enable with `--dart-define=MOCK_EXTERNAL=true`, optionally together with
/// `--dart-define=MOCK_SERVER_URL=http://127.0.0.1:4010` (Prism) or
/// `http://127.0.0.1:8080` (WireMock). It is a compile-time constant, so a
/// release build that does not pass the define cannot reach any mock path.
///
/// In this mode requests reach the mock server; the fake signed-in session and
/// the loopback WebSocket are still used, because neither mock server implements
/// token signing or the realtime gateway. See `tools/mock/mock.sh`.
const bool kMockExternalEnabled = bool.fromEnvironment('MOCK_EXTERNAL');

/// Base URL of the external mock server (only read when
/// [kMockExternalEnabled]). Matches `tools/mock/mock.sh` defaults.
const String kMockServerUrl = String.fromEnvironment(
  'MOCK_SERVER_URL',
  defaultValue: 'http://127.0.0.1:4010',
);

/// The account id every mock response is built around.
///
/// Seeded into the fake token's `user_id` claim, so `ApiSession.userId` — which
/// several screens compare against a fetched account — resolves to this value
/// and matches the mocked account rather than reading as somebody else.
const String kMockUserId = '00000000-0000-4000-8000-000000000001';

/// Username the mocked account answers to, used by
/// `/stargate/accounts/{username}`.
const String kMockUsername = 'mockuser';

/// Builds an unsigned JWT carrying the claims the client actually reads.
///
/// Nothing verifies it: `decodeJwtExpiry` only needs `exp` to know when to
/// refresh, and `ApiSession.userId` reads `user_id`/`sub`. A real server would
/// reject this token; the mock servers do not validate it.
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
