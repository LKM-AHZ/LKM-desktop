import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/chat/backend/chat_support_api.dart';
import 'package:island/core/api/api_client.dart';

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
    jsonEncode({'code': code, 'message': code == 0 ? 'ok' : 'boom', 'data': data}),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

ProviderContainer _container(_Adapter adapter) {
  final container = ProviderContainer(
    overrides: [
      chatSupportApiProvider.overrideWithValue(
        ChatSupportApi(
          ApiClient(
            serverUrl: 'https://example.test',
            dio: Dio()..httpClientAdapter = adapter,
          ),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Map<String, dynamic> _account(String id) => {
  'id': id,
  'name': id,
  'nick': id,
  'language': 'en',
  'is_superuser': false,
  'automated_id': null,
  'created_at': '2026-01-01T00:00:00Z',
  'updated_at': '2026-01-01T00:00:00Z',
  'activated_at': null,
  'deleted_at': null,
};

void main() {
  test('search goes straight to the LKM chat user search', () async {
    final adapter = _Adapter((_) async => _envelope([_account('alice')]));
    final container = _container(adapter);

    final accounts = await container.read(
      searchAccountsProvider(query: 'ali').future,
    );

    expect(accounts.single.name, 'alice');
    expect(adapter.requests.map((r) => r.path), ['/chat/users/search']);
  });

  test('a failed search does not fall back to the legacy directory',
      () async {
    final adapter = _Adapter((_) async => _envelope(null, code: 50000));
    final container = _container(adapter);

    await expectLater(
      container.read(searchAccountsProvider(query: 'ali').future),
      throwsA(isA<ApiException>()),
    );
    expect(
      adapter.requests.map((r) => r.path),
      isNot(contains('/stargate/accounts/search')),
    );
  });
}
