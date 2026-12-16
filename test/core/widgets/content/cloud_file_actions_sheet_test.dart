import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/api/file_upload_service.dart';
import 'package:island/core/widgets/content/cloud_file_actions_sheet.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

void main() {
  testWidgets('opens detail through its host after the action sheet closes', (
    tester,
  ) async {
    var opened = false;
    final item = SnCloudFileReference(
      id: 'file-1',
      name: 'notes.txt',
      mimeType: 'text/plain',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [serverUrlProvider.overrideWithValue('https://example.com')],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => CloudFileActionsSheet.show(
                  context: context,
                  item: item,
                  onOpenDetail: () async {
                    expect(find.byType(CloudFileActionsSheet), findsNothing);
                    opened = true;
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('openInViewer'), 180);
    await tester.tap(find.text('openInViewer'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('executes media save from the action sheet', (tester) async {
    final item = SnCloudFileReference(
      id: 'remote-image',
      name: 'image.jpg',
      mimeType: 'image/jpeg',
      storageUrl: 'https://example.com/image.jpg',
    );
    late _RecordingUploader uploader;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serverUrlProvider.overrideWithValue('https://example.com'),
          fileUploadServiceProvider.overrideWith(
            (ref) => uploader = _RecordingUploader(ref),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    CloudFileActionsSheet.show(context: context, item: item),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('saveToGallery'));
    await tester.pumpAndSettle();

    expect(uploader.savedId, item.id);
    expect(uploader.savedName, item.name);
  });
}

class _RecordingUploader extends FileUploadService {
  _RecordingUploader(super.ref);

  String? savedId;
  String? savedName;

  @override
  Future<void> saveFile({
    required String id,
    required String name,
    String mimeType = 'application/octet-stream',
  }) async {
    savedId = id;
    savedName = name;
  }
}
