import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:super_editor/super_editor.dart' as se;
import 'package:island/posts/widgets/compose/compose_bottom_dock.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/me/account_settings.dart';
import 'package:island/accounts/screens/profile.dart' show accountProvider;
import 'package:island/shared/widgets/content/markdown.dart'
    show stickerLookupProvider;
import 'package:island/shared/widgets/content/cloud_files.dart'
    show ProfilePictureWidget, CloudImageWidget;
import 'package:island/stickers/models/sticker.dart';
import 'package:island/core/config.dart';
import 'package:island/core/database.dart';
import 'package:island/core/network.dart';
import 'package:island/creators/screens/publishers_form.dart';
import 'package:island/data/database.dart';
import 'package:island/editor/content/content_editor.dart';
import 'package:island/posts/screens/compose_post.dart';
import 'package:island/posts/screens/post_detail.dart';
import 'package:island/posts/widgets/compose/block_content_editor.dart';
import 'package:island/posts/widgets/compose/compose_card.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:island/posts/widgets/compose/compose_state_utils.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:network_foundation/network_foundation.dart';
import 'package:network_sdk/network_sdk.dart';

/// Answers every request with an empty list so nothing touches the network.
class _EmptyResponseAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async => ResponseBody.fromString(
    jsonEncode(const []),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
      'x-total': ['0'],
    },
  );
}

SnPublisher _publisher() => SnPublisher.fromJson({
  'id': 'publisher',
  'type': 0,
  'name': 'publisher',
  'nick': 'P',
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-01T00:00:00Z',
});

SnPost _post({
  required String content,
  String id = 'post',
  bool truncated = false,
}) => SnPost.fromJson({
  'id': id,
  'type': 0,
  'content': content,
  'is_truncated': truncated,
  'chained_posts': const [],
  'publisher': _publisher().toJson(),
  'published_at': '2026-01-01T00:00:00Z',
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-01T00:00:00Z',
});

/// Mounts the fields exactly as the composer does, with [current] swappable
/// the way a composer swaps its state when a post arrives.
class _EditorHost extends HookWidget {
  final ValueNotifier<ComposeState?> current;

  const _EditorHost({required this.current});

  @override
  Widget build(BuildContext context) {
    final state = useValueListenable(current);
    if (state == null) return const SizedBox(height: 48);
    ComposeStateUtils.useEditorBootstrap(state);
    return BlockContentEditor(state: state, enabled: true);
  }
}

class _TestEditor extends Fake implements ContentEditorController {
  final imports = <String>[];
  late ValueChanged<String> publish;
  bool disposed = false;

  @override
  void setMarkdown(String markdown) => imports.add(markdown);

