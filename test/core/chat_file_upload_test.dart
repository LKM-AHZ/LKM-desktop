import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/api/file_upload_service.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/server_compatibility.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

class _Session extends ApiSession {
  _Session(SharedPreferences prefs)
    : super(prefs: prefs, serverUrl: 'https://community.example');
  @override
  bool get isSignedIn => true;
  @override
  Future<T> run<T>(Future<T> Function() action) => action();
}

class _Files extends FilesApi {
  _Files() : super(ApiClient(serverUrl: 'https://community.example'));
  final rooms = <String?>[];

  @override
  Future<LkmFile> upload({
    required Uint8List bytes,
    required String originalName,
    required String mimeType,
    String categoryId = '',
    String description = '',
    List<String> tags = const [],
    String classification = 'public',
    String? projectId,
    String? chatRoomId,
    void Function(double?)? onProgress,
  }) async {
    rooms.add(chatRoomId);
    return LkmFile(
      id: 'file',
      originalName: originalName,
      mimeType: mimeType,
      size: bytes.length,
      status: 'approved',
      chatRoomId: chatRoomId,
      expiresAt: chatRoomId == null ? null : DateTime.utc(2026, 12, 20),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  test(
    'old server cannot silently retain new chat attachments forever',
    () async {
      final prefs = await SharedPreferences.getInstance();
      for (final capabilities in <Map<String, ServerCapability>>[
        {},
        {'chat_files': const ServerCapability(enabled: false, revision: 1)},
        {'chat_files': const ServerCapability(enabled: true, revision: 0)},
      ]) {
        final files = _Files();
        final container = ProviderContainer(
          overrides: [
            lkmApiSessionProvider.overrideWithValue(_Session(prefs)),
            filesApiProvider.overrideWithValue(files),
            serverCapabilitiesProvider.overrideWith(
              (ref) async => capabilities,
            ),
          ],
        );
        addTearDown(container.dispose);
        await expectLater(
          container
              .read(fileUploadServiceProvider)
              .createCloudFile(
                fileData: UniversalFile(
                  data: XFile.fromData(Uint8List.fromList([1]), name: 'a.txt'),
                  type: UniversalFileType.file,
                ),
                usage: 'chat_message',
                chatRoomId: 'grp',
              )
              .future,
          throwsStateError,
        );
        expect(files.rooms, isEmpty);
      }
    },
  );

  test(
    'uploader keeps room scope and expiry while library uploads stay permanent',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final files = _Files();
      final container = ProviderContainer(
        overrides: [
          lkmApiSessionProvider.overrideWithValue(_Session(prefs)),
          filesApiProvider.overrideWithValue(files),
          serverCapabilitiesProvider.overrideWith(
            (ref) async => {
              'chat_files': const ServerCapability(enabled: true, revision: 1),
            },
          ),
        ],
      );
      addTearDown(container.dispose);
      final uploader = container.read(fileUploadServiceProvider);
      final data = UniversalFile(
        data: XFile.fromData(Uint8List.fromList([1]), name: 'a.txt'),
        type: UniversalFileType.file,
      );
      final chat = await uploader
          .createCloudFile(
            fileData: data,
            usage: 'chat_message',
            chatRoomId: 'grp',
          )
          .future;
      final library = await uploader
          .createCloudFile(fileData: data, usage: 'post')
          .future;
      expect(files.rooms, ['grp', null]);
      expect(chat!.expiredAt, DateTime.utc(2026, 12, 20));
      expect(library!.expiredAt, isNull);
    },
  );
}
