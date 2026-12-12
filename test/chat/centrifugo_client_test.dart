import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/chat/centrifugo/centrifugo_client.dart';
import 'package:island/core/api/api_client.dart';

void main() {
  test('REST history preserves opaque ids, sequence and ciphertext', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      expect(request.path, '/chat/rooms/grp/messages');
      expect(request.queryParameters['after_seq'], 6);
      handler.resolve(Response(requestOptions: request, statusCode: 200, data: [
        {'id': 'old:7', 'room_id': 'grp', 'sender_id': 'usrA', 'seq': 7,
          'created_at': '2026-01-01T00:00:00Z', 'deleted_at': null,
          'payload': {'txt': 'cipher', 'x_meta': {'e2ee_ciphertext': 'AA+/=='}}},
      ]));
    }));
    final client = CentrifugoClient(endpoint: Uri.parse('wss://example/connection/websocket'),
      api: ApiClient(serverUrl: 'https://example', dio: dio));
    addTearDown(client.close);
    final messages = await client.history('grp', since: 7);
    expect(messages.single.id, 'old:7');
    expect(messages.single.content['x_meta']['e2ee_ciphertext'], 'AA+/==');
  });

  test('a recalled history row becomes the existing deletion event shape', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      handler.resolve(Response(requestOptions: request, statusCode: 200, data: [
        {'id': 'grp:1', 'room_id': 'grp', 'sender_id': 'usrA', 'seq': 1,
          'created_at': '2026-01-01T00:00:00Z',
          'deleted_at': '2026-01-02T00:00:00Z', 'payload': {}},
      ]));
    }));
    final client = CentrifugoClient(endpoint: Uri(), api: ApiClient(serverUrl: 'https://example', dio: dio));
    addTearDown(client.close);
    final rows = await client.history('grp');
    expect(rows.single.content['x_type'], 'messages.delete');
    expect(rows.single.content['x_meta']['message_id'], 'grp:1');
  });
}
