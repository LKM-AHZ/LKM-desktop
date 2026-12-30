/// flutter run --debug -d linux -t lib/debug/home_preview.dart
library;

import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/desktop_multiview.dart';
import 'package:island/core/lifecycle.dart';
import 'package:island/core/multiview/multiview.dart' as mvd;
import 'package:island/core/theme.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/navigation/workbench_sidebar.dart';
import 'package:island/shared/widgets/workbench_header.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/screens/dash.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/debug/home_preview_data.dart';
import 'package:island/route.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  AppWidgetsFlutterBinding();
  // A separate in-memory preference store keeps installed app settings intact.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    kAppDashboardConfig: jsonEncode(
      DashboardConfig(
        verticalLayouts: [],
        horizontalLayouts: [],
        showSearchBar: false,
        showClockAndCountdown: const bool.fromEnvironment('HOME_PREVIEW_CLOCK'),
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
        if (const String.fromEnvironment('HOME_PREVIEW_STATE') == 'offline' &&
            kind == 'questions') {
          throw StateError('Offline preview');
        }
        return homePreviewEntries(kind);
      }),
      pointsLeaderboardProvider.overrideWith(
        (ref, period) async => homePreviewLeaderboard,
      ),
    ],
  );
  await EasyLocalization.ensureInitialized();
  Widget scope(Widget child) => UncontrolledProviderScope(
    container: container,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: EasyLocalization(
        supportedLocales: const [Locale('zh'), Locale('en')],
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('zh'),
        saveLocale: false,
        path: 'assets/i18n',
        child: child,
      ),
    ),
  );

  if (isMultiViewDesktopSupported) {
    multiViewDesktopEnabled = true;
    mvd.runMultiApp(
      home: (_, _) => const _PreviewApp(),
      globalScope: scope,
      config: mvd.MultiAppConfig(
        mainWindowOptions: const mvd.WindowOptions(
          title: 'Phientist · 首页预览',
          size: Size(1280, 900),
          minimumSize: Size(320, 320),
          titleBarStyle: mvd.TitleBarStyle.normal,
          windowButtonVisibility: true,
          showOnInit: true,
        ),
      ),
    );
  } else {
    runApp(scope(const _PreviewApp()));
  }
}

class _PreviewApp extends ConsumerStatefulWidget {
  const _PreviewApp();

  @override
  ConsumerState<_PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends ConsumerState<_PreviewApp> {
  final _router = _PreviewRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themes = ref.watch(themeProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router.config(),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: const bool.fromEnvironment('HOME_PREVIEW_DARK')
          ? ThemeMode.dark
          : ThemeMode.light,
    );
  }
}

/// Keep navigation inspectable without bootstrapping destination features.
class _PreviewRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: DashboardRoute.name,
      path: '/',
      builder: (_, _) => const HomePreviewShell(child: DashboardGrid()),
    ),
    for (final name in [
      HubRoute.name,
      ExamHallRoute.name,
      QaDetailRoute.name,
      ContentDetailRoute.name,
      ProjectDetailRoute.name,
      AccountProfileRoute.name,
      ProgressRoute.name,
      MyContentRoute.name,
      LibraryRoute.name,
      EventHubRoute.name,
      ExploreRoute.name,
      UniversalSearchRoute.name,
      ChatRoute.name,
      AccountRoute.name,
      CreatorHubRoute.name,
      SettingsRoute.name,
      'MiniAppsRoute',
    ])
      NamedRouteDef(
        name: name,
        path: name == 'MiniAppsRoute' ? '/mini-apps' : '/preview/$name',
        builder: (context, data) => Scaffold(
          appBar: AppBar(title: Text('Phientist · $name')),
          body: Center(
            child: TextButton.icon(
              onPressed: () => context.router.maybePop(),
              icon: const Icon(Symbols.arrow_back),
              label: Text('back'.tr()),
            ),
          ),
        ),
      ),
  ];
}

/// Show the real navigation widgets alongside the isolated, local home data.
class HomePreviewShell extends StatefulWidget {
  const HomePreviewShell({super.key, required this.child});
  final Widget child;
  @override
  State<HomePreviewShell> createState() => _HomePreviewShellState();
}

class _HomePreviewShellState extends State<HomePreviewShell> {
  bool _expanded = true;

  void _open(int index) {
    final route = switch (index) {
      1 => ExploreRoute.name,
      2 => UniversalSearchRoute.name,
      3 => ChatRoute.name,
      4 => AccountRoute.name,
      5 => CreatorHubRoute.name,
      6 => LibraryRoute.name,
      7 => 'MiniAppsRoute',
      _ => null,
    };
    if (route != null) context.router.push(NamedRoute(route));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: WorkbenchPalette.of(context).canvas,
    body: LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) return widget.child;
        return Row(
          children: [
            SizedBox(
              width: _expanded
                  ? WorkbenchSidebar.expandedWidth
                  : WorkbenchSidebar.collapsedWidth,
              child: WorkbenchSidebar(
                expanded: _expanded,
                selectedIndex: 0,
                // Preview navigation does not bootstrap unread-count providers.
                destinations: [
                  for (final d in allTabDestinations)
                    TabDestination(
                      id: d.id,
                      routeIndex: d.routeIndex,
                      routePath: d.routePath,
                      label: d.label,
                      navigationIcon: d.navigationIcon,
                      iconBuilder: (selected) =>
                          Icon(d.navigationIcon, fill: selected ? 1 : 0),
                    ),
                ],
                onSelect: (index) =>
                    _open(allTabDestinations[index].routeIndex),
                onToggle: () => setState(() => _expanded = !_expanded),
                onAccount: () => _open(4),
                onOpenProjects: () =>
                    context.router.push(HubRoute(initialTab: 2)),
                onOpenColumns: () =>
                    context.router.push(HubRoute(initialTab: 1)),
                onSettings: () =>
                    context.router.push(NamedRoute(SettingsRoute.name)),
                onAppearance: () =>
                    context.router.push(NamedRoute(SettingsRoute.name)),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  WorkbenchHeader(
                    title: 'dashboard'.tr(),
                    onSearch: () => _open(2),
                    onAccount: () => _open(4),
                    onSettings: () =>
                        context.router.push(NamedRoute(SettingsRoute.name)),
                    onCreate: () => _open(0),
                  ),
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
