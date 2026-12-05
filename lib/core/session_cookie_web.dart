import 'dart:convert';

import 'package:dio/browser.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/services/udid.dart';

/// Opts a Dio client into the browser's cookie jar.
///
/// The browser only attaches cookies to a cross-origin request when the
/// request itself asks for credentials. The LKM auth API sets the shared
/// session cookie, so every request that publishes, adopts or clears it must
/// opt in.
void enableSharedCookieCredentials(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}

Dio _cookieClient(String serverUrl) {
  final client = Dio(
    BaseOptions(
      baseUrl: normalizeApiBase(serverUrl),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  enableSharedCookieCredentials(client);
  return client;
}

/// Adopts a shared web session the auth API already published as a cookie.
///
/// Runs before the app is built, so a browser that signed in on another LKM web
/// property starts signed in instead of asking for the same credentials again.
/// Skipped while the stored pair can still authenticate: adopting on every load
/// would mint a new child session each time.
Future<void> adoptSharedSession({
  required SharedPreferences prefs,
  required String serverUrl,
}) async {
  final base = normalizeApiBase(serverUrl);
  final stored = LkmTokenPair.tryFromPrefs(
    prefs.getString(apiTokenStoreKey(base)),
  );
  final now = DateTime.now();
  if (stored != null &&
      (stored.accessIsUsable(now) || stored.refreshIsUsable(now))) {
    return;
  }

  final client = _cookieClient(base);
  try {
    final response = await client.post<dynamic>(
      '/stargate/auth/login/session',
      data: {
        'device_id': await getUdid(),
        'device_name': await getDeviceName(),
        // model.ClientPlatformWeb, so a device list names this browser plainly.
        'platform': 1,
      },
    );
    final data = response.data;
    if (data is! Map) return;
    final pair = LkmTokenPair.fromResponse(Map<String, dynamic>.from(data));
    await prefs.setString(apiTokenStoreKey(base), jsonEncode(pair.toJson()));
  } on DioException {
    // 401 means no cookie (or one the server no longer honours): the login
    // screen is correct. Any other failure is equally harmless — the app keeps
    // whatever it already has.
  } on FormatException {
    // Malformed body from an incompatible deployment: treat as no session.
  } finally {
    client.close();
  }
}

/// Publishes the freshly issued session as the shared HttpOnly cookie.
///
/// Called after a successful sign-in on the web build. The cookie lets other
/// same-site LKM web pages adopt this session without asking for credentials
/// again; native builds have no cookie jar and use the no-op implementation.
Future<void> publishSharedSession({
  required String serverUrl,
  required String token,
}) async {
  if (token.isEmpty) return;
  final client = _cookieClient(serverUrl);
  try {
    await client.post<dynamic>(
      '/stargate/auth/session/cookie',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  } on DioException {
    // Best effort: the local session is already usable without the cookie.
  } finally {
    client.close();
  }
}

/// Ends the shared session, not just this app's copy of it.
///
/// Best-effort: the caller clears local state anyway, and an unreachable server
/// must not leave the person signed in on screen. Revoking the bearer session
/// (which also bumps token_version) is the caller's separate `/auth/logout`.
Future<void> clearSharedSession({
  required String serverUrl,
  String? token,
}) async {
  final client = _cookieClient(serverUrl);
  try {
    await client.post<dynamic>(
      '/stargate/auth/logout',
      options: Options(
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  } on DioException {
    // Ignored: see above.
  } finally {
    client.close();
  }
}
