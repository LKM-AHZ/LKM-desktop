import 'package:flutter_test/flutter_test.dart';
import 'package:island/files/widgets/file_detail_preview.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('flies the source image while detail metadata is still loading', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    final imageReady = ValueNotifier(false);
    addTearDown(imageReady.dispose);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Scaffold(
          body: Hero(
            tag: 'photo-1',
            child: const SizedBox(
              width: 80,
              height: 80,
              child: ColoredBox(key: Key('source-image'), color: Colors.blue),
            ),
          ),
        ),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: imageReady,
            builder: (_, ready, _) => FileDetailPreview(
              heroTag: 'photo-1',
              child: ready
                  ? const ColoredBox(
                      key: Key('loaded-image'),
                      color: Colors.blue,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    // Both in-route Heroes are hidden while their image is in the overlay.
    expect(find.byKey(const Key('source-image')), findsOneWidget);
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: 'the in-flight widget must be the source image, not a spinner',
    );
    imageReady.value = true;
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('loaded-image')), findsOneWidget);
    expect(tester.takeException(), isNull);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('source-image')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the destination Hero stable as its image loads', (
    tester,
  ) async {
    final ready = ValueNotifier(false);
    addTearDown(ready.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: ready,
            builder: (_, loaded, _) => FileDetailPreview(
              heroTag: 'photo-2',
              child: loaded ? const ColoredBox(color: Colors.blue) : null,
            ),
          ),
        ),
      ),
    );
    final before = tester.element(find.byType(Hero));
    final size = tester.getSize(find.byType(FileDetailPreview));
    ready.value = true;
    await tester.pump();
    expect(identical(before, tester.element(find.byType(Hero))), isTrue);
    expect(tester.getSize(find.byType(FileDetailPreview)), size);
    expect(tester.takeException(), isNull);
  });

  testWidgets('untagged image previews do not register an unrelated Hero', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FileDetailPreview(child: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    expect(find.byType(Hero), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
