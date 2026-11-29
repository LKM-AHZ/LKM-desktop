import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/notification_api.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.responder);

  final Future<ResponseBody> Function(RequestOptions request) responder;
  final requests = <RequestOptions>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions request,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(request);
    return responder(request);
  }
}

ResponseBody _envelope(Object? data, {int code = 0}) {
  return ResponseBody.fromString(
    jsonEncode({
      'code': code,
      'message': code == 0 ? 'ok' : 'boom',
      'data': data,
    }),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

NotificationApi _api(_Adapter adapter) {
  return NotificationApi(
    ApiClient(
      serverUrl: 'https://example.test',
      dio: Dio()..httpClientAdapter = adapter,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('preferences unwrap the envelope and default a missing switch to on',
      () async {
    final adapter = _Adapter(
      (_) async => _envelope({
        'items': [
          {'type': 'content_liked', 'enabled': false},
          {'type': 'call_invited'},
        ],
      }),
    );
    final items = await _api(adapter).preferences();
    expect(items.map((item) => item.type), ['content_liked', 'call_invited']);
    expect(items.first.enabled, isFalse);
    expect(items.last.enabled, isTrue);
    expect(adapter.requests.single.path, '/notification/me/preferences');
  });

  test('setPreferences PUTs the full switch set', () async {
    final adapter = _Adapter(
      (_) async => _envelope({
        'items': [
          {'type': 'content_liked', 'enabled': false},
        ],
      }),
    );
    final items = await _api(
      adapter,
    ).setPreferences({'content_liked': false});
    expect(items.single.enabled, isFalse);
    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/notification/me/preferences');
    expect(request.data, {
      'items': [
        {'type': 'content_liked', 'enabled': false},
      ],
    });
  });

  test('deleteToken sends the token as a query parameter', () async {
    final adapter = _Adapter((_) async => _envelope({'updated': 1}));
    final updated = await _api(adapter).deleteToken('push-token');
    expect(updated, 1);
    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/notification/me/tokens');
    expect(request.queryParameters, {'token': 'push-token'});
  });
}
