import 'package:flutter_test/flutter_test.dart';
import 'package:island/chat/transport/chat_transport.dart';

/// Minimal [ChatTransport] stand-in for tests that only need a signed-in chat
/// identity (or a non-null client) without a live socket.
///
/// The PG-backed chat resolves the signed-in identity from the client only, so
/// any test that exercises summary/unread/invite paths has to override
/// `chatClientProvider` — reading it otherwise builds a real Centrifugo client.
/// Members that are not overridden throw through [Fake], so a test that starts
/// touching the transport surface should use its own fake instead.
class FakeChatTransport extends Fake implements ChatTransport {
  FakeChatTransport({this.userId = 'account-1'});

  @override
  final String? userId;

  @override
  bool get isConnected => true;

  @override
  Stream<ChatEvent> get events => const Stream<ChatEvent>.empty();

  // The realtime service attaches to whatever client the provider hands it, so
  // the no-op side of the contract has to exist or the widget tree dies while
  // the chat list builds.
  @override
  void startRealtime() {}

  @override
  void markRead(String topic, int seq) {}

  @override
  void typing(String topic) {}

  @override
  bool ownsSession(String session) => false;

  @override
  void acknowledge(String room, int seq, String session) {}

  @override
  void retryFromDurable(String room, String session) {}

  @override
  Future<void> close() async {}
}
