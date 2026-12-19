import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/navigation/workbench_sidebar.dart';
import 'package:island/core/theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async => {
    'login': 'Sign in',
    'workbench': {
      'overview': 'Overview',
      'workspace': 'Personal workspace',
      'expandSidebar': 'Expand sidebar',
      'collapseSidebar': 'Collapse sidebar',
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  for (final (expanded, height, scale, dark) in [
    (true, 900.0, 1.0, false),
    (false, 390.0, 1.0, false),
    (true, 390.0, 2.0, true),
  ]) {
    testWidgets('sidebar expanded=$expanded height=$height scale=$scale', (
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
      int? selected;
      var toggles = 0;
      var accounts = 0;
      final destinations = List.generate(
        10,
        (index) => TabDestination(
          id: '$index',
          routeIndex: index,
          routePath: '/$index',
          label: 'Destination $index',
          navigationIcon: Symbols.explore,
          iconBuilder: (_) => const Icon(Symbols.explore),
        ),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: EasyLocalization(
            supportedLocales: const [Locale('en', 'US')],
            startLocale: const Locale('en', 'US'),
            saveLocale: false,
            path: 'assets/i18n',
            assetLoader: const _Translations(),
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
                        selectedIndex: null,
                        onSelect: (index) => selected = index,
                        onToggle: () => toggles++,
                        onAccount: () => accounts++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('workbench-nav-0')));
      expect(selected, 0);
      // Navigation scrolls independently; the footer stays available in short windows.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('workbench-nav-9')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('workbench-nav-9')));
      expect(selected, 9);
      await tester.tap(find.byKey(const Key('workbench-sidebar-toggle')));
      await tester.tap(find.byKey(const Key('workbench-sidebar-account')));
      expect(toggles, 1);
      expect(accounts, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
