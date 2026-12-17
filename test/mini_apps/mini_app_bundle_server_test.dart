import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/mini_apps/host/mini_app_bundle_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // real loopback sockets for this test

  final assets = {
    'assets/webf/demo/index.html': '<html>demo</html>',
    'assets/webf/demo/assets/app.js': 'export const ok = 1;',
  };

  late MiniAppBundleServer server;
  late Uri base;

  setUp(() async {
    server = MiniAppBundleServer(
      loader: (key) async {
        final body = assets[key];
        if (body == null) throw FlutterError('missing $key');
        return ByteData.sublistView(Uint8List.fromList(utf8.encode(body)));
      },
    );
    base = await server.entryUri('assets/webf/demo/index.html');
  });

  tearDown(() => server.close());

  Future<HttpClientResponse> get(String path) async {
    final client = HttpClient();
    final request = await client.getUrl(base.replace(path: path));
    final response = await request.close();
    return response;
  }

  test('serves the entry and lazy chunks with correct types', () async {
    final index = await get('/assets/webf/demo/index.html');
    expect(index.statusCode, 200);
    expect(index.headers.contentType?.mimeType, 'text/html');
    expect(await utf8.decodeStream(index), contains('demo'));

    final chunk = await get('/assets/webf/demo/assets/app.js');
    expect(chunk.statusCode, 200);
    expect(chunk.headers.contentType?.mimeType, 'text/javascript');
    expect(await utf8.decodeStream(chunk), contains('export const ok'));
  });

  test('rejects traversal, unknown keys and writes', () async {
    expect((await get('/assets/webf/%2e%2e/secret.txt')).statusCode, 400);
    expect((await get('/assets/webf/demo/nope.js')).statusCode, 404);

    final client = HttpClient();
    final request = await client.postUrl(base.replace(
      path: '/assets/webf/demo/index.html',
    ));
    expect((await request.close()).statusCode, 405);
  });
}
