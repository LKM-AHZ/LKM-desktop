import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/lkm_ws.dart';
import 'package:island/core/mock/mock_config.dart';
import 'package:island/core/mock/mock_websocket.dart';

void main() {
  group('MockWebSocketChannel', () {
    test('is ready without dialing', () async {
      final channel = MockWebSocketChannel();
      // A real channel's `ready` completes with an error when the gateway
      // refuses the connection, which is what crashed the mock run.
      await expectLater(channel.ready, completes);
      expect(channel.closeCode, isNull);
    });

    test('delivers injected frames to listeners', () async {
      final channel = MockWebSocketChannel();
      final frames = <dynamic>[];
      channel.stream.listen(frames.add);

      channel.emit({'event': 'notification_created', 'version': 1});
      channel.emit('raw-string');
      await Future<void>.delayed(Duration.zero);

      expect(frames.length, 2);
      expect(jsonDecode(frames.first as String)['event'], 'notification_created');
      expect(frames.last, 'raw-string');
    });

    test('records what the client sent', () async {
      final channel = MockWebSocketChannel();
      channel.sink.add(jsonEncode({'type': 'pong'}));
      await Future<void>.delayed(Duration.zero);

      final sent = (channel.sink as dynamic).sent as List<dynamic>;
      expect(sent.length, 1);
      expect(jsonDecode(sent.first as String)['type'], 'pong');
    });
  });

  group('LkmWsClient over the mock channel', () {
    test('connects and reports connected without a server', () async {
      final channel = MockWebSocketChannel();
      final client = LkmWsClient(
        serverUrl: 'http://127.0.0.1:8000',
        tokenProvider: () => buildMockJwt(subject: kMockUserId),
        connect: (_) => channel,
      );

      final statuses = <LkmWsStatus>[];
      client.statusChanges.listen(statuses.add);
      client.connect();
      await Future<void>.delayed(Duration.zero);

      expect(client.isConnected, isTrue);
      expect(statuses, contains(LkmWsStatus.connected));
      await client.close();
    });

    test('routes injected frames into the event stream', () async {
      final channel = MockWebSocketChannel();
      final client = LkmWsClient(
        serverUrl: 'http://127.0.0.1:8000',
        tokenProvider: () => buildMockJwt(subject: kMockUserId),
        connect: (_) => channel,
      );

      final events = <LkmWsEvent>[];
      client.events.listen(events.add);
      client.connect();
      await Future<void>.delayed(Duration.zero);

      channel.emit({
        'event': 'notification_created',
        'event_id': 'e1',
        'version': 3,
        'payload': {'title': 'hi'},
      });
      await Future<void>.delayed(Duration.zero);

      expect(events.length, 1);
      expect(events.first.event, 'notification_created');
      expect(events.first.eventId, 'e1');
      expect(events.first.version, 3);
      await client.close();
    });
  });
}
