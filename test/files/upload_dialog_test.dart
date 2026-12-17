import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/files/widgets/upload_dialog.dart';
import 'package:material_ui/material_ui.dart';

late ThemeData _theme;

const _file = LkmFile(
  id: 'f1',
  originalName: 'report.pdf',
  mimeType: 'application/pdf',
  size: 12,
  status: 'pending',
);

class _Translations extends AssetLoader {
  const _Translations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('assets/i18n/en-US.json').readAsStringSync())
          as Map<String, dynamic>;
}

Future<void> _open(
  WidgetTester tester,
  LibraryUploadDialog dialog, {
  Size size = const Size(1200, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en', 'US')],
      path: 'assets/i18n',
      assetLoader: const _Translations(),
      child: ProviderScope(
        overrides: [
          fileUploadProjectsProvider.overrideWith(
            (ref) async => [
              {'id': 'project-1', 'title': 'Project One'},
            ],
          ),
        ],
        child: RepaintBoundary(
          key: const Key('capture'),
          child: Builder(
            builder: (context) => MaterialApp(
              theme: _theme,
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showDialog<LkmFile>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => dialog,
                    ),
                    child: const Text('open'),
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
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  final directory = Platform.environment['LKM_LIBRARY_SCREENSHOTS'];
  if (directory == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(directory).create(recursive: true);
    await File(
      '$directory/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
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
    await EasyLocalization.ensureInitialized();
    for (final (family, asset) in [
      ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  testWidgets(
    'keeps metadata on failure, prevents duplicate submits and retries',
    (tester) async {
      final pending = Completer<LkmFile>();
      var calls = 0;
      List<Object?>? metadata;
      await _open(
        tester,
        LibraryUploadDialog(
          fileName: 'report.pdf',
          categoryId: 'math',
          upload: (category, description, tags, classification, project) {
            calls++;
            metadata = [category, description, tags, classification, project];
            return calls == 1 ? pending.future : Future.value(_file);
          },
        ),
      );
      await tester.enterText(
        find.byType(TextField).at(0),
        '  Research report  ',
      );
      await tester.enterText(
        find.byType(TextField).at(1),
        'science, 数学，science, ',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Uploader and project members').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Project One').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(calls, 1);
      expect(metadata, [
        'math',
        'Research report',
        ['science', '数学'],
        'confidential',
        'project-1',
      ]);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      pending.completeError(StateError('Storage unavailable'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Storage unavailable'), findsOneWidget);
      expect(find.text('  Research report  '), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(LibraryUploadDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'version upload explains inheritance and hides editable visibility',
    (tester) async {
      await _open(
        tester,
        LibraryUploadDialog(
          fileName: 'revision.pdf',
          versionOf: _file,
          upload: (_, _, _, _, _) async => _file,
        ),
      );
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(
        find.textContaining('Category, visibility and project are inherited'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(LibraryUploadDialog), findsNothing);
    },
  );
  for (final size in [const Size(390, 844), const Size(1200, 1000)]) {
    testWidgets('upload dialog fits ${size.width.toInt()}px screen', (
      tester,
    ) async {
      await _open(
        tester,
        LibraryUploadDialog(
          fileName: 'Research report.pdf',
          categoryId: 'physics',
          upload: (_, _, _, _, _) async => _file,
        ),
        size: size,
      );
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'file-library-upload-${size.width.toInt()}');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(LibraryUploadDialog), findsNothing);
    });
  }
}
