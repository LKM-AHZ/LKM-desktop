import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/files_api.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handle);

  final ResponseBody Function(RequestOptions options) handle;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _envelope(Object? data) =>
    _json({'code': 0, 'message': 'ok', 'data': data});

const _fileRow = {
  'id': 'f1',
  'original_name': 'photo.png',
  'mime_type': 'image/png',
  'size': 3,
  'status': 'pending',
};

void main() {
  test(
    'download rejects business errors and HTTP errors instead of saving them',
    () async {
      for (final status in [200, 403]) {
        final adapter = _Adapter(
          (_) => ResponseBody.fromString(
            jsonEncode({
              'code': ApiCode.forbidden,
              'message': 'Denied',
              'data': null,
            }),
            status,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        );
        final api = FilesApi(
          ApiClient(
            serverUrl: 'https://example.com',
            dio: Dio()..httpClientAdapter = adapter,
          ),
        );
        await expectLater(
          api.downloadBytes('f1'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiCode.forbidden,
            ),
          ),
        );
      }
    },
  );

  test('a JSON attachment is preserved as file content', () async {
    final content = jsonEncode({'code': 2, 'message': 'data, not an error'});
    final adapter = _Adapter(
      (_) => ResponseBody.fromString(
        content,
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          'content-disposition': ['attachment; filename=data.json'],
        },
      ),
    );
    final api = FilesApi(
      ApiClient(
        serverUrl: 'https://example.com',
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );
    expect(utf8.decode(await api.downloadBytes('f1')), content);
  });

  test('search and MIME filters use one server-paginated request', () async {
    final adapter = _Adapter(
      (options) => _envelope({
        'items': [_fileRow],
        'total': 5,
        'page': 2,
        'pages': 3,
      }),
    );
    final api = FilesApi(
      ApiClient(
        serverUrl: 'https://example.com',
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );
    final result = await api.files(
      mimePrefix: 'image/',
      keyword: '量子模型',
      categoryId: 'math',
      status: 'pending',
      sort: 'downloads',
      page: 2,
      limit: 2,
    );
    expect(adapter.requests.single.queryParameters, {
      'page': 2,
      'limit': 2,
      'mime_prefix': 'image/',
      'keyword': '量子模型',
      'category_id': 'math',
      'status': 'pending',
      'sort': 'downloads',
    });
    expect(result.total, 5);
    expect(result.page, 2);
    expect(result.hasMore, isTrue);
  });

  test('preview bytes use the conversion endpoint', () async {
    final adapter = _Adapter((options) {
      expect(options.path, '/files/f1/preview');
      return ResponseBody.fromBytes([37, 80, 68, 70], 200);
    });
    final api = FilesApi(
      ApiClient(
        serverUrl: 'https://example.com',
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );
    expect(await api.previewBytes('f1'), [37, 80, 68, 70]);
  });

  test('upload version uses multipart and correct endpoint', () async {
    final adapter = _Adapter((options) {
      expect(options.path, '/files/f1/versions');
      expect(options.contentType, startsWith('multipart/form-data'));
      expect(options.data, isA<FormData>());
      return _envelope({..._fileRow, 'version': 2});
    });
    final api = FilesApi(
      ApiClient(
        serverUrl: 'https://example.com',
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );
    final file = await api.uploadVersion(
      'f1',
      bytes: Uint8List.fromList([1]),
      originalName: 'photo.png',
      mimeType: 'image/png',
    );
    expect(file.version, 2);
  });

  test('direct upload runs init → presigned PUT → confirm', () async {
    final put = _Adapter((_) => ResponseBody.fromString('', 200));
    var step = 0;
    final api = _Adapter((options) {
      step += 1;
      if (options.uri.path.endsWith('/upload-init')) {
        return _envelope({
          'mode': 'direct',
          'upload_id': 'u1',
          'presigned_url': 'https://s3.example/up/u1?X-Amz-Signature=x',
        });
      }
      return _envelope(_fileRow);
    });
    final files = FilesApi(
      ApiClient(
        serverUrl: 'https://community.example',
        dio: Dio()..httpClientAdapter = api,
      ),
      putClient: Dio()..httpClientAdapter = put,
    );

    final file = await files.upload(
      bytes: Uint8List.fromList([1, 2, 3]),
      originalName: 'photo.png',
      mimeType: 'image/png',
      classification: 'confidential',
      projectId: 'project-1',
    );

    expect(file.id, 'f1');
    expect(file.isPending, isTrue);
    expect(
      step,
      2,
      reason: 'init + confirm reach the service; the PUT does not',
    );

    final init = api.requests.first;
    expect(init.uri.path, '/api/v1/files/upload-init');
    expect(init.data, {
      'original_name': 'photo.png',
      'mime_type': 'image/png',
      'category_id': '',
      'description': '',
      'tags': <String>[],
      'classification': 'confidential',
      'project_id': 'project-1',
    });
    expect(api.requests.last.uri.path, '/api/v1/files/u1/confirm');

    final upload = put.requests.single;
    expect(upload.method, 'PUT');
    expect(upload.uri.toString(), 'https://s3.example/up/u1?X-Amz-Signature=x');
    expect(upload.headers['Content-Type'], 'image/png');
    expect(upload.headers['Content-Length'], 3);
    expect(upload.headers.containsKey('Authorization'), isFalse);
  });

  test('a sync-mode server falls back to multipart POST /files', () async {
    final api = _Adapter((options) {
      if (options.uri.path.endsWith('/upload-init')) {
        return _envelope({'mode': 'sync'});
      }
      return _envelope(_fileRow);
    });
    final files = FilesApi(
      ApiClient(
        serverUrl: 'https://community.example',
        dio: Dio()..httpClientAdapter = api,
      ),
      putClient: Dio()..httpClientAdapter = _Adapter((_) => _json({})),
    );

    final file = await files.upload(
      bytes: Uint8List.fromList([1, 2, 3]),
      originalName: 'photo.png',
      mimeType: 'image/png',
      categoryId: 'cat',
      description: '图',
      tags: const ['a'],
      classification: 'confidential',
      projectId: 'project-1',
    );

    expect(file.id, 'f1');
    final request = api.requests.last;
    expect(request.uri.path, '/api/v1/files');
    expect(request.method, 'POST');
    final form = request.data as FormData;
    final fields = Map.fromEntries(form.fields);
    expect(fields['category_id'], 'cat');
    expect(fields['classification'], 'confidential');
    expect(fields['project_id'], 'project-1');
    expect(fields['description'], '图');
    expect(fields['tags'], '["a"]');
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'photo.png');
  });

  test('previewUrl strips the API prefix and points at the preview route', () {
    final files = FilesApi(
      ApiClient(
        serverUrl: 'https://community.example/api/v1',
        dio: Dio()..httpClientAdapter = _Adapter((_) => _json({})),
      ),
    );

    expect(
      files.previewUrl('f1'),
      'https://community.example/api/v1/files/f1/preview',
    );
  });

  test('library list forwards filters and parses the full row', () async {
    final api = _Adapter(
      (_) => _json({
        'code': 0,
        'message': 'ok',
        'data': {
          'items': [
            {
              ..._fileRow,
              'status': 'approved',
              'uploader_name': 'alma',
              'uploader_id': 'owner-1',
              'document_code': 'WL-SYBG-2026-001',
              'classification': 'internal',
              'project_id': 'project-1',
              'category_name': '物理',
              'download_count': 7,
              'view_count': 9,
              'version': 2,
              'tags': ['力学'],
              'created_at': '2026-11-10T10:00:00+00:00',
            },
          ],
          'total': 1,
          'page': 1,
          'pages': 1,
        },
      }),
    );
    final files = FilesApi(
      ApiClient(
        serverUrl: 'https://community.example',
        dio: Dio()..httpClientAdapter = api,
      ),
    );

    final page = await files.files(status: 'approved', sort: 'downloads');

    final request = api.requests.single;
    expect(request.uri.path, '/api/v1/files');
    expect(request.uri.queryParameters['status'], 'approved');
    expect(request.uri.queryParameters['sort'], 'downloads');
    expect(page.items.single.categoryName, '物理');
    expect(page.items.single.uploaderId, 'owner-1');
    expect(page.items.single.documentCode, 'WL-SYBG-2026-001');
    expect(page.items.single.classification, 'internal');
    expect(page.items.single.projectId, 'project-1');
    expect(page.items.single.downloadCount, 7);
    expect(page.items.single.tags, ['力学']);
  });

  test('download url and bytes use their own endpoints', () async {
    var call = 0;
    final api = _Adapter((options) {
      call += 1;
      if (options.uri.path.endsWith('/download/url')) {
        return _envelope({
          'kind': 'presigned',
          'url': 'https://s3.example/dl/f1',
        });
      }
      return ResponseBody.fromBytes([1, 2, 3], 200);
    });
    final files = FilesApi(
      ApiClient(
        serverUrl: 'https://community.example',
        dio: Dio()..httpClientAdapter = api,
      ),
    );

    final info = await files.downloadUrl('f1');
    expect(info.isPresigned, isTrue);
    expect(info.url, 'https://s3.example/dl/f1');

    final bytes = await files.downloadBytes('f1');
    expect(bytes, [1, 2, 3]);
    expect(api.requests.last.uri.path, '/api/v1/files/f1/content');
    expect(call, 2);
  });
  test(
    'chat uploads send room scope in both direct and multipart flows',
    () async {
      for (final direct in [false, true]) {
        final adapter = _Adapter((options) {
          if (options.path.endsWith('/upload-init')) {
            return _envelope(
              direct
                  ? {
                      'mode': 'direct',
                      'upload_id': 'up',
                      'presigned_url': 'https://objects.example/up',
                    }
                  : {'mode': 'sync'},
            );
          }
          return _envelope({
            ..._fileRow,
            'status': 'approved',
            'chat_room_id': 'grp',
            'expires_at': '2026-12-20T12:00:00Z',
          });
        });
        final putAdapter = _Adapter((_) => _json({}));
        final api = FilesApi(
          ApiClient(
            serverUrl: 'https://example.com',
            dio: Dio()..httpClientAdapter = adapter,
          ),
          putClient: Dio()..httpClientAdapter = putAdapter,
        );
        final file = await api.upload(
          bytes: Uint8List.fromList([1]),
          originalName: 'chat.txt',
          mimeType: 'text/plain',
          chatRoomId: 'grp',
        );
        expect((adapter.requests.first.data as Map)['chat_room_id'], 'grp');
        if (!direct) {
          expect(
            Map.fromEntries(
              (adapter.requests.last.data as FormData).fields,
            )['chat_room_id'],
            'grp',
          );
        }
        expect(file.chatRoomId, 'grp');
        expect(file.expiresAt!.toUtc(), DateTime.utc(2026, 12, 20, 12));
      }
    },
  );

  test('explicit library retention submits through its own endpoint', () async {
    final adapter = _Adapter(
      (_) => _envelope({..._fileRow, 'id': 'library-copy'}),
    );
    final api = FilesApi(
      ApiClient(
        serverUrl: 'https://example.com',
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );
    final copy = await api.shareToLibrary('f1');
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/files/f1/share-to-library');
    expect(copy.id, 'library-copy');
  });
}
