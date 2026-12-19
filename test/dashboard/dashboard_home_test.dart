import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/widgets/home_welcome.dart';
import 'package:island/dashboard/screens/dash.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/debug/home_preview_data.dart';
import 'package:island/debug/home_preview.dart';
import 'package:island/route.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

late Map<String, dynamic> _translations;

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      _translations;
}

class _Router extends RootStackRouter {
  _Router(this.home);
  final Widget home;

  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: DashboardRoute.name,
      path: '/',
      builder: (_, _) => home,
    ),
    for (final name in [HubRoute.name, ExamHallRoute.name, EventHubRoute.name])
      NamedRouteDef(
        name: name,
        path: '/$name',
        builder: (_, _) => Scaffold(body: Text(name)),
      ),
  ];
}

Future<(_Router, GlobalKey)> _pump(
  WidgetTester tester,
  Size size, {
  bool dark = false,
  double textScale = 1,
  List<String>? layout,
  bool offline = false,
  bool showClock = false,
  bool shell = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    kAppDashboardConfig: jsonEncode(
      DashboardConfig(
        verticalLayouts: layout ?? [],
        horizontalLayouts: layout ?? [],
        showSearchBar: false,
        showClockAndCountdown: showClock,
      ).toJson(),
    ),
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      weatherSnapshotProvider.overrideWith((ref) async => homePreviewWeather()),
      lkmMeProvider.overrideWith((ref) async => null),
      dashboardEntriesProvider.overrideWith((ref, kind) async {
        if (offline && kind == 'questions') throw StateError('Offline');
        return homePreviewEntries(kind);
      }),
      pointsLeaderboardProvider.overrideWith(
        (ref, period) async => homePreviewLeaderboard,
      ),
    ],
  );
  addTearDown(container.dispose);
  final previous = debugDefaultTargetPlatformOverride;
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  final themes = createAppThemeSet(container.read(appSettingsProvider));
  debugDefaultTargetPlatformOverride = previous;
  final key = GlobalKey();
  final router = _Router(
    RepaintBoundary(
      key: key,
      child: shell
          ? const HomePreviewShell(child: DashboardGrid())
          : const Scaffold(body: DashboardGrid()),
    ),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: EasyLocalization(
        supportedLocales: const [Locale('zh', 'CN')],
        startLocale: const Locale('zh', 'CN'),
        path: 'assets/i18n',
        assetLoader: const _Translations(),
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp.router(
            routerConfig: router.config(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              ...context.localizationDelegates,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: dark ? themes.dark : themes.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    _translations =
        jsonDecode(await rootBundle.loadString('assets/i18n/zh-CN.json'))
            as Map<String, dynamic>;
    for (final (family, asset) in [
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
  });

  for (final (name, size, dark, scale) in [
    ('desktop', const Size(1440, 1000), false, 1.0),
    ('phone', const Size(390, 844), false, 1.0),
    ('short', const Size(844, 390), false, 1.0),
    ('large-text', const Size(320, 568), true, 2.0),
  ]) {
    testWidgets('$name: home fits and content stays scrollable', (
      tester,
    ) async {
      final (_, key) = await _pump(tester, size, dark: dark, textScale: scale);
      expect(find.byType(HomeWelcome), findsOneWidget);
      expect(find.byType(HomeLaunchpad), findsOneWidget);
      expect(find.byType(ClockCard), findsNothing);
      expect(find.byKey(const Key('home-intro')), findsNothing);
      expect(find.text('问答'), findsOneWidget);
      expect(find.byKey(const Key('home-shortcut-projects')), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (scale == 1 && size.height >= 800) {
        final entry = find.text('为什么天空是蓝色，而日落是红色？');
        expect(entry, findsOneWidget);
        expect(tester.getBottomLeft(entry).dy, lessThan(size.height));
        expect(
          tester.getSize(find.byKey(const Key('home-navigation'))).height,
          lessThanOrEqualTo(120),
        );
      }
      final output = Platform.environment['HOME_SCREENSHOT_DIR'];
      if (output != null) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$output/lkm-home-$name.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'project shortcut opens the projects tab; competition opens hall',
    (tester) async {
      final (router, _) = await _pump(tester, const Size(1440, 1000));
      await tester.tap(find.byKey(const Key('home-start-projects')));
      await tester.pumpAndSettle();
      expect(router.current.name, HubRoute.name);
      expect(router.current.argsAs<HubRouteArgs>().initialTab, 2);
      await router.maybePop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-shortcut-projects')));
      await tester.pumpAndSettle();
      expect(router.current.name, HubRoute.name);
      expect(router.current.argsAs<HubRouteArgs>().initialTab, 2);
      await router.maybePop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-shortcut-competitions')));
      await tester.pumpAndSettle();
      expect(router.current.name, ExamHallRoute.name);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final showClock in [false, true]) {
    testWidgets(
      '${showClock ? 'clock' : 'date'} shows hover and press feedback and opens my calendar',
      (tester) async {
        final (router, key) = await _pump(
          tester,
          const Size(1440, 1000),
          showClock: showClock,
        );
        final calendar = find.byKey(
          Key(showClock ? 'home-clock-calendar' : 'home-calendar'),
        );
        expect(
          tester.getSize(calendar).width,
          lessThan(400),
          reason:
              'calendar feedback should surround the content, not the whole row',
        );
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        Future<Uint8List> pixels() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          return data!.buffer.asUint8List();
        }

        final idle = await tester.runAsync(pixels);
        final mouse = await tester.createGesture(
          kind: ui.PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(calendar));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final hovered = await tester.runAsync(pixels);
        expect(
          listEquals(idle, hovered),
          isFalse,
          reason: 'hover must visibly highlight the date',
        );
        await mouse.down(tester.getCenter(calendar));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final pressed = await tester.runAsync(pixels);
        expect(
          listEquals(hovered, pressed),
          isFalse,
          reason: 'press must produce visible feedback',
        );
        await mouse.up();
        await tester.pumpAndSettle();
        expect(router.current.name, EventHubRoute.name);
        expect(router.current.argsAs<EventHubRouteArgs>().name, 'me');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final dark in [false, true]) {
    testWidgets('desktop shell renders in ${dark ? 'dark' : 'light'} mode', (
      tester,
    ) async {
      final (_, key) = await _pump(
        tester,
        const Size(1440, 1000),
        dark: dark,
        shell: true,
      );
      expect(tester.takeException(), isNull);
      final output = Platform.environment['HOME_SCREENSHOT_DIR'];
      if (output != null) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$output/lkm-shell-${dark ? 'dark' : 'light'}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.byKey(const Key('workbench-sidebar-toggle')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('saved order remains intact and a failed section is isolated', (
    tester,
  ) async {
    await _pump(
      tester,
      const Size(600, 1200),
      layout: ['projects', 'questions'],
      offline: true,
    );
    await tester.scrollUntilVisible(
      find.text('此区块加载失败'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('重试'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('一起搭建低成本的校园气象站'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('一起搭建低成本的校园气象站'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('招募项目')).dy,
      lessThan(tester.getTopLeft(find.text('悬赏问答')).dy),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (size, scale) in [
    (const Size(1100, 900), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets(
      'the saved clock option fits at ${size.width} with text scale $scale',
      (tester) async {
        await _pump(tester, size, showClock: true, textScale: scale);
        expect(find.byType(ClockCard), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'weather, chats and notifications render without a guest session',
    (tester) async {
      await _pump(
        tester,
        const Size(1440, 1000),
        layout: ['weather', 'chatList', 'notifications'],
      );
      expect(find.byType(WeatherCard), findsOneWidget);
      expect(find.byType(ChatListCard), findsOneWidget);
      expect(find.byType(NotificationsCard), findsOneWidget);
      expect(find.text('18°'), findsOneWidget);
      expect(find.text('登录后查看最近聊天'), findsOneWidget);
      expect(find.text('登录后查看你的通知'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
