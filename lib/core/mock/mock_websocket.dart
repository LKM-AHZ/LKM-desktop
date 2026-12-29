import 'dart:async';
import 'dart:convert';

import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A WebSocket channel that never touches the network.
///
/// The mock layer only intercepts Dio, so both realtime clients
/// (`LkmWsClient` and the SDK's `NetworkWebSocketService`) would still dial the
/// real gateway. A refused dial surfaces as an **unhandled** exception: both
/// clients only guard the synchronous `connect()` call, while the socket error
/// arrives later on `channel.stream` / `channel.ready`. Substituting this
/// channel keeps those clients on their happy path.
///
/// It reports itself as ready and stays open, so connection indicators show
/// "connected" and no reconnect storm runs. Frames can be injected with
/// [MockWebSocketChannel.emit] to exercise push-driven UI.
class MockWebSocketChannel extends StreamChannelMixin
    implements WebSocketChannel {
  MockWebSocketChannel();

  final StreamController<dynamic> _incoming = StreamController<dynamic>();
  final _MockSink _sink = _MockSink();
  bool _closed = false;

  @override
  Stream<dynamic> get stream => _incoming.stream;

  @override
  WebSocketSink get sink => _sink;

  @override
  Future<void> get ready => Future<void>.value();

  @override
  String? get protocol => null;

  @override
  int? get closeCode => _closed ? 1000 : null;

  @override
  String? get closeReason => _closed ? 'mock closed' : null;

  /// Pushes a frame to listeners, as if the server had sent it.
  ///
  /// Pass a `Map` or `List` and it is JSON-encoded first, matching what a real
  /// gateway frame arrives as.
  void emit(Object? frame) {
    if (_closed || _incoming.isClosed) return;
    _incoming.add(frame is String ? frame : jsonEncode(frame));
  }

  /// Closes the channel, firing `onDone` on listeners.
  ///
  /// Used to exercise reconnect paths; a normal mock run never calls this.
  Future<void> shutdown() async {
    if (_closed) return;
    _closed = true;
    await _incoming.close();
  }
}

/// Sink half of [MockWebSocketChannel]: accepts frames and discards them.
///
/// Sent frames are kept in [sent] so a test can assert what the client tried
/// to send (heartbeat `pong`, token `refresh`) without a server.
class _MockSink implements WebSocketSink {
  final StreamController<dynamic> _controller = StreamController<dynamic>();
  final List<dynamic> sent = <dynamic>[];

  @override
  void add(dynamic data) {
    sent.add(data);
    if (!_controller.isClosed) _controller.add(data);
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    if (!_controller.isClosed) _controller.addError(error, stackTrace);
  }

  @override
  Future<void> addStream(Stream<dynamic> stream) => stream.forEach(add);

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    if (!_controller.isClosed) await _controller.close();
  }

  @override
  Future<void> get done => _controller.done;
}
