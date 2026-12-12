import 'dart:convert';

/// A control frame from Tinode (`{ctrl: …}`).
class TinodeCtrl {
  const TinodeCtrl({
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

  factory TinodeCtrl.fromJson(Map<String, dynamic> json) => TinodeCtrl(
    code: switch (json['code']) {
      final int code => code,
      final num code => code.toInt(),
      _ => 500,
    },
    text: '${json['text'] ?? ''}',
    topic: json['topic'] as String?,
    params: switch (json['params']) {
      final Map params => Map<String, dynamic>.from(params),
      _ => const {},
    },
  );
}

/// A `{data: …}` frame — one chat message.
class TinodeMessage {
  const TinodeMessage({
    required this.topic,
    required this.from,
    required this.seq,
    required this.ts,
    required this.content,
    this.id,
  });

  final String topic;
  final String from;
  final int seq;
  final DateTime? ts;
  final Map<String, dynamic> content;

  /// Server-generated message id (`mid`), when the server supplies one.
  final String? id;

  factory TinodeMessage.fromJson(String topic, Map<String, dynamic> json) {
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
    return TinodeMessage(
      topic: topic,
      from: '${json['from'] ?? ''}',
      seq: switch (json['seq']) {
        final int seq => seq,
        final num seq => seq.toInt(),
        _ => 0,
      },
      ts: DateTime.tryParse('${json['ts'] ?? ''}'),
      content: content,
      id: json['mid'] as String?,
    );
  }
}

/// A topic the user is subscribed to (from `get {what: "sub"}` on `me`).
class TinodeTopic {
  const TinodeTopic({
    required this.id,
    required this.name,
    required this.owner,
    required this.isChannel,
  });

  final String id;
  final String? name;
  final String? owner;
  final bool isChannel;

  /// `grp…` topics are groups, `p2p…` are direct chats, `chn…` are channels.
  bool get isDirect => id.startsWith('p2p');
  bool get isGroup => id.startsWith('grp');

  factory TinodeTopic.fromJson(Map<String, dynamic> json) {
    final id = '${json['topic'] ?? ''}';
    // `public.fn` is the human-readable name set at creation time.
    final public = json['public'];
    final fn = public is Map ? public['fn'] as String? : null;
    return TinodeTopic(
      id: id,
      name: fn,
      owner: json['owner'] as String?,
      isChannel: id.startsWith('chn'),
    );
  }
}

class TinodeException implements Exception {
  const TinodeException(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => 'TinodeException($code): $message';
}

/// An unsolicited server frame (new message, subscription update, presence).
class TinodeEvent {
  const TinodeEvent(this.kind, this.payload);

  /// `data`, `meta`, `pres`, `recv` or `read`.
  final String kind;
  final Map<String, dynamic> payload;
}


/// Compatibility names for the existing UI packet mapper.
typedef ChatEvent = TinodeEvent;
typedef ChatMessage = TinodeMessage;
