import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:island/core/theme.dart';

import 'package:dio/dio.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' as legacy_material;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/accounts/account_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/network.dart';
import 'package:island/posts/posts_pod.dart';
import 'package:island/route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Signed-out stub: the real notifier reads the token store and hits the
/// network, which these settings-screen checks must not depend on.
class _SignedOutUserInfo extends UserInfoNotifier {
  @override
  Future<SnAccount?> build() async => null;
}

/// Answers timeline requests with an empty page and everything else with an
/// empty list, so no request leaves the test.
class _StubAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final payload = options.path.contains('/timeline')
        ? jsonEncode({'items': const [], 'next_cursor': null})
        : jsonEncode(const <dynamic>[]);
    return ResponseBody.fromString(
      payload,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

late AppRouter _router;
late ProviderContainer _container;
final _probedAddresses = <String>[];

/// Boots the real router at `/settings` with a real `SharedPreferences` store,
/// so the explore preferences are read exactly as the app reads them.
Future<void> _pumpSettings(
  WidgetTester tester,
  Map<String, Object> prefsValues, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en', 'US'),
}) async {
  _probedAddresses.clear();
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    pathProviderChannel,
    (call) async => '/tmp/lkm-settings-test',
  );
  addTearDown(
    () => messenger.setMockMethodCallHandler(pathProviderChannel, null),
  );

  _container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      lkmServerAddressProbeProvider.overrideWith((ref, address) async {
        _probedAddresses.add(address);
        return const LkmServerProbe(
          reachable: true,
          isLkmService: true,
          status: 'ok',
        );
      }),
      userInfoProvider.overrideWith(_SignedOutUserInfo.new),
      apiClientProvider.overrideWithValue(
        Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = _StubAdapter(),
      ),
    ],
  );
  addTearDown(_container.dispose);

  final router = _container.read(routerProvider);
  _router = router;
  final config = router.config();

  await tester.runAsync(() async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('settings-capture'),
        child: UncontrolledProviderScope(
          container: _container,
          child: EasyLocalization(
            supportedLocales: [locale],
            path: 'assets/i18n',
            saveLocale: false,
            startLocale: locale,
            child: Builder(
              builder: (context) => MaterialApp.router(
                routerConfig: config,
                debugShowCheckedModeBanner: false,
                // Exercise settings behavior without loading a GPU shader in the
                // headless test engine.
                theme: createAppTheme(
                  brightness,
                  _container.read(appSettingsProvider),
                ).copyWith(splashFactory: InkRipple.splashFactory),
                locale: locale,
                supportedLocales: [locale],
                // The app root supplies a legacy Material ancestor for packages
                // that still read Flutter's material library (dropdown_button2).
                builder: (context, child) => legacy_material.Material(
                  type: legacy_material.MaterialType.transparency,
                  child: child ?? const SizedBox.shrink(),
                ),
                localizationsDelegates: [
                  ...context.localizationDelegates,
                  ...GlobalMaterialLocalizations.delegates,
                  flutter_localizations.GlobalMaterialLocalizations.delegate,
                  flutter_localizations.GlobalCupertinoLocalizations.delegate,
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();

  final state = await config.routeInformationParser!
      .parseRouteInformationWithDependencies(
        RouteInformation(uri: Uri.parse('/settings')),
        tester.element(find.byType(MaterialApp)),
      );
  await config.routerDelegate.setNewRoutePath(state);
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

/// Tears the tree down and lets provider-scheduled timers fire, so the binding
/// sees none pending.
Future<void> _teardown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  _container.dispose();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _selectCategory(WidgetTester tester, String id) async {
  final row = find.byKey(ValueKey('settings-category-$id'));
  await tester.scrollUntilVisible(
    row,
    120,
    scrollable: find.descendant(
      of: find.byKey(const PageStorageKey('settings-category-scroll')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _captureSettings(WidgetTester tester, String name) async {
  final directory = Platform.environment['LKM_SETTINGS_SCREENSHOTS'];
  if (directory == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('settings-capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$directory/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('the explore category carries the timeline algorithm', (
    tester,
  ) async {
    await _pumpSettings(tester, const {});
    expect(_router.currentPath, '/settings');

    // The migration target: the algorithm controls moved out of the explore
    // sheet and into a settings category of their own.
    expect(find.text('Explore'), findsOneWidget);
    await _selectCategory(tester, 'Explore');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Timeline section'), findsOneWidget);
    expect(find.text('Preferred'), findsOneWidget);
    expect(find.text('Aggressive Mode'), findsOneWidget);

    // The section picker keeps the "Explore" (null) option and persists the
    // section the explore screen opens on.
    await tester.tap(find.byType(DropdownButton2<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Friends').last);
    await tester.pumpAndSettle();
    expect(
      _container.read(appSettingsProvider).exploreSettings.filter,
      'friends',
    );

    await _teardown(tester);
  });

  testWidgets('the ranking and aggressive controls persist their selection', (
    tester,
  ) async {
    await _pumpSettings(tester, const {});
    await _selectCategory(tester, 'Explore');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Personalized'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Top').last);
    await tester.pumpAndSettle();
    expect(_container.read(appSettingsProvider).exploreSettings.mode, 'top');

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      _container.read(appSettingsProvider).exploreSettings.aggressiveMode,
      isFalse,
    );

    // The timeline picks the change up on its own: the stored preference is
    // not enough, the explore feed has to re-rank without a restart.
    final timeline = _container.read(activityListProvider.notifier);
    _container
        .read(appSettingsProvider.notifier)
        .setExploreSettings(
          _container
              .read(appSettingsProvider)
              .exploreSettings
              .copyWith(mode: 'latest'),
        );
    expect(timeline.currentMode, 'latest');

    // Let the reload the change kicked off finish before the tree goes away.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await _teardown(tester);
  });
  testWidgets(
    'settings drafts survive rebuilds and search clearing restores the selected category',
    (tester) async {
      await _pumpSettings(tester, const {});
      await tester.enterText(
        find.byKey(const ValueKey('settings-fonts')),
        'Draft Font',
      );
      _container.read(appSettingsProvider.notifier).setThemeMode('dark');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('settings-fonts')))
            .controller!
            .text,
        'Draft Font',
      );
      await _selectCategory(tester, 'Connection');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('settings-lkm-url')),
        'https://draft.example',
      );
      await tester.enterText(find.byType(SearchBar), 'font');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Clear'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('settings-lkm-url')), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('settings-lkm-url')))
            .controller!
            .text,
        'https://draft.example',
      );
      await _teardown(tester);
    },
  );

  testWidgets(
    'connection testing probes the draft without switching the saved server',
    (tester) async {
      await _pumpSettings(tester, const {});
      await _selectCategory(tester, 'Connection');
      await tester.pumpAndSettle();
      final saved = _container.read(lkmServerUrlProvider);
      await tester.enterText(
        find.byKey(const ValueKey('settings-lkm-url')),
        'not a server',
      );
      await tester.tap(find.byTooltip('Test connection'));
      await tester.pumpAndSettle();
      expect(_probedAddresses, isEmpty);
      expect(_container.read(lkmServerUrlProvider), saved);

      await tester.enterText(
        find.byKey(const ValueKey('settings-lkm-url')),
        'https://candidate.example',
      );
      await tester.tap(find.byTooltip('Test connection'));
      await tester.pumpAndSettle();
      expect(_probedAddresses, ['https://candidate.example']);
      expect(_container.read(lkmServerUrlProvider), saved);
      expect(find.text('settingsLkmServerHealthy'.tr()), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('settings-lkm-url')),
        'https://another.example',
      );
      await tester.pumpAndSettle();
      expect(find.text('settingsLkmServerHealthy'.tr()), findsNothing);
      expect(_probedAddresses, ['https://candidate.example']);
      await _teardown(tester);
    },
  );
  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('settings category panel fits and selects in ${brightness.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (family, asset) in [
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
        ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
        (
          'packages/material_symbols_icons/MaterialSymbolsRounded',
          'packages/material_symbols_icons/lib/fonts/MaterialSymbolsRounded.ttf',
        ),
        (
          'packages/material_symbols_icons/MaterialSymbolsOutlined',
          'packages/material_symbols_icons/lib/fonts/MaterialSymbolsOutlined.ttf',
        ),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
      }
      await _pumpSettings(
        tester,
        const {},
        brightness: brightness,
        locale: const Locale('zh', 'CN'),
      );
      expect(
        find.byKey(const ValueKey('settings-category-panel')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<ListTile>(
              find.byKey(const ValueKey('settings-category-Appearance')),
            )
            .selected,
        isTrue,
      );
      await _selectCategory(tester, 'Navigation');
      expect(
        tester
            .widget<ListTile>(
              find.byKey(const ValueKey('settings-category-Navigation')),
            )
            .selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
      await _captureSettings(tester, 'settings-panel-${brightness.name}');
      await _teardown(tester);
    });
  }
}
