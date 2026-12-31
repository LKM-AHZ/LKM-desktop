import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/navigation/workbench_sidebar.dart';
import 'package:island/core/theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

TabDestination _destination(
  String id,
  int routeIndex,
  String label,
  IconData icon,
) {
  return TabDestination(
    id: id,
    routeIndex: routeIndex,
    routePath: '/$id',
    label: label,
    navigationIcon: icon,
    iconBuilder: (_) => Icon(icon),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    for (final (family, asset) in [
      ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
      ('Nunito', 'assets/fonts/Nunito-Bold.ttf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Bold.otf'),
      (
        'packages/material_symbols_icons/MaterialSymbolsRounded',
        'packages/material_symbols_icons/lib/fonts/MaterialSymbolsRounded.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final (expanded, height, scale, dark) in [
    (true, 1006.0, 1.0, false),
    (false, 900.0, 1.0, false),
    (true, 390.0, 2.0, true),
  ]) {
    testWidgets('V2 sidebar expanded=$expanded height=$height scale=$scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(1280, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final destinations = [
        _destination('dashboard', 0, '仪表盘', Symbols.dashboard),
        _destination('explore', 1, '探索', Symbols.explore),
        _destination('search', 2, '搜索', Symbols.search),
        _destination('chat', 3, '聊天', Symbols.forum),
        _destination('mini-apps', 7, '小程序', Symbols.apps),
        _destination('creators', 5, '创作者中心', Symbols.construction),
      ];
      int? selected;
      var toggles = 0;
      var accounts = 0;
      var projects = 0;
      var columns = 0;
      await tester.runAsync(() async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: EasyLocalization(
              supportedLocales: const [Locale('zh')],
              startLocale: const Locale('zh'),
              saveLocale: false,
              path: 'assets/i18n',
              child: Builder(
                builder: (context) => MaterialApp(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    ...context.localizationDelegates,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  theme: createAppTheme(
                    dark ? Brightness.dark : Brightness.light,
                    container.read(appSettingsProvider),
                  ),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: expanded
                            ? WorkbenchSidebar.expandedWidth
                            : WorkbenchSidebar.collapsedWidth,
                        child: WorkbenchSidebar(
                          expanded: expanded,
                          destinations: destinations,
                          selectedIndex: 0,
                          signedIn: true,
                          displayName: '林间观测者',
                          handle: 'linjian',
                          unreadChatCount: 4,
                          onSelect: (index) => selected = index,
                          onToggle: () => toggles++,
                          onAccount: () => accounts++,
                          onOpenProjects: () => projects++,
                          onOpenColumns: () => columns++,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('workbench-nav-explore')));
      expect(selected, 1);
      if (expanded) {
        expect(find.text('仪表盘'), findsOneWidget);
        if (height >= 900) {
          expect(find.text('探索'), findsOneWidget);
          expect(find.text('创作者中心'), findsOneWidget);
          await tester.tap(
            find.byKey(const ValueKey('workbench-nav-projects')),
          );
          await tester.tap(find.byKey(const ValueKey('workbench-nav-columns')));
          expect(projects, 1);
          expect(columns, 1);
        }
      } else {
        expect(find.text('仪表盘'), findsNothing);
      }
      await tester.tap(find.byKey(const Key('workbench-sidebar-toggle')));
      await tester.tap(find.byKey(const Key('workbench-sidebar-account')));
      expect(toggles, 1);
      expect(accounts, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
