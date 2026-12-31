import 'dart:convert';
import 'dart:io';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/auth_api.dart';
import 'package:island/files/screens/library_screen.dart';
import 'package:island/mini_apps/screens/mini_apps_screen.dart';
import 'package:island/mini_apps/models/mini_app_manifest.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:flutter/services.dart';
import 'package:island/core/theme.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/accounts/widgets/account/friends_overview.dart';
import 'package:island/posts/screens/post_detail.dart';
import 'package:island/posts/widgets/compose/post_featured.dart';
import 'package:island/discovery/pods/explore_content_pods.dart';
import 'package:island/discovery/widgets/explore_post_tile.dart';
import 'package:island/shared/widgets/workbench_header.dart';
import 'package:island/core/navigation/workbench_sidebar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/navigation/pill_bottom_nav.dart';
import 'package:island/discovery/screens/explore.dart';
import 'package:island/settings/screens/about.dart';
import 'package:island/dashboard/screens/dash.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/debug/home_preview_data.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/route.dart';
import 'package:island/route.gr.dart';
import 'package:island/accounts/screens/account_screen.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:network_sdk/network_sdk.dart';

/// Signed-out stub: the real notifier reads the token store and hits the
/// network, which these landing-screen checks must not depend on.
class _SignedOutUserInfo extends UserInfoNotifier {
  @override
  Future<SnAccount?> build() async => null;
}

class _WorkbenchFeed extends ExploreFeedNotifier {
  @override
  Future<ExploreFeedState> build() async => ExploreFeedState(
    page: 1,
    pages: 1,
    total: 6,
    items: [
      for (final (index, title) in [
        '关于可积系统 Lax 对构造的一个疑问，希望得到严格推导',
        'Transformer 在偏微分方程数值解中的可解释性边界在哪里？',
        '招募：面向高中生的开源物理实验数据平台',
        '《线性代数及其应用》课程讲义与习题解答',
        '如何为计算化学的分子动力学结果写一份可复现的实验报告？',
        '复变函数中支点与留数定理的几何直观',
      ].indexed)
        LkmContentItem(
          id: '$index',
          contentType: ['qa', 'discussion', 'project', 'article'][index % 4],
          title: title,
          excerpt: '分享思路、记录进展，与社区一起探索新的可能',
          content: '',
          authorName: ['林间', 'Eptazocine', 'Jason'][index % 3],
          tags: const [],
          viewCount: 0,
          likeCount: 0,
          commentCount: index,
          createdAt: DateTime(2026, 11, 20),
        ),
    ],
  );
}

late AppRouter _router;
late ProviderContainer _container;

