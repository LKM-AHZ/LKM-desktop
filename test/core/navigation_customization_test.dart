import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Translations extends AssetLoader {
  const _Translations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(
            File('$path/${locale.toLanguageTag()}.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  Size size = const Size(390, 900),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Locale locale = const Locale('en', 'US'),
  Map<String, Object> preferences = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(preferences);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
    ],
  );
  addTearDown(container.dispose);
  final theme = createAppTheme(brightness, container.read(appSettingsProvider));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: EasyLocalization(
        supportedLocales: [locale],
        startLocale: locale,
        saveLocale: false,
        path: 'assets/i18n',
        assetLoader: const _Translations(),
        child: Builder(
          builder: (context) => RepaintBoundary(
            key: const ValueKey('capture'),
            child: MaterialApp(
              theme: theme,
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                ...context.localizationDelegates,
                ...GlobalMaterialLocalizations.delegates,
              ],
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
              home: Scaffold(
                appBar: AppBar(title: Text('settings'.tr())),
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => const NavigationCustomizationSheet(),
                    ),
                    key: const ValueKey('open-navigation-editor'),
                    child: Text('customizeNavigation'.tr()),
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
  await tester.tap(find.byKey(const ValueKey('open-navigation-editor')));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _capture(WidgetTester tester, String name) async {
  final directory = Platform.environment['LKM_SETTINGS_SCREENSHOTS'];
  if (directory == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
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
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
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

  testWidgets('hide, add and drag pages before saving the layout', (
    tester,
  ) async {
    final container = await _open(tester);
    await tester.tap(find.byKey(const ValueKey('hide_bottom_dashboard')));
    await tester.pumpAndSettle();
    final addLibrary = find.byKey(const ValueKey('add_bottom_library'));
    await tester.ensureVisible(addLibrary);
    await tester.tap(addLibrary);
    await tester.pumpAndSettle();
    final drag = find.byKey(const ValueKey('drag_bottom_library'));
    final first = find.byKey(const ValueKey('drag_bottom_explore'));
    await tester.ensureVisible(first);
    await tester.pumpAndSettle();
    final start = tester.getCenter(drag);
    await tester.timedDragFrom(
      start,
      tester.getCenter(first) - const Offset(0, 8) - start,
      const Duration(milliseconds: 900),
    );
    await tester.pumpAndSettle();
    expect(container.read(navCustomizationProvider).hasBottomOverride, isFalse);
    await tester.tap(find.byKey(const ValueKey('navigation-editor-save')));
    await tester.pumpAndSettle();
    expect(container.read(navCustomizationProvider).bottomIds, [
      'library',
      'explore',
      'chat',
      'account',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'closing discards edits and restore defaults clears both overrides',
    (tester) async {
      const prefs = {
        'app_bottom_nav_layouts': '["explore","chat"]',
        'app_rail_nav_layouts': '["chat","library"]',
      };
      final container = await _open(tester, preferences: prefs);
      await tester.tap(find.byKey(const ValueKey('hide_bottom_chat')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(container.read(navCustomizationProvider).bottomIds, [
        'explore',
        'chat',
      ]);
      await tester.tap(find.byKey(const ValueKey('open-navigation-editor')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore Defaults'));
      await tester.pumpAndSettle();
      expect(container.read(navCustomizationProvider).hasRailOverride, isFalse);
      expect(
        container.read(navCustomizationProvider).hasBottomOverride,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'stale layouts are sanitized and an empty navigation can be saved',
    (tester) async {
      final container = await _open(
        tester,
        preferences: {
          'app_dashboard_enabled': false,
          'app_bottom_nav_layouts':
              '["dashboard","library","library","removed"]',
          'app_rail_nav_layouts': '[]',
        },
      );
      expect(find.byKey(const ValueKey('bottom_library')), findsOneWidget);
      expect(find.byKey(const ValueKey('bottom_dashboard')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('hide_bottom_library')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'No pages shown. Add pages below to display this navigation.',
        ),
        findsNWidgets(2),
      );
      await tester.tap(find.byKey(const ValueKey('navigation-editor-save')));
      await tester.pumpAndSettle();
      expect(container.read(navCustomizationProvider).bottomIds, isEmpty);
      expect(container.read(navCustomizationProvider).railIds, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (size, scale, brightness) in [
    (const Size(320, 700), 1.4, Brightness.light),
    (const Size(390, 844), 1.0, Brightness.light),
    (const Size(1200, 900), 1.0, Brightness.dark),
  ]) {
    testWidgets('drawer fits ${size.width} with text scale $scale', (
      tester,
    ) async {
      await _open(
        tester,
        size: size,
        textScale: scale,
        brightness: brightness,
        locale: const Locale('zh', 'CN'),
      );
      expect(
        find.byKey(const ValueKey('navigation-editor-save')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, 'navigation-drawer-${size.width.toInt()}');
      await tester.drag(
        find.byKey(const ValueKey('navigation-editor-scroll')),
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('navigation-editor-save')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
