import 'package:dio/browser.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opts a Dio client into the browser's cookie jar.
///
/// The browser only attaches cookies to a cross-origin request when the
/// request itself asks for credentials, and Dio's browser adapter defaults to
/// not asking. The API shares the registrable domain with the console but not
/// the origin, so every request that relies on the cookie — and only those —
/// needs this.
void enableSharedCookieCredentials(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}

/// Adopts a session the console already signed in in this browser.
///
/// LKM deployment: no-op. The shared cookie sign-in is served by the old
/// Solian console at `/stargate/auth/login/session`, which LKM-service does not
/// expose. Adopting needs a matching shared login page on the LKM website
/// first; until then this would only fail on every web load.
Future<void> adoptSharedSession({
  required SharedPreferences prefs,
  required String serverUrl,
}) async {}

/// Ends the shared session, not just this app's copy of it.
///
/// LKM deployment: no-op for the same reason as [adoptSharedSession]. The old
/// `/stargate/auth/logout` cookie route does not exist here, so there is no
/// shared session to end.
Future<void> clearSharedSession({
  required String serverUrl,
  String? token,
}) async {}