/// Boots the real router at `/` with a real `SharedPreferences` store, so the
/// dashboard settings are read exactly as the app reads them.
Future<void> _pumpApp(
  WidgetTester tester,
  Map<String, Object> prefsValues, {
  bool preview = false,
  bool withAccount = false,
  String initialPath = '/',
}) async {
  final locale = preview ? const Locale('zh') : const Locale('en');
  SharedPreferences.setMockInitialValues({
    kAppDashboardConfig: jsonEncode({
      'vertical_layouts': [],
      'horizontal_layouts': [],
      'show_clock_and_countdown': false,
      'show_search_bar': true,
    }),
    ...prefsValues,
  });
  final prefs = await SharedPreferences.getInstance();

  _container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (withAccount)
        lkmMeProvider.overrideWith(
          (ref) async => const LkmAccount(
            id: 'u1',
            username: 'tester',
            accountLevel: 'member',
            role: 'member',
          ),
        ),
      libraryFilesProvider.overrideWith(
        (ref, filter) async => const ApiPage.empty(),
      ),
      miniAppCatalogProvider.overrideWith((ref) async => []),
      weatherSnapshotProvider.overrideWith((ref) async => homePreviewWeather()),
      userInfoProvider.overrideWith(_SignedOutUserInfo.new),
      dashboardEntriesProvider.overrideWith((ref, kind) async => []),
      if (preview) ...[
        exploreFeedProvider.overrideWith(_WorkbenchFeed.new),
        friendsOverviewProvider.overrideWith((ref) async => []),
        featuredPostsProvider.overrideWith((ref) async => []),
        contentBoardsProvider.overrideWith(
          (ref) async => [
            for (final title in ['基础学科', '应用学科', '语言学习', '项目与协作', '资料与文献'])
              LkmBoard(id: title, slug: title, title: title, status: 'active'),
          ],
        ),
      ],
      pointsLeaderboardProvider.overrideWith(
        (ref, period) async => const ApiPage.empty(),
      ),
    ],
  );
  addTearDown(_container.dispose);

  final router = _container.read(routerProvider);
  _router = router;
  final config = router.config();

  // Real async room so EasyLocalization's file-backed load completes.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: _container,
        child: EasyLocalization(
          supportedLocales: [locale],
          startLocale: locale,
          path: 'assets/i18n',
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp.router(
              routerConfig: config,
              debugShowCheckedModeBanner: false,
              theme: preview ? _container.read(themeProvider).light : null,
              locale: locale,
              supportedLocales: [locale],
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
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  // Under the full suite's parallel load the bundled translations can take
  // longer than the first real-time window. Keep yielding to the real event
  // loop and pumping frames until the localized shell actually builds.
  for (var i = 0; i < 40; i++) {
    await tester.pump();
    if (find.byType(Scaffold).evaluate().isNotEmpty) break;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
  }
  await tester.pumpAndSettle();

  final state = await config.routeInformationParser!
      .parseRouteInformationWithDependencies(
        RouteInformation(uri: Uri.parse(initialPath)),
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

/// The workbench rail's two widths, mirroring `lib/core/navigation/tabs_screen.dart`.
const collapsedRailWidth = WorkbenchSidebar.collapsedWidth;
const expandedRailWidth = WorkbenchSidebar.expandedWidth;

Finder _navigationToggle() {
  final sidebarToggle = find.byKey(const Key('workbench-sidebar-toggle'));
  return sidebarToggle.evaluate().isNotEmpty
      ? sidebarToggle
      : find.byIcon(Symbols.menu_rounded).first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('light workbench keeps navigation and discussion rows usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (family, assets) in {
      'Nunito': [
        'assets/fonts/Nunito-Regular.ttf',
        'assets/fonts/Nunito-Bold.ttf',
      ],
      'NotoSansSC': [
        'assets/fonts/NotoSansSC-Regular.otf',
        'assets/fonts/NotoSansSC-Bold.otf',
      ],
      'packages/material_symbols_icons/MaterialSymbolsRounded': [
        'packages/material_symbols_icons/lib/fonts/MaterialSymbolsRounded.ttf',
      ],
      'packages/material_symbols_icons/MaterialSymbolsOutlined': [
        'packages/material_symbols_icons/lib/fonts/MaterialSymbolsOutlined.ttf',
      ],
    }.entries.map((entry) => (entry.key, entry.value))) {
      final loader = FontLoader(family);
      for (final asset in assets) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
    await _pumpApp(tester, const {
      'app_dashboard_enabled': false,
    }, preview: true);
    await tester.tap(_navigationToggle());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('热门板块'), findsOneWidget);
    // The feed builds tiles lazily as they enter the viewport; at this window
    // height the first rows are on screen and every built row stays compact.
    expect(find.byType(ExplorePostTile), findsWidgets);
    expect(
      tester.getSize(find.byType(ExplorePostTile).first).height,
      lessThan(200),
    );
    final brandContext = tester.element(find.byType(WorkbenchBrand));
    expect(
      Theme.of(brandContext).colorScheme.surface.computeLuminance(),
      greaterThan(0.8),
    );
    // Golden pixels are rendered on Linux; Windows font rasterization differs.
    if (!Platform.isWindows) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/workbench_light.png'),
      );
    }

    // The directory yields space as the window narrows; rows and toolbar fit.
    tester.view.physicalSize = const Size(980, 720);
    await tester.pumpAndSettle();
    expect(find.text('热门板块'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Symbols.search).last);
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/search');
    expect(tester.takeException(), isNull);
    await _teardown(tester);
  }, variant: TargetPlatformVariant({TargetPlatform.linux}));

  group('app settings', () {
    Future<(ProviderContainer, SharedPreferences)> makeContainer(
      Map<String, Object> values,
    ) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return (container, prefs);
    }

    test('the dashboard is enabled unless turned off', () async {
      final (container, _) = await makeContainer(const {});
      expect(container.read(appSettingsProvider).dashboardEnabled, isTrue);

      final (offContainer, _) = await makeContainer(const {
        kAppDashboardEnabled: false,
      });
      expect(offContainer.read(appSettingsProvider).dashboardEnabled, isFalse);
    });

    test(
      'turning the dashboard off never leaves it as the start screen',
      () async {
        final (container, prefs) = await makeContainer(const {
          kAppDefaultScreen: 'dashboard',
        });

        container.read(appSettingsProvider.notifier).setDashboardEnabled(false);

        expect(prefs.getBool(kAppDashboardEnabled), isFalse);
        expect(prefs.getString(kAppDefaultScreen), 'explore');
        expect(container.read(appSettingsProvider).defaultScreen, 'explore');
      },
    );

    test('turning the dashboard off keeps an unrelated start screen', () async {
      final (container, prefs) = await makeContainer(const {
        kAppDefaultScreen: 'chat',
      });

      container.read(appSettingsProvider.notifier).setDashboardEnabled(false);

      expect(prefs.getString(kAppDefaultScreen), 'chat');
      expect(container.read(appSettingsProvider).defaultScreen, 'chat');
    });
  });

  testWidgets('dashboard on by default: / renders the dashboard', (
    tester,
  ) async {
    await _pumpApp(tester, const {});

    expect(tester.takeException(), isNull);
    expect(find.byType(DashboardGrid), findsOneWidget);
    expect(find.byType(ExploreScreen), findsNothing);
    // The dashboard is one of the eight navigation destinations.
    final rail = tester.widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar));
    expect(rail.destinations.length, 8);

    await _teardown(tester);
  });

  testWidgets('dashboard disabled: / lands on explore and drops the tab', (
    tester,
  ) async {
    await _pumpApp(tester, const {'app_dashboard_enabled': false});

    expect(tester.takeException(), isNull);
    expect(find.byType(DashboardGrid), findsNothing);
    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(_router.currentPath, '/explore');
    // One fewer navigation destination: the dashboard is not reachable.
    final rail = tester.widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar));
    expect(rail.destinations.length, 7);

    await _teardown(tester);
  });

  testWidgets('long-pressing Explore opens its entrance sheet', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {'app_dashboard_enabled': false});

    expect(find.byType(PillNavigationBar), findsOneWidget);
    // Long-pressing the Explore destination no longer opens the entrance sheet;
    // the entrances live behind the More action button in Explore's header.
    await tester.longPress(find.byIcon(Symbols.explore_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.category), findsNothing);

    await tester.tap(find.byIcon(Symbols.more_vert));
    await tester.pumpAndSettle();

    // The entrances that used to sit in the long-press sheet now live in
    // Explore's top-right action sheet.
    expect(find.byIcon(Symbols.category), findsOneWidget);
    expect(find.byIcon(Symbols.shuffle), findsOneWidget);
    expect(find.byIcon(Symbols.footprint), findsOneWidget);
    expect(find.byIcon(Symbols.drafts), findsOneWidget);

    // The draft box entry resolves: it is a top-level route.
    await tester.tap(find.byIcon(Symbols.drafts));
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/drafts');

    await _teardown(tester);
  });

  testWidgets('the footprints entrance pushes the bookmarks page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {'app_dashboard_enabled': false});
    await tester.tap(find.byIcon(Symbols.more_vert));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Symbols.footprint));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_router.currentPath, '/bookmarks');

    await _teardown(tester);
  });

  testWidgets('the Explore header action opens its entrance sheet on wide', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {'app_dashboard_enabled': false});
    expect(find.byType(WorkbenchSidebar), findsOneWidget);

    final railExplore = find.descendant(
      of: find.byType(WorkbenchSidebar),
      matching: find.byIcon(Symbols.explore_rounded),
    );
    expect(railExplore, findsOneWidget);
    await tester.longPress(railExplore);
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.drafts), findsNothing);

    await tester.tap(find.byIcon(Symbols.more_vert));
    await tester.pumpAndSettle();

    expect(find.byIcon(Symbols.category), findsWidgets);
    expect(find.byIcon(Symbols.shuffle), findsOneWidget);
    expect(find.byIcon(Symbols.footprint), findsOneWidget);
    expect(find.byIcon(Symbols.drafts), findsOneWidget);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the menu expands the rail instead of opening a drawer', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // A rail the user trimmed to two entries: the drawer's job here is to
    // reach what the collapsed rail dropped.
    await _pumpApp(tester, const {
      'app_dashboard_enabled': false,
      'app_rail_nav_layouts': '["explore","chat"]',
    });

    WorkbenchSidebar rail() =>
        tester.widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar));
    expect(rail().destinations.length, 2);
    expect(rail().expanded, isFalse);
    // The wide layout carries no drawer at all.
    expect(find.byType(Drawer), findsNothing);
    expect(find.byType(NavigationDrawer), findsNothing);

    await tester.tap(_navigationToggle());
    await tester.pumpAndSettle();

    // Expanded: the whole reachable set, in rail order with the rest behind.
    expect(rail().expanded, isTrue);
    expect(rail().destinations.length, 7);
    expect(find.byType(Drawer), findsNothing);

    // A destination only the expanded rail offers is selectable, and picking
    // one navigates without collapsing the rail.
    await tester.tap(
      find.descendant(
        of: find.byType(WorkbenchSidebar),
        matching: find.text('Creator Hub'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_router.currentPath, '/creators');
    expect(rail().expanded, isTrue);
    expect(rail().destinations.length, 7);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the page body only gives way once the rail slide ends', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {'app_dashboard_enabled': false});

    final widthCollapsed = tester.getSize(find.byType(ExploreScreen)).width;

    await tester.tap(_navigationToggle());
    await tester.pump(const Duration(milliseconds: 100));
    final widthMidExpand = tester.getSize(find.byType(ExploreScreen)).width;

    await tester.pumpAndSettle();
    final widthExpanded = tester.getSize(find.byType(ExploreScreen)).width;

    await tester.tap(_navigationToggle());
    await tester.pumpAndSettle();
    final widthFoldedAgain = tester.getSize(find.byType(ExploreScreen)).width;

    // While the rail slides out it floats over the page, so the body keeps
    // its collapsed inset. Once the slide ends the page takes the expanded
    // inset in a single layout pass, which is what keeps long lists from
    // reflowing on every frame.
    expect(widthCollapsed, 1400 - collapsedRailWidth);
    expect(widthMidExpand, widthCollapsed);
    expect(widthExpanded, 1400 - expandedRailWidth);
    expect(widthFoldedAgain, widthCollapsed);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
    'the Explore header action opens its entrance sheet on the wide rail',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpApp(tester, const {'app_dashboard_enabled': false});
      await tester.tap(_navigationToggle());
      await tester.pumpAndSettle();
      expect(
        tester.widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar)).expanded,
        isTrue,
      );

      final railExplore = find.descendant(
        of: find.byType(WorkbenchSidebar),
        matching: find.text('Explore'),
      );
      expect(railExplore, findsOneWidget);
      await tester.tap(railExplore);
      await tester.pumpAndSettle();

      // The entrances live behind the More action button in Explore's header.
      await tester.tap(find.byIcon(Symbols.more_vert));
      await tester.pumpAndSettle();

      expect(find.byIcon(Symbols.category), findsWidgets);
      expect(find.byIcon(Symbols.shuffle), findsOneWidget);
      expect(find.byIcon(Symbols.footprint), findsOneWidget);
      expect(find.byIcon(Symbols.drafts), findsOneWidget);

      await _teardown(tester);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets('the menu still opens the drawer on a narrow layout', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {'app_dashboard_enabled': false});
    expect(find.byType(WorkbenchSidebar), findsNothing);

    await tester.tap(_navigationToggle());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDrawer), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationDrawer),
        matching: find.text('Creator Hub'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_router.currentPath, '/creators');
    expect(find.byType(NavigationDrawer), findsNothing);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a tab the rail does not carry selects no rail entry', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {
      'app_rail_nav_layouts': '["explore","chat"]',
    });
    // The dashboard keeps the rail expanded by default; collapse it so the
    // custom two-entry rail is what the selection is read from.
    await tester.tap(_navigationToggle());
    await tester.pumpAndSettle();
    final tabs = _router.innerRouterOf<TabsRouter>(TabsRoute.name)!;

    // Explore is carried, so it is the selection.
    tabs.setActiveIndex(1);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar))
          .selectedIndex,
      0,
    );

    // Creators is not carried. Selecting the first entry instead would paint
    // Explore as the current page while creators is open — and that first
    // entry is what a tap on the false selection navigates to.
    tabs.setActiveIndex(5);
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/creators');
    expect(
      tester
          .widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar))
          .selectedIndex,
      isNull,
      reason: 'an uncarried tab selects no rail entry',
    );

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the about page opens inside the account tab', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {});
    await tester.tap(find.byIcon(Symbols.account_circle_rounded).first);
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/account');

    await tester.tap(find.byTooltip('About'));
    // The about page shows a spinner while it reads package/device info, so
    // this screen never settles; advance past the push transition instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    // About is a child of the account tab, not a standalone page above the
    // shell, so the tab keeps its shell and the route stays under /account.
    expect(_router.currentPath, '/account/about');
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(
      find.byType(AccountScreen, skipOffstage: false),
      findsOneWidget,
      reason: 'the account shell stays mounted under the nested page',
    );

    // A nested page has to offer a way back to the page beneath it.
    final back = find.byTooltip('Back');
    expect(back, findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/account');
    expect(find.byType(AboutScreen), findsNothing);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final wide in [true, false]) {
    testWidgets('resource tabs keep the shell on ${wide ? 'wide' : 'narrow'}', (
      tester,
    ) async {
      tester.view.physicalSize = Size(wide ? 1400 : 420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpApp(tester, const {});

      Future<void> choose(String label) async {
        if (!wide) {
          await tester.tap(_navigationToggle());
          await tester.pumpAndSettle();
        } else if (!tester
            .widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar))
            .expanded) {
          await tester.tap(_navigationToggle());
          await tester.pumpAndSettle();
        }
        final navigation = find.byType(
          wide ? WorkbenchSidebar : NavigationDrawer,
        );
        await tester.ensureVisible(
          find.descendant(of: navigation, matching: find.text(label)),
        );
        await tester.tap(
          find.descendant(of: navigation, matching: find.text(label)),
        );
        await tester.pumpAndSettle();
      }

      await choose('File library');
      expect(_router.currentPath, '/library/files');
      expect(find.byType(LibraryScreen), findsOneWidget);
      expect(
        find.byType(WorkbenchHeader),
        wide ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
      if (wide) {
        expect(
          tester
              .widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar))
              .selectedIndex,
          4,
        );
        // Leave the expanded rail open and select the next resource page.
        await tester.tap(
          find.descendant(
            of: find.byType(WorkbenchSidebar),
            matching: find.text('Mini apps'),
          ),
        );
        await tester.pumpAndSettle();
      } else {
        await choose('Mini apps');
      }
      expect(_router.currentPath, '/mini-apps');
      expect(find.byType(MiniAppsScreen), findsOneWidget);
      expect(
        find.byType(WorkbenchSidebar),
        wide ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
      if (wide) {
        expect(
          tester
              .widget<WorkbenchSidebar>(find.byType(WorkbenchSidebar))
              .selectedIndex,
          5,
        );
      }
      expect(
        _router.stack.where((page) => page.name == TabsRoute.name),
        hasLength(1),
      );
      await _teardown(tester);
    });
  }

  testWidgets(
    'existing account shortcuts switch tabs without stacking a shell',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpApp(tester, const {}, withAccount: true);
      final tabs = _router.innerRouterOf<TabsRouter>(TabsRoute.name)!;
      for (final (label, path) in [
        ('File library', '/library/files'),
        ('Mini apps', '/mini-apps'),
      ]) {
        tabs.setActiveIndex(4);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(label),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(_router.currentPath, path);
        expect(
          _router.stack.where((page) => page.name == TabsRoute.name),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      }
      await _teardown(tester);
    },
  );

  testWidgets(
    'navigation settings include resource tabs in the new default order',
    (tester) async {
      await _pumpApp(tester, const {});
      expect(allTabDestinations.map((d) => d.id), [
        'dashboard',
        'explore',
        'search',
        'chat',
        'library',
        'mini-apps',
        'creators',
        'account',
      ]);
      final context = tester.element(find.byType(WorkbenchHeader));
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => const NavigationCustomizationSheet(),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rail_library')), findsOneWidget);
      expect(find.byKey(const ValueKey('rail_mini-apps')), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(NavigationCustomizationSheet)),
      ).pop();
      await tester.pumpAndSettle();
      await _teardown(tester);
    },
  );

  for (final path in ['/library/files', '/mini-apps']) {
    testWidgets('direct URL $path opens inside the existing shell', (
      tester,
    ) async {
      await _pumpApp(tester, const {}, initialPath: path);
      expect(_router.currentPath, path);
      expect(find.byType(WorkbenchSidebar), findsOneWidget);
      expect(
        _router.stack.where((page) => page.name == TabsRoute.name),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
      await _teardown(tester);
    });
  }

  testWidgets('resource tabs can be selected in a customized bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpApp(tester, const {
      'app_bottom_nav_layouts': '["library","mini-apps"]',
    }, initialPath: '/library/files');
    expect(
      tester
          .widget<PillNavigationBar>(find.byType(PillNavigationBar))
          .selectedIndex,
      0,
    );
    await tester.tap(find.byIcon(Symbols.apps_rounded));
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/mini-apps');
    expect(
      tester
          .widget<PillNavigationBar>(find.byType(PillNavigationBar))
          .selectedIndex,
      1,
    );
    expect(tester.takeException(), isNull);
    await _teardown(tester);
  });

  testWidgets('iOS uses the pill bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, const {});
    final tabs = _router.innerRouterOf<TabsRouter>(TabsRoute.name)!;

    // Carried by the default bottom bar: the pill bar selects it.
    tabs.setActiveIndex(3);
    await tester.pumpAndSettle();
    final chatBar = tester.widget<PillNavigationBar>(
      find.byType(PillNavigationBar),
    );
    expect(chatBar.selectedIndex, 2);

    // Creator Hub is opt-in for the bottom bar. The shell collapses the bar's
    // slot on an uncarried tab instead of painting a false selection.
    tabs.setActiveIndex(5);
    await tester.pumpAndSettle();
    expect(_router.currentPath, '/creators');
    expect(find.byType(PillNavigationBar), findsOneWidget);

    await _teardown(tester);
    debugDefaultTargetPlatformOverride = null;
  });
}
