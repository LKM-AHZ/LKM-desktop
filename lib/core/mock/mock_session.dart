import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:island/core/api/api_session.dart';
import 'package:island/core/config.dart';
import 'package:island/core/mock/mock_config.dart';

/// Seeds a signed-in session so the app boots past the login gate.
///
/// `AppWrapper` renders the main shell on `lkmApiSessionProvider.isSignedIn`,
/// and `ApiSession` decides that from the token pair it reads out of
/// `SharedPreferences` at construction. Nothing in a mock run performs a real
/// login, so the pair is written to the same scoped key the session reads —
/// `apiTokenStoreKey(serverUrl)` — before any provider is built.
///
/// Writing to the scoped key matters: the session deliberately discards the
/// unscoped legacy `lkm_api_token_pair`, so seeding that one would be wiped on
/// the next boot and land on the login screen again.
Future<void> seedMockSession(SharedPreferences prefs) async {
  if (!kMockSessionEnabled) return;

  // An external mock server is addressed by the compile-time URL, not by
  // whatever address the previous real run stored.
  final serverUrl = kMockExternalEnabled
      ? kMockServerUrl
      : prefs.getString(kLkmServerStoreKey) ?? kLkmServerDefault;
  final access = buildMockJwt(subject: kMockUserId);
  final refresh = buildMockJwt(subject: kMockUserId);

  await prefs.setString(
    apiTokenStoreKey(serverUrl),
    jsonEncode(<String, dynamic>{
      'access_token': access,
      'refresh_token': refresh,
      'access_expires_at': DateTime.now()
          .add(const Duration(days: 365))
          .toUtc()
          .toIso8601String(),
      'refresh_expires_at': DateTime.now()
          .add(const Duration(days: 365))
          .toUtc()
          .toIso8601String(),
    }),
  );
}
