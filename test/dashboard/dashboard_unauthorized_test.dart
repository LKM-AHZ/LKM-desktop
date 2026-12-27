import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/screens/dash.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/widgets/dashboard_utilities.dart';
import 'package:island/dashboard/widgets/dashboard_home_header.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/debug/home_preview_data.dart';
import 'package:island/mini_apps/models/mini_app_manifest.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/core/api/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Signed-out stub: the real notifier would read the token store and hit the
/// network, which the guest view must not depend on.
class _SignedOutUserInfo extends UserInfoNotifier {
  @override
  Future<SnAccount?> build() async => null;
}

Widget _wrap({required Brightness brightness}) {
  return EasyLocalization(
    supportedLocales: const [Locale('en')],
    path: 'assets/i18n',
    saveLocale: false,
    child: Builder(
      builder: (context) => MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en')],
        localizationsDelegates: context.localizationDelegates,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: brightness,
          ),
        ),
        home: const Scaffold(body: DashboardGrid()),
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required Brightness brightness,
}) async {
  SharedPreferences.setMockInitialValues({
    kAppDashboardConfig: jsonEncode({
      'vertical_layouts': [],
      'horizontal_layouts': [],
      'show_clock_and_countdown': false,
      'show_search_bar': true,
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) => prefs),
          weatherSnapshotProvider.overrideWith(
            (ref) async => homePreviewWeather(),
          ),
          lkmMeProvider.overrideWith((ref) async => null),
          userInfoProvider.overrideWith(_SignedOutUserInfo.new),
          miniAppCatalogProvider.overrideWith(
            (ref) async => parseMiniAppCatalog(
              await rootBundle.loadString('assets/webf/manifest.json'),
            ),
          ),
          dashboardEntriesProvider.overrideWith((ref, kind) async => []),
          pointsLeaderboardProvider.overrideWith(
            (ref, period) async => const ApiPage.empty(),
          ),
        ],
        child: _wrap(brightness: brightness),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('signed-out dashboard shows the welcome card with a login CTA', (
    tester,
  ) async {
    await _pump(
      tester,
      size: const Size(400, 800),
      brightness: Brightness.light,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(DashboardGrid), findsOneWidget);
    expect(find.byType(DashboardIdentityCard), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-guest-card')), findsOneWidget);
    expect(find.text('Welcome to Phientist'), findsOneWidget);
    expect(find.text('Sign in to keep exploring'), findsOneWidget);
    expect(find.textContaining('Sync your points'), findsOneWidget);
    expect(find.text('Sign in / Register'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dashboard-login-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('dashboard-personal-overview')),
      findsNothing,
    );
  });

  testWidgets('guest dashboard renders in dark mode on a wide pane', (
    tester,
  ) async {
    await _pump(
      tester,
      size: const Size(1200, 800),
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('dashboard-guest-card')), findsOneWidget);
    expect(find.text('Sign in to keep exploring'), findsOneWidget);
    expect(find.byType(DashboardHomeHeader), findsOneWidget);
  });
}
