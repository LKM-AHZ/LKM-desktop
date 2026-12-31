import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/shared/widgets/content/markdown.dart'
    show stickerLookupProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:island/editor/content/super_editor_adapter.dart';
import 'package:super_editor/super_editor.dart' as se;

void main() {
  testWidgets(
    'Super Editor replaces mentions and restores Markdown without echo',
    (tester) async {
      final changes = <String>[];
      final controller = createSuperEditor(
        initialMarkdown: '**你好** ',
        onChange: changes.add,
        placeholder: 'Write',
        onPickImage: () async => null,
        onPaste: () async => false,
        imageUrlResolver: (_, _) => null,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            stickerLookupProvider("pack+wave").overrideWith((_) async => null),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: controller.buildEditor(
                editable: true,
                shrinkWrap: true,
                textStyle: null,
                onKeyEvent: (_) => null,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(se.SuperEditor), findsOneWidget);
      controller.insertText(' @al');
      await tester.pump();
      final end = controller.caret!.offset;
      controller.replaceInCurrentBlock(end - 3, end, '@alice ');
      await tester.pump();
      expect(changes.last, contains('@alice'));
      expect(controller.caret!.text, contains('你好'));
      expect(controller.caret!.text, endsWith('@alice '));
      expect(changes.last, contains('**你好**'));
      changes.clear();
      controller.setMarkdown('**换稿**👋🏽');
      await tester.pump();
      expect(controller.characterCount, 3);
      expect(changes, isEmpty);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await tester.pump();
    },
  );

  testWidgets(
    'format bar wraps selected text, toggles markers and supports undo',
    (tester) async {
      final changes = <String>[];
      final controller = createSuperEditor(
        initialMarkdown: '原文',
        onChange: changes.add,
        placeholder: 'Write',
        onPickImage: () async => null,
        onPaste: () async => false,
        imageUrlResolver: (_, _) => null,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            stickerLookupProvider("pack+wave").overrideWith((_) async => null),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 310,
                child: controller.buildEditor(
                  editable: true,
                  shrinkWrap: true,
                  textStyle: null,
                  onKeyEvent: (_) => null,
                ),
              ),
            ),
          ),
        ),
      );
      final editor = tester
          .widget<se.SuperEditor>(find.byType(se.SuperEditor))
          .editor;
      final id = se.StandardEditables(editor).document.first.id;
      se.DocumentPosition at(int i) => se.DocumentPosition(
        nodeId: id,
        nodePosition: se.TextNodePosition(offset: i),
      );
      editor.execute([
        se.ChangeSelectionRequest(
          se.DocumentSelection(base: at(2), extent: at(0)),
          se.SelectionChangeType.expandSelection,
          se.SelectionReason.userInteraction,
        ),
      ]);
      await tester.pump();
      Future<void> press(IconData icon) async {
        await tester.tap(find.byIcon(icon));
        await tester.pump();
      }

      await press(Icons.border_color_outlined);
      expect(changes.last.trim(), '==原文==');
      await press(Icons.border_color_outlined);
      expect(changes.last.trim(), '原文');
      await press(Icons.visibility_off_outlined);
      expect(changes.last.trim(), '=!原文!=');
      await press(Icons.undo);
      expect(changes.last.trim(), '原文');
      await press(Icons.redo);
      expect(changes.last.trim(), '=!原文!=');
      controller.setMarkdown('');
      await tester.pump();
      await press(Icons.border_color_outlined);
      controller.insertText('新内容');
      await tester.pump();
      expect(changes.last.trim(), '==新内容==');
      controller.setMarkdown('正文');
      await tester.pump();
      await press(Icons.format_bold);
      controller.insertText('粗体');
      await tester.pump();
      expect(changes.last.trim(), '正文**粗体**');
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await tester.pump();
    },
  );

  testWidgets(
    'inline styles only decorate layout text and skip email addresses',
    (tester) async {
      const source = '@alice :pack+wave: ==高亮== =!秘密!= a@b.test';
      final changes = <String>[];
      final controller = createSuperEditor(
        initialMarkdown: source,
        onChange: changes.add,
        placeholder: 'Write',
        onPickImage: () async => null,
        onPaste: () async => false,
        imageUrlResolver: (_, _) => null,
      );
      for (final editable in [true, false]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              stickerLookupProvider(
                "pack+wave",
              ).overrideWith((_) async => null),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: controller.buildEditor(
                  editable: editable,
                  shrinkWrap: true,
                  textStyle: null,
                  onKeyEvent: (_) => null,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final field = tester.widget<se.TextComponent>(
          find.byType(se.TextComponent).first,
        );
        final colors = Theme.of(
          tester.element(find.byType(se.TextComponent).first),
        ).colorScheme;
        TextStyle style(String token) => field.textStyleBuilder(
          field.text.getAllAttributionsAt(source.indexOf(token)),
        );
        expect(field.text.length, source.length);
        expect(field.text.toPlainText(), contains('alice'));
        expect(field.text.placeholders.keys, [0, source.indexOf(':pack')]);
        expect(style('@alice').height, 1.5);
        expect(style('@alice').color, colors.primary);
        expect(style(':pack').backgroundColor, colors.secondaryContainer);
        expect(style('高亮').backgroundColor, colors.tertiaryContainer);
        expect(
          style('秘密').color,
          editable ? colors.onInverseSurface : Colors.transparent,
        );
        expect(style('@b').color, isNot(colors.primary));
        expect(
          find.byIcon(Icons.format_bold),
          editable ? findsOneWidget : findsNothing,
        );
      }
      expect(changes, isEmpty);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await tester.pump();
    },
  );
}
