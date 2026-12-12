import 'dart:async';
import 'dart:convert';

import 'package:centrifuge/centrifuge.dart' as cf;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:island/chat/centrifugo/centrifugo_client.dart';
import 'package:island/core/api/api_client.dart';

class _Sub extends Fake implements cf.Subscription {
  _Sub(this.channel);
  @override
  final String channel;
  @override
  Stream<cf.PublicationEvent> get publication => const Stream.empty();
  @override
  Stream<cf.SubscribedEvent> get subscribed => const Stream.empty();
  @override
  Future<cf.PresenceResult> presence() async => cf.PresenceResult({});
  @override
  Stream<cf.JoinEvent> get join => const Stream.empty();
  @override
  Stream<cf.LeaveEvent> get leave => const Stream.empty();
  @override
  Future<void> subscribe() async {}
  @override
  Future<void> ready() async {}
}

class _SDK extends Fake implements cf.Client {
  final online = StreamController<cf.ConnectedEvent>.broadcast();
  final publications = StreamController<cf.ServerPublicationEvent>.broadcast();
  late cf.ClientConfig config;
  @override
  cf.State state = cf.State.disconnected;
  @override
  Stream<cf.ConnectingEvent> get connecting => const Stream.empty();
  @override
  Stream<cf.ConnectedEvent> get connected => online.stream;
  @override
  Stream<cf.DisconnectedEvent> get disconnected => const Stream.empty();
  @override
  Stream<cf.ServerPublicationEvent> get publication => publications.stream;
  @override
  Future<void> connect() async {
    await config.getToken!(cf.ConnectionTokenEvent());
    state = cf.State.connected;
    online.add(cf.ConnectedEvent('connection', 'v6', []));
  }
  @override
  Future<void> ready() async {}
  @override
  cf.Subscription newSubscription(String channel, [cf.SubscriptionConfig? config]) => _Sub(channel);
  @override
  Future<void> removeSubscription(cf.Subscription sub) async {}
  @override
  Future<void> close() async {
    await online.close();
    await publications.close();
  }
}

class _Wakeup extends Fake implements cf.ServerPublicationEvent {
  @override
  List<int> get data => utf8.encode(jsonEncode({'event': 'room_changed', 'room_id': 'grp'}));
}

void main() {
  test('out-of-order duplicate wakeups catch up by PG sequence once', () async {
    SharedPreferences.setMockInitialValues({});
    final sdk = _SDK();
    final dio = Dio();
    var high = 2;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      Object data;
      switch (request.path) {
        case '/auth/centrifugo/connect-token':
          data = {'token': 'connect', 'account_id': 'usrMe'};
        case '/chat/rooms':
          data = [{'topic': 'grp', 'seq': high}];
        case '/chat/sync':
          final cursor = (request.data as Map)['cursors']['grp'] as int;
          data = {'grp': {'messages': [
            for (var seq = cursor + 1; seq <= high; seq++)
              {'id': 'id-$seq', 'room_id': 'grp', 'sender_id': 'usrA', 'seq': seq,
                'created_at': '2026-01-01T00:00:00Z', 'payload': {'txt': '$seq'}},
          ], 'has_more': false, 'cursor': high}};
        default:
          data = {'token': 'subscription'};
      }
      handler.resolve(Response(requestOptions: request, statusCode: 200, data: data));
    }));
    final client = CentrifugoClient(endpoint: Uri.parse('wss://example/connection/websocket'),
      api: ApiClient(serverUrl: 'https://example', dio: dio), deviceId: () async => 'install',
      createClient: (_, config) { sdk.config = config; return sdk; });
    final events = <int>[];
    final first = Completer<void>();
    final second = Completer<void>();
    final listener = client.events.listen((event) {
      if (event.kind != 'data') return;
      events.add(event.payload['seq'] as int);
      client.acknowledge('grp', event.payload['seq'] as int, event.payload['transport_session'] as String);
      if (events.length == 2 && !first.isCompleted) first.complete();
      if (events.length == 4 && !second.isCompleted) second.complete();
    });
    addTearDown(client.close);
    addTearDown(listener.cancel);
    await client.connect('access');
    client.startRealtime();
    await first.future.timeout(const Duration(seconds: 2));
    high = 4;
    sdk.publications.add(_Wakeup());
    sdk.publications.add(_Wakeup());
    await second.future.timeout(const Duration(seconds: 2));
    expect(events, [1, 2, 3, 4]);
  });
}
