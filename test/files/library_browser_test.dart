import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/files/widgets/library_browser.dart';
import 'package:island/files/models/library_query.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

late ThemeData _theme;
const _file = LkmFile(
  id: 'f1',
  originalName: '量子力学学习笔记.pdf',
  mimeType: 'application/pdf',
  size: 2345678,
  status: 'approved',
  categoryId: 'physics-quantum',
  documentCode: 'LKM-2026-012',
  downloadCount: 128,
);
const _page = ApiPage(
  items: [
    _file,
    LkmFile(
      id: 'f2',
      originalName: '量子力学课程讲义.pptx',
      mimeType:
          'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      size: 8123456,
      status: 'approved',
      categoryId: 'physics-quantum',
      downloadCount: 76,
      version: 3,
    ),
    LkmFile(
      id: 'f3',
      originalName: '习题与解答.pdf',
      mimeType: 'application/pdf',
      size: 734123,
      status: 'pending',
      categoryId: 'physics-quantum',
    ),
    LkmFile(
      id: 'f4',
      originalName: '参考阅读清单.md',
      mimeType: 'text/markdown',
      size: 12500,
      status: 'approved',
      categoryId: 'physics-quantum',
      downloadCount: 42,
    ),
  ],
  total: 25,
  pages: 2,
);

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(
            File(
              'assets/i18n/${locale.toString().replaceAll('_', '-')}.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
}

Future<void> _open(
  WidgetTester tester, {
  Size size = const Size(1200, 900),
  LibraryQuery initial = const LibraryQuery(),
  AsyncValue<ApiPage<LkmFile>> files = const AsyncData(_page),
  ValueChanged<LibraryQuery>? changed,
  Locale locale = const Locale('en', 'US'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: [locale],
      startLocale: locale,
      path: 'assets/i18n',
      assetLoader: const _Translations(),
      child: RepaintBoundary(
        key: const Key('capture'),
        child: Builder(
          builder: (context) => MaterialApp(
            theme: _theme,
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              ...context.localizationDelegates,
              ...GlobalMaterialLocalizations.delegates,
              flutter_localizations.GlobalMaterialLocalizations.delegate,
              flutter_localizations.GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: HookBuilder(
                builder: (_) {
                  final query = useState(initial);
                  return LibraryBrowser(
                    query: query.value,
                    onQueryChanged: (value) {
                      query.value = value;
                      changed?.call(value);
                    },
                    files: files,
                    onOpen: (_) {},
                    onRefresh: () async {},
                    onUpload: () {},
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _capture(WidgetTester tester, String name) async {
  final path = Platform.environment['LKM_LIBRARY_SCREENSHOTS'];
  if (path == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(path).create(recursive: true);
    await File('$path/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    _theme = createAppTheme(
      Brightness.light,
      container.read(appSettingsProvider),
    );
    container.dispose();
    debugDefaultTargetPlatformOverride = null;
    await EasyLocalization.ensureInitialized();
    for (final (family, asset) in [
      ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
      (
        'packages/material_symbols_icons/MaterialSymbolsOutlined',
        'packages/material_symbols_icons/lib/fonts/MaterialSymbolsOutlined.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  testWidgets('debounces search, trims keywords and resets the page', (
    tester,
  ) async {
    final changes = <LibraryQuery>[];
    await _open(
      tester,
      initial: const LibraryQuery(page: 2),
      changed: changes.add,
    );
    await tester.enterText(find.byType(TextField), ' quantum ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(changes, isEmpty);
    await tester.enterText(find.byType(TextField), ' quantum notes ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 399));
    expect(changes, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(changes.single.keyword, 'quantum notes');
    expect(changes.single.page, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset cancels an unsubmitted search and clears every filter', (
    tester,
  ) async {
    final changes = <LibraryQuery>[];
    await _open(
      tester,
      initial: const LibraryQuery(
        page: 2,
        status: 'pending',
        category: 'physics',
        mime: 'image/',
      ),
      changed: changes.add,
    );
    await tester.enterText(find.byType(TextField), 'discard me');
    await tester.tap(find.text('Reset filters').first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(changes.last, const LibraryQuery());
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(changes.any((query) => query.keyword == 'discard me'), isFalse);
  });

  testWidgets('refresh does not expose stale results or next-page controls', (
    tester,
  ) async {
    var request = Future.value(_page);
    final provider = FutureProvider<ApiPage<LkmFile>>((ref) => request);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    request = Completer<ApiPage<LkmFile>>().future;
    container.invalidate(provider);
    await _open(tester, files: container.read(provider));
    expect(find.text(_file.originalName), findsNothing);
    expect(find.byTooltip('Next'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty search offers reset and failed request offers retry', (
    tester,
  ) async {
    final changes = <LibraryQuery>[];
    await _open(
      tester,
      initial: const LibraryQuery(keyword: 'missing'),
      files: const AsyncData(ApiPage.empty()),
      changed: changes.add,
    );
    expect(find.text('No matching files'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'discard me');
    await tester.pump();
    await tester.ensureVisible(find.text('Reset filters').last);
    await tester.tap(find.text('Reset filters').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(changes.last, const LibraryQuery());
    expect(changes.any((query) => query.keyword == 'discard me'), isFalse);
    await _open(
      tester,
      files: AsyncError(StateError('offline'), StackTrace.current),
    );
    expect(find.text('Could not load files'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('list and cards fit ${width.toInt()}px with category path', (
      tester,
    ) async {
      await _open(
        tester,
        size: Size(width, 900),
        initial: const LibraryQuery(category: 'physics-quantum'),
        locale: const Locale('zh', 'CN'),
      );
      await tester.pumpAndSettle();
      expect(find.text('基础学科'), findsOneWidget);
      expect(find.text('物理学'), findsOneWidget);
      expect(find.text('量子力学'), findsWidgets);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'file-library-list-${width.toInt()}');
      await tester.tap(find.byTooltip('卡片视图'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _capture(tester, 'file-library-cards-${width.toInt()}');
    });
  }
}
