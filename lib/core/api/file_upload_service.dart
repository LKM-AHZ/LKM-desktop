import 'dart:async';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:solar_network_foundation/solar_network_foundation.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/server_compatibility.dart';

/// Replaces the retired Solar Drive uploader: bytes go to the LKM file
/// library, and the returned [SnCloudFile] is a compatibility view over the
/// LKM row so existing attachment widgets keep rendering.
final fileUploadServiceProvider = Provider<FileUploadService>(
  (ref) => FileUploadService(ref),
);

class FileUploadService {
  FileUploadService(this._ref);

  final Ref _ref;

  /// Preferred over [FileUploader.getMimeType] so no Drive type is imported by
  /// call sites.
  static String mimeTypeOf(UniversalFile file) {
    final data = file.data;
    final name = file.displayName ?? (data is XFile ? data.name : null);
    final fromName = name == null ? null : lookupMimeType(name);
    if (fromName != null) return fromName;
    if (data is XFile && data.mimeType != null) return data.mimeType!;
    if (data is IDisplayableCloudFile) return data.mimeType;
    return 'application/octet-stream';
  }

  Completer<SnCloudFile?> createCloudFile({
    required UniversalFile fileData,
    String? poolId,
    String? parentId,
    String? path,
    String? workspaceId,
    String? encryptPassword,
    FileUploadMode? mode,
    String? usage,
    String? chatRoomId,
    String? applicationType,
    bool? imageCompressionEnabled,
    int? imageCompressionQuality,
    Function(double? progress, Duration estimate)? onProgress,
    CancelToken? cancelToken,
  }) {
    final completer = Completer<SnCloudFile?>();
    if (cancelToken != null && cancelToken.isCancelled) {
      completer.completeError(uploadCancelledError(), StackTrace.current);
      return completer;
    }

    final name =
        fileData.displayName ??
        (fileData.data is XFile ? (fileData.data as XFile).name : 'upload');
    _upload(
      fileData: fileData,
      name: name,
      usage: usage,
      chatRoomId: chatRoomId,
      onProgress: onProgress,
    ).then(completer.complete).catchError((Object error, StackTrace stack) {
      completer.completeError(error, stack);
    });
    return completer;
  }

  Future<SnCloudFile?> _upload({
    required UniversalFile fileData,
    required String name,
    String? usage,
    String? chatRoomId,
    Function(double? progress, Duration estimate)? onProgress,
  }) async {
    final session = _ref.read(lkmApiSessionProvider);
    if (!session.isSignedIn) {
      throw StateError('请先登录再上传文件');
    }
    if (usage == 'chat_message') {
      final capabilities = await _ref.read(serverCapabilitiesProvider.future);
      if (chatRoomId == null ||
          capabilities['chat_files']?.enabled != true ||
          (capabilities['chat_files']?.revision ?? 0) < 1) {
        throw StateError('chatSharing.updateServer'.tr());
      }
    }
    final bytes = await _readBytes(fileData.data);
    final api = _ref.read(filesApiProvider);
    final file = await session.run(
      () => api.upload(
        bytes: bytes,
        originalName: name,
        mimeType: mimeTypeOf(fileData),
        tags: usage == null ? const [] : [usage],
        chatRoomId: chatRoomId,
        onProgress: (progress) => onProgress?.call(progress, Duration.zero),
      ),
    );
    return cloudFileFromLibrary(file, previewUrl: api.previewUrl(file.id));
  }

  Future<Uint8List> _readBytes(dynamic data) async {
    if (data is XFile) return data.readAsBytes();
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    if (data is String) return Uint8List.fromList(data.codeUnits);
    throw ArgumentError('Unsupported upload source: ${data.runtimeType}');
  }

  /// The library has no rename endpoint; the refreshed row is returned so the
  /// caller can still update its in-memory label.
  Future<SnCloudFile> renameFile(String fileId, String newName) async {
    final session = _ref.read(lkmApiSessionProvider);
    final api = _ref.read(filesApiProvider);
    final file = await session.run(() => api.file(fileId));
    return cloudFileFromLibrary(file, previewUrl: api.previewUrl(fileId));
  }

  /// Saves one library file through the system picker.
  Future<void> saveFile({
    required String id,
    required String name,
    String mimeType = 'application/octet-stream',
  }) async {
    final session = _ref.read(lkmApiSessionProvider);
    final api = _ref.read(filesApiProvider);
    final info = await session.run(() => api.downloadUrl(id));
    if (info.isPresigned) {
      throw UnsupportedError('该文件需要外部下载：${info.url}');
    }
    final bytes = await session.run(() => api.downloadBytes(id));
    await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: mimeType);
  }

  Future<void> updateSensitiveMarks(String fileId, List<int> marks) async {
    // Sensitive marks are replaced by the library review flow.
  }
}

SnCloudFile cloudFileFromLibrary(LkmFile file, {required String previewUrl}) {
  final now = file.createdAt ?? DateTime.now();
  return SnCloudFile(
    id: file.id,
    accountId: '',
    description: file.description,
    indexed: false,
    isFolder: false,
    isMarkedRecycle: false,
    name: file.originalName,
    object: SnCloudFileObject(
      id: file.id,
      size: file.size,
      meta: const {},
      mimeType: file.mimeType,
      hash: null,
      hasCompression: false,
      hasThumbnail: false,
      fileReplicas: const [],
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    ),
    objectId: file.id,
    parentId: null,
    resourceIdentifier: file.id,
    storageId: null,
    storageUrl: previewUrl,
    mimeType: file.mimeType,
    applicationType: null,
    usage: null,
    fileMeta: const {},
    userMeta: const {},
    children: const [],
    childrenCount: 0,
    permissionStatus: null,
    uploadedAt: file.createdAt,
    expiredAt: file.expiresAt,
    updatedAt: now,
    createdAt: now,
    deletedAt: null,
  );
}
