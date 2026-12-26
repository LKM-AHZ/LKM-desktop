import 'chat_transport_models.dart';

export 'chat_transport_models.dart';

/// PG-authoritative chat operations with a realtime notification channel.
abstract interface class ChatTransport {
  String? get userId;
  bool get isConnected;
  Stream<ChatEvent> get events;
  Future<String> connect(String accessToken);
  Future<ChatCommandResult> subscribe(
    String topic, {
    bool create = false,
    Map<String, dynamic>? public,
    Map<String, dynamic>? private,
    int historyLimit = 0,
    bool presence = false,
  });
  Future<ChatMessage> send(String topic, Map<String, dynamic> content);
  Future<List<ChatMessage>> history(
    String topic, {
    int limit = 100,
    int? before,
    int? since,
  });
  Future<Map<String, dynamic>?> meta(String topic, String what);
  Future<List<Map<String, dynamic>>> subscribers(String topic);
  Future<ChatCommandResult> setDesc(
    String topic, {
    Map<String, dynamic>? public,
    Map<String, dynamic>? private,
    List<String>? tags,
  });
  Future<ChatCommandResult> addSubscriber(
    String topic,
    String userId, {
    String mode = 'JRWPAS',
  });
  Future<ChatCommandResult> removeSubscriber(String topic, String userId);
  Future<ChatCommandResult> deleteTopic(String topic, {bool hard = false});
  Future<ChatCommandResult> leave(String topic);
  void markRead(String topic, int seq);
  void typing(String topic);
  Future<ChatMessage?> message(String messageId);
  Future<void> recall(String messageId);
  void startRealtime();
  bool ownsSession(String session);
  void acknowledge(String room, int seq, String session);
  void retryFromDurable(String room, String session);
  Future<void> close();
}
