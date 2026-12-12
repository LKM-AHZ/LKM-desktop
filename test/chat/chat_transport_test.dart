import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/chat/backend/chat_backend.dart';
import 'package:island/chat/tinode/tinode_provider.dart';
import 'package:island/chat/transport/chat_transport.dart';

class _Transport extends Fake implements ChatTransport {
  final controller = StreamController<ChatEvent>.broadcast();
  @override
  String get userId => 'usrMe';
  @override
  bool get isConnected => true;
  @override
  Stream<ChatEvent> get events => controller.stream;
  @override
  Future<Map<String, dynamic>?> meta(String room, String what) async => {
    'sub': [{'topic': 'grpStable', 'seq': 2, 'read': 1, 'public': {'fn': 'Room'}}],
  };
  @override
  Future<List<ChatMessage>> history(String room, {int limit = 100, int? before, int? since}) async => [
    ChatMessage(topic: room, from: 'usrPeer', seq: 2,
      id: 'opaque-server-id', ts: DateTime.utc(2026), content: {'txt': 'hello'}),
  ];
  @override
  Future<void> close() => controller.close();
}

void main() {
  test('ChatBackend consumes the transport contract without a Tinode socket', () async {
    final transport = _Transport();
    final container = ProviderContainer(overrides: [
      tinodeClientProvider.overrideWith((ref) async => transport),
    ]);
    addTearDown(container.dispose);
    addTearDown(transport.close);
    await container.read(tinodeClientProvider.future);
    final backend = container.read(chatBackendProvider);
    final rooms = await backend.rooms();
    expect(rooms.single['id'], 'grpStable');
    expect(backend.unreadOf('grpStable'), 1);
    final page = await backend.fetchMessages('grpStable', offset: 0, take: 10);
    expect(page.messages.single.id, 'opaque-server-id');
    expect(page.messages.single.content, 'hello');
  });
}
