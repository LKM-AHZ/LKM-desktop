import 'chat_transport_models.dart';

export 'chat_transport_models.dart';

/// The transport seam keeps existing packet shapes and UI consumers stable.
abstract interface class ChatTransport {
  String? get userId;
  bool get isConnected;
  Stream<ChatEvent> get events;
  Future<String> connect(String accessToken);
  Future<TinodeCtrl> subscribe(String topic, {
    bool create = false, Map<String, dynamic>? public,
    Map<String, dynamic>? private, int historyLimit = 0, bool presence = false,
  });
  Future<ChatMessage> send(String topic, Map<String, dynamic> content);
  Future<List<ChatMessage>> history(String topic, {int limit = 100, int? before, int? since});
  Future<Map<String, dynamic>?> meta(String topic, String what);
  Future<List<Map<String, dynamic>>> subscribers(String topic);
  Future<TinodeCtrl> setDesc(String topic, {Map<String, dynamic>? public,
    Map<String, dynamic>? private, List<String>? tags});
  Future<TinodeCtrl> addSubscriber(String topic, String userId, {String mode = 'JRWPAS'});
  Future<TinodeCtrl> removeSubscriber(String topic, String userId);
  Future<TinodeCtrl> deleteTopic(String topic, {bool hard = false});
  Future<TinodeCtrl> deleteMessage(String topic, int seq);
  Future<TinodeCtrl> leave(String topic);
  Future<List<TinodeTopic>> subscriptions();
  void markRead(String topic, int seq);
  void typing(String topic);
  Future<void> close();
}