  @override
  void dispose() => disposed = true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final publisher = _publisher();
  final alice = SnAccount.fromJson({
    'id': 'account-1',
    'name': 'alice',
    'nick': 'Alice',
    'language': 'en-US',
    'is_superuser': false,
    'automated_id': null,
    'profile': {
      'id': 'profile-1',
      'picture': {'id': 'avatar-file'},
      'experience': 0,
      'level': 0,
      'leveling_progress': 0.0,
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
    },
    'perk_subscription': null,
    'activated_at': '2026-01-01T00:00:00Z',
    'created_at': '2026-01-01T00:00:00Z',
    'updated_at': '2026-01-01T00:00:00Z',
    'deleted_at': null,
  });
  late AppDatabase database;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    database = AppDatabase.web();
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Future<SnPost?> Function()? fullPost,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en')],
          path: 'assets/i18n',
          saveLocale: false,
          child: ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              databaseProvider.overrideWithValue(database),
              accountProvider('alice').overrideWith((_) async => alice),
              stickerLookupProvider('pack+wave').overrideWith(
                (_) async => SnSticker(
                  id: 'wave',
                  slug: 'wave',
                  packId: 'pack',
                  pack: null,
                  deletedAt: null,
                  image: const SnCloudFileReference(id: 'wave-file'),
                  createdAt: DateTime.utc(2026),
                  updatedAt: DateTime.utc(2026),
                ),
              ),
              apiClientProvider.overrideWithValue(
                Dio()..httpClientAdapter = _EmptyResponseAdapter(),
              ),
              publishersManagedProvider.overrideWith(
                (ref) async => <SnPublisher>[publisher],
              ),
              publishingSettingsProvider.overrideWith(
                (ref) async => SnPublishingSettings(
                  id: 'settings',
                  accountId: 'account',
                  defaultPostingPublisherId: publisher.id,
                  createdAt: DateTime.utc(2026, 1, 1),
                ),
              ),
              if (fullPost != null)
                postProvider('post').overrideWith((ref) => fullPost()),
            ],
            child: Builder(
              builder: (context) => mui.MaterialApp(
                locale: const Locale('en'),
                supportedLocales: const [Locale('en')],
                localizationsDelegates: [...context.localizationDelegates],
                theme: mui.ThemeData(
                  colorScheme: mui.ColorScheme.fromSeed(
                    seedColor: Colors.indigo,
                  ),
                ),
                home: mui.Material(child: SizedBox(height: 800, child: child)),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    // Bounded pumps, never pumpAndSettle: the composer's spinner animates
    // forever, so settling would burn pumpAndSettle's ten-minute timeout.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
  }

  Future<void> frames(WidgetTester tester, {int count = 10}) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
  }

  final surface = find.byType(se.SuperEditor);
  String editorText(WidgetTester tester) {
    final editor = tester.widget<se.SuperEditor>(surface);
    return se.StandardEditables(editor.editor).document
        .whereType<se.TextNode>()
        .map((node) => node.text.toPlainText())
        .join('\n');
  }

  for (final scene in [EditorScene.article, EditorScene.series]) {
    testWidgets('$scene restores Markdown in Island Editor', (tester) async {
      final state = ComposeLogic.createState();
      addTearDown(() => ComposeLogic.dispose(state));
      state.contentController.text = '**长文**';
      state.ensureEditorLoaded(scene: scene);
      await pump(tester, BlockContentEditor(state: state, enabled: true));
      await frames(tester);
      expect(find.byType(BlockEditor), findsOneWidget);
      expect(surface, findsNothing);
      expect(state.editorController!.characterCount, 2);
      expect(state.contentController.text, '**长文**');
    });
  }

  testWidgets('Island renders inline media and preserves spoiler delimiters', (
    tester,
  ) async {
    const source = '@alice :pack+wave: ==高亮== =!秘密!=';
    final state = ComposeLogic.createState();
    addTearDown(() => ComposeLogic.dispose(state));
    state.contentController.text = source;
    state.ensureEditorLoaded(scene: EditorScene.article);
    await pump(tester, BlockContentEditor(state: state, enabled: true));
    await frames(tester);
    final editor = tester.widget<BlockEditor>(find.byType(BlockEditor));
    expect(
      editorDocumentToMarkdown(editor.controller.editorState.document).trim(),
      source,
    );
    final colors = Theme.of(
      tester.element(find.byType(BlockEditor)),
    ).colorScheme;
    final styles = <String, TextStyle>{};
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && span.text != null && span.style != null) {
          styles[span.text!] = span.style!;
        }
        return true;
      });
    }
    expect(find.text('@'), findsOneWidget);
    expect(
      tester
          .widget<ProfilePictureWidget>(find.byType(ProfilePictureWidget))
          .file
          ?.id,
      'avatar-file',
    );
    expect(
      tester.widget<CloudImageWidget>(find.byType(CloudImageWidget)).file?.id,
      'wave-file',
    );
    expect(styles['高亮']?.backgroundColor, colors.tertiaryContainer);
    expect(styles['秘密']?.color, colors.onInverseSurface);
  });

  testWidgets(
    'Super Editor shows profile and sticker files without changing source offsets',
    (tester) async {
      const source = '@alice :pack+wave:';
      final state = ComposeLogic.createState();
      addTearDown(() => ComposeLogic.dispose(state));
      state.contentController.text = source;
      state.ensureEditorLoaded();
      await pump(tester, BlockContentEditor(state: state, enabled: true));
      await frames(tester);
      expect(find.text('@'), findsOneWidget);
      expect(
        tester
            .widget<ProfilePictureWidget>(find.byType(ProfilePictureWidget))
            .file
            ?.id,
        'avatar-file',
      );
      expect(
        tester.widget<CloudImageWidget>(find.byType(CloudImageWidget)).file?.id,
        'wave-file',
      );
      expect(editorText(tester), source);
      state.insertContent(' ok');
      await frames(tester);
      expect(state.contentController.text.trim(), '$source ok');
    },
  );

  for (final scene in EditorScene.values) {
    testWidgets('$scene captures the final keystroke before debounce', (
      tester,
    ) async {
      final state = ComposeLogic.createState();
      addTearDown(() => ComposeLogic.dispose(state));
      state.ensureEditorLoaded(scene: scene);
      await pump(tester, BlockContentEditor(state: state, enabled: true));
      await frames(tester);
      state.insertContent('最后一个字');
      final snapshot = ComposeLogic.createSubmissionSnapshot(state);
      expect(snapshot.content.trim(), '最后一个字');
      expect(state.contentController.text, snapshot.content);
      await tester.pump(const Duration(milliseconds: 150));
      expect(state.readMarkdown(), snapshot.content);
    });
  }

  test('composer syncs Markdown without echoing editor changes', () {
    final state = ComposeLogic.createState(originalPost: _post(content: 'old'));
    final editor = _TestEditor();
    state.ensureEditorLoaded(
      createEditor:
          ({
            required initialMarkdown,
            required onChange,
            required placeholder,
            required onPickImage,
            required onPaste,
            required imageUrlResolver,
          }) {
            expect(initialMarkdown, 'old');
            editor.publish = onChange;
            return editor;
          },
    );
    state.ensureEditorLoaded();
    expect(state.editorController, same(editor));
    editor.publish('**edited**');
    expect(state.contentController.text, '**edited**');
    expect(editor.imports, isEmpty);
    state.contentController.text = 'restored';
    expect(editor.imports, ['restored']);
    ComposeLogic.dispose(state);
    expect(editor.disposed, isTrue);
  });

  testWidgets('an editor booted after the field mounted still renders', (
    tester,
  ) async {
    final current = ValueNotifier<ComposeState?>(null);
    await pump(tester, _EditorHost(current: current));
    await frames(tester);

    // Before any state exists the field is a placeholder.
    expect(surface, findsNothing);

    // This is the edit composer's shape: the state (and its editor) only
    // exists once the post being edited arrived.
    final state = ComposeLogic.createState(
      originalPost: _post(content: 'body'),
    );
    addTearDown(() => ComposeLogic.dispose(state));
    current.value = state;
    await frames(tester);

    expect(surface, findsOneWidget);
    expect(editorText(tester), 'body');
  });

  testWidgets('swapping the composer state boots the new state s editor', (
    tester,
  ) async {
    final first = ComposeLogic.createState(originalPost: _post(content: 'old'));
    addTearDown(() => ComposeLogic.dispose(first));
    final current = ValueNotifier<ComposeState?>(first);
    await pump(tester, _EditorHost(current: current));
    await frames(tester);
    expect(editorText(tester), 'old');

    // Replacing the state used to leave the field without an editor: the
    // bootstrap effect was keyed `[]`, so it never ran again and the new
    // state's controller stayed null forever.
    final second = ComposeLogic.createState(
      originalPost: _post(content: 'new'),
    );
    addTearDown(() => ComposeLogic.dispose(second));
    current.value = second;
    await frames(tester);

    expect(surface, findsOneWidget);
    expect(editorText(tester), 'new');
    second.contentController.text = '**你好**👋🏽';
    await frames(tester);
    expect(editorText(tester), '你好👋🏽');
    expect(second.editorController!.characterCount, 3);
    expect(first.contentController.text, 'old');
  });

  testWidgets('editing a server post waits for its full copy', (tester) async {
    final fullPost = Completer<SnPost?>();
    await pump(
      tester,
      PostComposePane(
        originalPost: _post(content: 'intro only', truncated: true),
        chrome: PostComposeChrome.pane,
        onFinished: (_) {},
      ),
      fullPost: () => fullPost.future,
    );
    await frames(tester);

    // While the post is still in flight the composer never exists, so its
    // editor is never seeded from the abridged body — and, because no form
    // was built, none of the composer's timers are running either.
    expect(find.byType(PostComposeForm), findsNothing);
    expect(surface, findsNothing);
    // The pane builds material_ui's spinner, not flutter/material's.
    expect(find.byType(mui.CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a failed fetch of a post offers retry, not an editor', (
    tester,
  ) async {
    var attempts = 0;
    await pump(
      tester,
      PostComposePane(
        originalPost: _post(content: 'complete body'),
        chrome: PostComposeChrome.pane,
        onFinished: (_) {},
      ),
      fullPost: () async {
        attempts++;
        throw Exception('offline');
      },
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await frames(tester);

    expect(surface, findsNothing);
    expect(find.text('Failed to load post'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await frames(tester);
    expect(attempts, greaterThan(1));
  });

  testWidgets('editor inside an unbounded scroll host sizes up to its cap', (
    tester,
  ) async {
    final state = ComposeLogic.createState();
    addTearDown(() => ComposeLogic.dispose(state));
    state.contentController.text = '第一段';
    state.ensureEditorLoaded();
    await pump(
      tester,
      ListView(children: [BlockContentEditor(state: state, enabled: true)]),
    );
    await frames(tester);
    expect(tester.takeException(), isNull);
    final short = tester.getSize(find.byType(BlockContentEditor)).height;
    expect(short, greaterThan(56));

    state.contentController.text = List.filled(30, '很长的一段正文').join('\n');
    await frames(tester, count: 20);
    expect(tester.takeException(), isNull);
    final capped = tester.getSize(find.byType(BlockContentEditor)).height;
    expect(capped, greaterThan(short));
    expect(capped, lessThanOrEqualTo(320 + 16));
  });

  testWidgets('embeds and the sticker picker share the dock without overflow', (
    tester,
  ) async {
    final state = ComposeLogic.createState();
    addTearDown(() => ComposeLogic.dispose(state));

    // A dock-sized composer, the size where the separate sections used to
    // overflow once the sticker picker expanded.
    await pump(
      tester,
      SizedBox(height: 548, child: PostComposeForm(providedState: state)),
    );
    await frames(tester);

    // Nothing attached yet: the dock does not render at all, so no empty
    // band is left between the tags row and the toolbar.
    final dockScroll = find.descendant(
      of: find.byType(ComposeBottomDock),
      matching: find.byType(CustomScrollView),
    );
    expect(dockScroll, findsNothing);

    state.embeds.value = [
      {'type': 'survey', 'title': 'A survey'},
    ];
    await frames(tester);
    expect(find.text('A survey'), findsOneWidget);

    await tester.tap(find.byIcon(Symbols.sticky_note_2));
    await frames(tester);

    // The bottom dock is one scroll view now: embeds, attachments and the
    // picker scroll together and the form never paints an overflow stripe.
    expect(tester.takeException(), isNull);
    expect(find.text('A survey'), findsOneWidget);
    expect(dockScroll, findsOneWidget);
  });
}
