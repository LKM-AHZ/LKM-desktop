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
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/dashboard/screens/dash.dart';
import 'package:island/dashboard/models/mobile_dashboard_layout.dart';
import 'package:island/dashboard/pods/mobile_dashboard_layout.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/widgets/community_spotlight.dart';
import 'package:island/dashboard/widgets/dashboard_hero.dart';
import 'package:island/dashboard/widgets/dashboard_home_header.dart';
import 'package:island/dashboard/widgets/dashboard_utilities.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/debug/home_preview.dart';
import 'package:island/debug/home_preview_data.dart';
import 'package:island/mini_apps/models/mini_app_manifest.dart';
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
    for (final name in [
      HubRoute.name,
      ExamHallRoute.name,
      EventHubRoute.name,
      ProgressRoute.name,
      MyContentRoute.name,
      ExploreRoute.name,
    ])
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
  bool shell = false,
  bool emptyAgenda = false,
  Map<String, Object> extraPrefs = const {},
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
        showClockAndCountdown: false,
      ).toJson(),
    ),
    ...extraPrefs,
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      weatherSnapshotProvider.overrideWith((ref) async => homePreviewWeather()),
      lkmMeProvider.overrideWith((ref) async => null),
      miniAppCatalogProvider.overrideWith(
        (ref) async => parseMiniAppCatalog(
          await rootBundle.loadString('assets/webf/manifest.json'),
        ),
      ),
      dashboardEntriesProvider.overrideWith((ref, kind) async {
        if (offline && kind == 'questions') throw StateError('Offline');
        if (emptyAgenda && kind == 'competitions') {
          return <DashboardEntry>[];
        }
        return homePreviewEntries(kind);
      }),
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
        supportedLocales: const [Locale('zh')],
        startLocale: const Locale('zh'),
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

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  final output = Platform.environment['DASHBOARD_V2_SCREENSHOT_DIR'];
  if (output == null) return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(output).createSync(recursive: true);
    File('$output/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    _translations =
        jsonDecode(await rootBundle.loadString('assets/i18n/zh.json'))
            as Map<String, dynamic>;
    for (final (family, asset) in [
      ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
      ('Nunito', 'assets/fonts/Nunito-Bold.ttf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Bold.otf'),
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

  testWidgets('V2 desktop shell shows every approved block without overflow', (
    tester,
  ) async {
    final (_, key) = await _pump(tester, const Size(1610, 1006), shell: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(DashboardHomeHeader), findsOneWidget);
    expect(find.byType(DashboardHeroCard), findsOneWidget);
    expect(find.byType(DashboardNextUpCard), findsOneWidget);
    expect(find.byType(DashboardMiniAppsPanel), findsOneWidget);
    expect(find.byType(DashboardIdentityCard), findsOneWidget);
    expect(find.byType(CommunitySpotlight), findsOneWidget);
    expect(find.text('欢迎来到理科迷'), findsOneWidget);
    expect(find.text('登录，继续你的探索'), findsOneWidget);
    expect(find.text('便签'), findsOneWidget);
    expect(find.text('番茄钟'), findsOneWidget);
    expect(find.text('继续 · CONTINUE'), findsNothing);
    expect(find.text('本周推荐 · FEATURED'), findsOneWidget);
    expect(find.text('查看项目'), findsOneWidget);
    expect(find.text('本周精选'), findsOneWidget);
    expect(
      tester
          .widgetList<CommunityDashboardCard>(
            find.byType(CommunityDashboardCard),
          )
          .map((card) => card.kind),
      ['questions', 'projects', 'columns', 'competitions'],
    );
    await _capture(tester, key, 'flutter-v2-full-shell');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -760));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'flutter-v2-scrolled');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('V2 content fills a 1382 wide workbench pane like the mock', (
    tester,
  ) async {
    final (_, key) = await _pump(tester, const Size(1382, 938));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('dashboard-guest-card')), findsOneWidget);
    final guestHeight = tester
        .getSize(find.byKey(const ValueKey('dashboard-guest-card')))
        .height;
    expect(guestHeight, 186);
    expect(tester.getSize(find.byType(DashboardNextUpCard)).height, 190);
    expect(tester.getSize(find.byType(DashboardMiniAppsPanel)).height, 186);
    await _capture(tester, key, 'flutter-v2-content');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a failed spotlight section leaves public cards usable', (
    tester,
  ) async {
    final (_, _) = await _pump(tester, const Size(1382, 1000), offline: true);
    expect(find.text('此区块加载失败'), findsWidgets);
    expect(find.text('重试'), findsWidgets);
    expect(find.text('一起搭建低成本的校园气象站'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('V2 dashboard remains scrollable in dark mode on a phone', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 844), dark: true, textScale: 1.25);
    expect(tester.takeException(), isNull);
    expect(find.byType(CommunitySpotlight), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1100));
    await tester.pumpAndSettle();
    expect(find.text('竞赛'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('saved section order is honoured by the lower community grid', (
    tester,
  ) async {
    await _pump(
      tester,
      const Size(1382, 1000),
      layout: ['projects', 'questions', 'competitions', 'columns'],
    );
    expect(
      tester
          .widgetList<CommunityDashboardCard>(
            find.byType(CommunityDashboardCard),
          )
          .map((card) => card.kind),
      ['projects', 'questions', 'competitions', 'columns'],
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the date above the greeting opens the activity calendar', (
    tester,
  ) async {
    await _pump(tester, const Size(1382, 938));
    final date = find.byKey(const ValueKey('dashboard-home-date'));
    expect(date, findsOneWidget);

    await tester.tap(date);
    await tester.pumpAndSettle();

    expect(find.text(EventHubRoute.name), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tapping the next-up card opens the activity calendar', (
    tester,
  ) async {
    await _pump(tester, const Size(1382, 938));
    final card = find.byKey(const ValueKey('dashboard-next-up-card'));
    expect(card, findsOneWidget);

    // Tap the "接下来" heading, not one of the agenda rows inside the card.
    await tester.tapAt(tester.getTopLeft(card) + const Offset(70, 31));
    await tester.pumpAndSettle();

    expect(find.text(EventHubRoute.name), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('phone dashboard uses the compact module layout by default', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 900));
    expect(tester.takeException(), isNull);

    expect(tester.getSize(find.byType(DashboardHeroCard)).height, 162);
    expect(
      tester.getSize(find.byType(DashboardNextUpCard)).height,
      lessThan(150),
    );
    expect(
      tester.getSize(find.byType(DashboardMiniAppsPanel)).height,
      lessThan(170),
    );
    expect(
      tester.getSize(find.byType(DashboardIdentityCard)).height,
      lessThan(100),
    );
    expect(find.byType(CommunitySpotlight), findsOneWidget);
    expect(find.byType(CommunityDashboardCard), findsNWidgets(4));

    final nextUp = find.byType(DashboardNextUpCard);
    final agendaTitles = find.descendant(
      of: nextUp,
      matching: find.textContaining('数学与逻辑'),
    );
    expect(agendaTitles, findsOneWidget);
    expect(
      find.descendant(of: nextUp, matching: find.textContaining('探索杯')),
      findsNothing,
    );
    expect(
      tester.getSize(find.byType(CommunityDashboardCard).first).height,
      lessThan(230),
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('phone next-up keeps a compact empty state with a calendar CTA', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 900), emptyAgenda: true);
    expect(tester.takeException(), isNull);

    final nextUp = find.byType(DashboardNextUpCard);
    expect(
      find.descendant(of: nextUp, matching: find.text('暂时没有新的安排')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: nextUp, matching: find.text('打开日历')),
      findsOneWidget,
    );
    expect(tester.getSize(nextUp).height, lessThan(120));

    await tester.tapAt(tester.getTopLeft(nextUp) + const Offset(70, 25));
    await tester.pumpAndSettle();
    expect(find.text(EventHubRoute.name), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('phone module configuration controls order and visibility', (
    tester,
  ) async {
    final config = MobileDashboardConfig(
      modules: const [
        MobileDashboardModuleConfig(id: MobileDashboardModules.miniApps),
        MobileDashboardModuleConfig(id: MobileDashboardModules.nextUp),
        MobileDashboardModuleConfig(
          id: MobileDashboardModules.hero,
          visible: false,
        ),
        MobileDashboardModuleConfig(
          id: MobileDashboardModules.overview,
          visible: false,
        ),
        MobileDashboardModuleConfig(
          id: MobileDashboardModules.spotlight,
          visible: false,
        ),
        MobileDashboardModuleConfig(id: 'projects'),
        MobileDashboardModuleConfig(id: 'questions', visible: false),
        MobileDashboardModuleConfig(id: 'columns', visible: false),
        MobileDashboardModuleConfig(id: 'competitions', visible: false),
      ],
    );
    await _pump(
      tester,
      const Size(390, 900),
      extraPrefs: {kAppMobileDashboardLayout: jsonEncode(config.toJson())},
    );
    expect(tester.takeException(), isNull);

    expect(find.byType(DashboardHeroCard), findsNothing);
    expect(find.byType(DashboardIdentityCard), findsNothing);
    expect(find.byType(CommunitySpotlight), findsNothing);
    expect(find.byType(DashboardMiniAppsPanel), findsOneWidget);
    expect(find.byType(DashboardNextUpCard), findsOneWidget);
    expect(
      tester
          .widgetList<CommunityDashboardCard>(
            find.byType(CommunityDashboardCard),
          )
          .map((card) => card.kind),
      ['projects'],
    );
    expect(
      tester.getTopLeft(find.byType(DashboardMiniAppsPanel)).dy,
      lessThan(tester.getTopLeft(find.byType(DashboardNextUpCard)).dy),
    );
    expect(
      tester.getTopLeft(find.byType(DashboardNextUpCard)).dy,
      lessThan(tester.getTopLeft(find.byType(CommunityDashboardCard)).dy),
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('phone customization toggles modules and persists the layout', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 1000));
    expect(find.byType(DashboardHeroCard), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('dashboard-customize-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final heroRow = find.byKey(const ValueKey('mobile-module-hero'));
    expect(heroRow, findsOneWidget);
    await tester.tap(
      find.descendant(of: heroRow, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard-customize-save')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byType(DashboardHeroCard), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    final saved = MobileDashboardConfig.resolve(
      prefs.getString(kAppMobileDashboardLayout),
    );
    expect(
      saved.modules.firstWhere((module) => module.id == 'hero').visible,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
