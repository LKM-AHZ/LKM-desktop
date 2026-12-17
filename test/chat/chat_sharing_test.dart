import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/chat/widgets/chat_share_picker.dart';
import 'package:island/chat/widgets/chat_shared_link.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/config.dart';
import 'package:island/core/services/deeplink_service.dart';
import 'package:island/core/theme.dart';
import 'package:island/files/screens/file_detail.dart';
import 'package:island/posts/screens/post_detail.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/content/markdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _id = '0198f0c2-1d4e-7a3b-9c6d-2f5e8a1b4c7d';
const _id2 = '0198f0c2-1d4e-7a3b-9c6d-2f5e8a1b4c7e';
const _file = LkmFile(
  id: _id,
  originalName: '实验报告.pdf',
  mimeType: 'application/pdf',
  size: 12,
  status: 'approved',
);

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(
            File('$path/${locale.toLanguageTag()}.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  ProviderContainer? container,
  RootStackRouter? router,
  Brightness brightness = Brightness.light,
  double scale = 1,
}) async {
  final prefs = await SharedPreferences.getInstance();
  container ??= ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  final theme = createAppTheme(brightness, container.read(appSettingsProvider));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: EasyLocalization(
        supportedLocales: const [Locale('zh', 'CN')],
        startLocale: const Locale('zh', 'CN'),
        saveLocale: false,
        path: 'assets/i18n',
        assetLoader: const _Translations(),
        child: Builder(
          builder: (context) {
            Widget builder(BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: child!,
              ),
            );
            final delegates = [
              ...context.localizationDelegates,
              ...GlobalMaterialLocalizations.delegates,
            ];
            return router == null
                ? MaterialApp(
                    theme: theme,
                    debugShowCheckedModeBanner: false,
                    locale: context.locale,
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: delegates,
                    builder: builder,
                    home: home,
                  )
                : MaterialApp.router(
                    theme: theme,
                    debugShowCheckedModeBanner: false,
                    locale: context.locale,
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: delegates,
                    builder: builder,
                    routerConfig: router.config(),
                  );
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  final directory = Platform.environment['LKM_CHAT_SCREENSHOTS'];
  if (directory == null) return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$directory/$name.png').create(recursive: true);
    await File(
      '$directory/$name.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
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
      final loader = FontLoader(family)..addFont(rootBundle.load(asset));
      await loader.load();
    }
  });
  setUp(
    () => DeeplinkService().configureSiteUrl(() => 'https://community.example'),
  );
  tearDown(() => DeeplinkService().dispose());

  test('only current-site and exact supported resource URLs become cards', () {
    for (final path in ['files/$_id', 'content/$_id', 'forum/post/$_id']) {
      expect(
        parseChatSharedLink(Uri.parse('https://community.example/$path')),
        isNotNull,
      );
      expect(parseChatSharedLink(Uri.parse('lkm://$path')), isNotNull);
      expect(
        parseChatSharedLink(Uri.parse('https://foreign.example/$path')),
        isNull,
      );
    }
    for (final path in [
      'files/not-an-id',
      'files/$_id/extra',
      'content/categories',
    ]) {
      expect(
        parseChatSharedLink(Uri.parse('https://community.example/$path')),
        isNull,
      );
    }
    expect(
      chatShareUrl(id: _id, file: true),
      'https://community.example/files/$_id',
    );
  });

  testWidgets(
    'shared file and post render as cards and open their detail routes',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          fileDetailProvider(_id).overrideWith((ref) async => _file),
          contentItemProvider(_id2).overrideWith(
            (ref) async => LkmContentItem.fromJson({
              'id': _id2,
              'title': '实验讨论',
              'excerpt': '分享讨论中的方法与结果',
              'authorName': '小林',
            }),
          ),
        ],
      );
      final router = RootStackRouter.build(
        routes: [
          NamedRouteDef(
            name: 'Home',
            path: '/',
            builder: (context, data) => Scaffold(
              body: SizedBox(
                width: 280,
                child: MarkdownTextContent(
                  content:
                      'https://community.example/files/$_id\n\nhttps://community.example/content/$_id2',
                  embedPostLinks: true,
                ),
              ),
            ),
          ),
          NamedRouteDef(
            name: FileDetailRoute.name,
            path: '/files/:id',
            builder: (_, _) => const Scaffold(body: Text('opened file')),
          ),
          NamedRouteDef(
            name: ContentDetailRoute.name,
            path: '/content/:id',
            builder: (_, _) => const Scaffold(body: Text('opened post')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await _pump(
        tester,
        const SizedBox(),
        container: container,
        router: router,
      );
      expect(find.byType(ChatSharedLink), findsNWidgets(2));
      expect(find.text('实验报告.pdf'), findsOneWidget);
      expect(find.text('实验讨论'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'shared-cards');
      await tester.tap(find.text('实验报告.pdf'));
      await tester.pumpAndSettle();
      expect(router.current.name, FileDetailRoute.name);
      expect(find.text('opened file'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('实验讨论'));
      await tester.pumpAndSettle();
      expect(router.current.name, ContentDetailRoute.name);
    },
  );

  testWidgets(
    'unavailable resources show fallback and retry fetches them again',
    (tester) async {
      var attempts = 0;
      final prefs = await SharedPreferences.getInstance();
      await _pump(
        tester,
        const Scaffold(
          body: SizedBox(
            width: 280,
            child: ChatSharedLink(id: _id, file: true),
          ),
        ),
        container: ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            fileDetailProvider(_id).overrideWith((ref) async {
              if (attempts++ == 0) throw StateError('expired or forbidden');
              return _file;
            }),
          ],
        ),
      );
      expect(find.text('内容不可用、已过期或暂无访问权限'), findsOneWidget);
      await tester.tap(find.byTooltip('重试'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('实验报告.pdf'), findsOneWidget);
    },
  );

  testWidgets(
    'picker searches, paginates and returns a post URL without sending',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final seen = <({bool files, String query, int page})>[];
      String? selected;
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          chatShareEntriesProvider.overrideWith((ref, filter) async {
            seen.add(filter);
            return (
              pages: 2,
              items: [
                (
                  id: _id,
                  title: filter.files ? '实验报告.pdf' : '实验讨论',
                  subtitle: filter.query,
                  file: filter.files,
                ),
              ],
            );
          }),
        ],
      );
      await _pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              child: const Text('open'),
              onPressed: () async {
                selected = await showModalBottomSheet<String>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ChatSharePicker(),
                );
              },
            ),
          ),
        ),
        container: container,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('站内帖子'));
      await tester.enterText(
        find.byKey(const ValueKey('chat-share-search')),
        ' 实验 ',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(seen.last, (files: false, query: '实验', page: 1));
      await tester.tap(find.byTooltip('下一页'));
      await tester.pumpAndSettle();
      expect(seen.last.page, 2);
      await tester.tap(find.text('实验讨论'));
      await tester.pumpAndSettle();
      expect(selected, 'https://community.example/content/$_id');
    },
  );

  for (final (width, brightness, scale) in [
    (320.0, Brightness.light, 1.4),
    (390.0, Brightness.light, 1.0),
    (900.0, Brightness.dark, 1.0),
  ]) {
    testWidgets('share picker fits $width with text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = await SharedPreferences.getInstance();
      await _pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<String>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const ChatSharePicker(),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        brightness: brightness,
        scale: scale,
        container: ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            chatShareEntriesProvider.overrideWith(
              (ref, filter) async => (
                pages: 1,
                items: [
                  (
                    id: _id,
                    title: '实验报告：2026 年数据整理与结果分析.pdf',
                    subtitle: '方法、数据与结论',
                    file: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _capture(tester, 'share-picker-${width.toInt()}');
    });
  }
}
