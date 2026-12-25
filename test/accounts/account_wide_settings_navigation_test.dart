import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/me/account_settings.dart';
import 'package:island/chat/transport/chat_provider.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/config.dart';
import 'package:island/core/database.dart' show databaseProvider;
import 'package:island/data/database.dart';
import 'package:island/notifications/pods/notification.dart';
import 'package:island/route.dart';
import 'package:island/route.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AccountAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions request,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    Object? data;
    if (request.path.endsWith('/auth/settings')) {
      data = {'email': 'alice@example.test', 'has_2fa': false};
    } else if (request.path.endsWith('/passkey/credentials')) {
      data = <Object>[];
    } else {
      data = {
        'id': 'user-1',
        'user_id': 'user-1',
        'username': 'alice',
        'nickname': 'Alice',
        'account_level': 'normal',
        'role': 'member',
      };
    }
    return ResponseBody.fromString(
      jsonEncode({'code': 0, 'message': 'ok', 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('wide account page opens account settings in the detail pane', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      apiTokenStoreKey('https://example.test'): jsonEncode({
        'access_token': 'test-token',
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final session = ApiSession(
      prefs: prefs,
      serverUrl: 'https://example.test',
      dio: Dio()..httpClientAdapter = _AccountAdapter(),
    );
    addTearDown(session.dispose);
    final router = AppRouter();

    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en', 'US')],
          path: 'assets/i18n',
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp.router(
              locale: const Locale('en', 'US'),
              supportedLocales: const [Locale('en', 'US')],
              localizationsDelegates: context.localizationDelegates,
              routerConfig: router.config(),
              builder: (context, child) => ProviderScope(
                overrides: [
                  sharedPreferencesProvider.overrideWithValue(prefs),
                  lkmApiSessionProvider.overrideWithValue(session),
                  databaseProvider.overrideWithValue(AppDatabase.web()),
                  myFollowingProvider.overrideWith(
                    (ref) async => const <Never>[],
                  ),
                  realtimeEventsProvider.overrideWith(
                    (ref) => const Stream.empty(),
                  ),
                  chatClientProvider.overrideWith((ref) async => null),
                ],
                child: child!,
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });

    await router.navigate(const AccountRoute());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Profile Settings'), findsOneWidget);

    await tester.tap(find.text('Profile Settings'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(AccountSettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
