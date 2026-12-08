import 'dart:io';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';

/// Serves bundled mini app assets over loopback HTTP for WebF.
///
/// WebF's `assets://` ESM loader mangles relative dynamic imports
/// (`./chunk.js` becomes `/assets:/...`) and rejects absolute ones, while a
/// single-file build executes every lazy chunk at startup. Loading the same
/// files from an HTTP origin sidesteps both; the server only exposes keys
/// under `assets/webf/`, and only to loopback.
class MiniAppBundleServer {
  MiniAppBundleServer({Future<ByteData> Function(String key)? loader})
    : _load = loader ?? rootBundle.load;

  final Future<ByteData> Function(String key) _load;
  HttpServer? _server;
  Future<HttpServer>? _starting;

  /// URL of [entryAsset] (`assets/webf/<app>/index.html`) on the origin.
  Future<Uri> entryUri(String entryAsset) async {
    final server = _server ?? await (_starting ??= _bind());
    return Uri.parse('http://127.0.0.1:${server.port}/$entryAsset');
  }

  Future<void> close() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<HttpServer> _bind() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server = server;
    _starting = null;
    server.listen(_handle);
    return server;
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      final path = Uri.decodeComponent(request.uri.path);
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        return;
      }
      if (!path.startsWith('/assets/webf/') || path.contains('..')) {
        response.statusCode = HttpStatus.badRequest;
        return;
      }
      final data = await _load(path.substring(1));
      response.headers.contentType = _contentType(path);
      response.contentLength = data.lengthInBytes;
      if (request.method == 'GET') {
        response.add(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      }
    } on FlutterError {
      response.statusCode = HttpStatus.notFound;
    } catch (_) {
      response.statusCode = HttpStatus.internalServerError;
    } finally {
      await response.close();
    }
  }

  static ContentType _contentType(String path) {
    return switch (path.split('.').last) {
      'js' || 'mjs' => ContentType('text', 'javascript', charset: 'utf-8'),
      'css' => ContentType('text', 'css', charset: 'utf-8'),
      'html' => ContentType('text', 'html', charset: 'utf-8'),
      'json' => ContentType('application', 'json', charset: 'utf-8'),
      'svg' => ContentType('image', 'svg+xml'),
      'png' => ContentType('image', 'png'),
      'jpg' || 'jpeg' => ContentType('image', 'jpeg'),
      'webp' => ContentType('image', 'webp'),
      'gif' => ContentType('image', 'gif'),
      'woff2' => ContentType('font', 'woff2'),
      'woff' => ContentType('font', 'woff'),
      'ttf' => ContentType('font', 'ttf'),
      'wasm' => ContentType('application', 'wasm'),
      _ => ContentType.binary,
    };
  }
}

/// Process-wide server; a handful of sockets, static files, one panel at a time.
final miniAppBundleServer = MiniAppBundleServer();
