import 'dart:convert';

/// A control frame from the chat transport.
class ChatCommandResult {
  const ChatCommandResult({
    required this.code,
    required this.text,
    this.topic,
    this.params = const {},
  });

  final int code;
  final String text;
  final String? topic;
  final Map<String, dynamic> params;

  bool get ok => code < 300 && code != 204;


}

/// A `{data: …}` frame — one chat message.
class ChatMessage {
  const ChatMessage({
    required this.topic,
    required this.from,
    required this.seq,
    required this.ts,
    required this.content,
    required this.id,
  });

  final String topic;
  final String from;
  final int seq;
  final DateTime? ts;
  final Map<String, dynamic> content;

  /// Server-generated message id (`mid`), when the server supplies one.
  final String id;

  factory ChatMessage.fromJson(String topic, Map<String, dynamic> json) {
    final raw = json['content'];
    Map<String, dynamic> content;
    if (raw is Map) {
      content = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        content = decoded is Map
            ? Map<String, dynamic>.from(decoded)
            : {'txt': raw};
      } catch (_) {
        content = {'txt': raw};
      }
    } else {
      content = const {};
    }
    return ChatMessage(
      topic: topic,
      from: '${json['from'] ?? ''}',
      seq: switch (json['seq']) {
        final int seq => seq,
        final num seq => seq.toInt(),
        _ => 0,
      },
      ts: DateTime.tryParse('${json['ts'] ?? ''}'),
      content: content,
      id: json['mid'] as String,
    );
  }
}

class ChatTransportException implements Exception {
  const ChatTransportException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => 'ChatTransportException($code): $message';
}

/// An unsolicited server frame (new message, subscription update, presence).
class ChatEvent {
  const ChatEvent(this.kind, this.payload);

  /// `data`, `meta`, `pres`, `recv` or `read`.
  final String kind;
  final Map<String, dynamic> payload;
}


