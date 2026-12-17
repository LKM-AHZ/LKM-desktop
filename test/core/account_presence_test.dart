import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/services/account_presence.dart';

class _Client implements ApiClient {
  final requests = <Map<String, dynamic>>[];
  @override
  Future<Object?> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    requests.add(Map<String, dynamic>.from(body! as Map));
    return {};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session implements ApiSession {
  _Session(this.client);
  @override
  final _Client client;
  @override
  bool isSignedIn = true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('reports idle, input, background and stops on disposal', (
    tester,
  ) async {
    final client = _Client();
    final session = _Session(client);
    var now = DateTime(2026, 12, 17);
    final reporter = AccountPresenceReporter(
      session,
      deviceId: () async => 'test-device',
      deviceName: () async => 'Test PC',
      clock: () => now,
    );
    await tester.pump();
    expect(client.requests.last['device_id'], 'test-device');
    expect(client.requests.last['is_idle'], false);
    now = now.add(const Duration(minutes: 6));
    await tester.pump(const Duration(seconds: 30));
    expect(client.requests.last['is_idle'], true);
    await tester.sendEventToBinding(const PointerHoverEvent());
    await tester.pump(const Duration(seconds: 30));
    expect(client.requests.last['is_idle'], false);
    reporter.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(client.requests.last['is_idle'], true);
    reporter.dispose();
    final count = client.requests.length;
    await tester.pump(const Duration(minutes: 2));
    expect(client.requests.length, count);
  });

  testWidgets('does not send a heartbeat after signing out', (tester) async {
    final client = _Client();
    final session = _Session(client)..isSignedIn = false;
    final reporter = AccountPresenceReporter(
      session,
      deviceId: () async => 'test-device',
      deviceName: () async => 'Test PC',
    );
    await tester.pump(const Duration(seconds: 30));
    expect(client.requests, isEmpty);
    reporter.dispose();
  });
}
