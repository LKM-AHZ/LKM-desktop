/// Provider overrides that make the real chat widgets renderable offline.
///
/// The preview entry (`chat_preview.dart`) and the screenshot test both build
/// their scope from here, so what the preview shows is exactly what the test
/// captures. Nothing here talks to the network: the chat API answers with an
/// empty JSON array, the realtime channel is an inert stream, and every
/// room-scoped notifier is replaced by a fake that serves [chat_preview_data].
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/accounts/widgets/account/friends_overview.dart';
import 'package:island/chat/backend/chat_api.dart';
import 'package:island/chat/backend/chat_realtime.dart';
import 'package:island/chat/pods/messages_notifier.dart';
import 'package:island/chat/pods/chat_account_status.dart';
import 'package:island/chat/pods/chat_online_count.dart';
import 'package:island/chat/pods/chat_room.dart';
import 'package:island/chat/pods/chat_room_state.dart';
import 'package:island/chat/pods/chat_subscribe.dart';
import 'package:island/chat/pods/chat_summary.dart';
import 'package:island/chat/transport/chat_provider.dart';
import 'package:island/chat/transport/chat_transport.dart';
import 'package:island/chat/widgets/chat_groups_manager.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/database.dart';
import 'package:island/core/network.dart';
import 'package:island/data/database.dart';
import 'package:island/data/message.dart';
import 'package:island/debug/chat_preview_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Answers every request with an empty JSON array.
///
/// The chat pages reach for the API while they build, and a real client would
/// leave dio's retry timers pending past teardown. An empty list is also the
/// shape the invites and call-participant readers expect.
class ChatPreviewEmptyAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(const <dynamic>[]),
      200,
      headers: {
        Headers.contentTypeHeader: const ['application/json'],
      },
    );
  }
}

/// A signed-in chat identity with no socket behind it.
///
/// The chat identity is resolved from the client only, so every chat surface
/// needs one; the rest of the transport is never reached by the preview.
class ChatPreviewTransport implements ChatTransport {
  @override
  String? get userId => kPreviewSelfId;

  @override
  bool get isConnected => true;

  @override
  Stream<ChatEvent> get events => const Stream<ChatEvent>.empty();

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

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

/// An open-looking realtime channel that never delivers a frame.
class ChatPreviewRealtimeService extends SolarWebSocketService {
  ChatPreviewRealtimeService()
    : super(uri: () => Uri(), token: () async => null);

  final _packets = StreamController<WebSocketPacket>.broadcast();
  final _statuses = StreamController<WebSocketState>.broadcast();

  @override
  Stream<WebSocketPacket> get dataStream => _packets.stream;

  @override
  Stream<WebSocketState> get statusStream => _statuses.stream;

  @override
  bool get isConnected => true;

  @override
  Future<void> connect() async {}

  @override
  void manualReconnect() {}

  @override
  bool sendMessage(String message) => true;

  @override
  void close() {
    unawaited(_packets.close());
    unawaited(_statuses.close());
  }
}

class _PreviewRoomNotifier extends ChatRoomNotifier {
  @override
  Future<SnChatRoom?> build(String? identifier) async {
    if (identifier == null) return null;
    for (final room in chatPreviewRooms) {
      if (room.id == identifier) return room;
    }
    return null;
  }
}

class _PreviewIdentityNotifier extends ChatRoomIdentityNotifier {
  @override
  Future<SnChatMember?> build(String? identifier) async {
    if (identifier == null) return null;
    return chatPreviewSelfMember;
  }
}

class _PreviewOnlineCountNotifier extends ChatOnlineCountNotifier {
  @override
  Future<SnChatOnlineStatus> build(String chatroomId) async =>
      chatPreviewOnlineStatus;
}

/// Serves the fixture timeline and keeps every pagination / jump entry point a
/// no-op, so the room's own auto-fill and scroll listeners stay quiet.
class _PreviewMessagesNotifier extends MessagesNotifier {
  @override
  FutureOr<List<LocalChatMessage>> build(String roomId) =>
      chatPreviewMessages;

  @override
  E2eeRecoveryState get e2eeRecoveryState => E2eeRecoveryState.idle;

  @override
  bool get isLoadingMore => false;

  @override
  Future<void> initialize({bool forceRemoteRefresh = false}) async {}

  @override
  Future<void> loadInitial({bool forceRemoteRefresh = true}) async {}

  @override
  Future<void> loadMore({int? offset}) async {}

  @override
  Future<void> loadMoreBeforeOldest() async {}

  @override
  Future<MessageLoadGap?> compactForOlderScroll({
    int retainedMessagesPerSection = 100,
  }) async => null;

  @override
  Future<List<SnChatMessagePin>> fetchPinnedMessages({
    bool includeExpired = false,
  }) async => const [];

  @override
  bool isMessagePinned(String messageId) => false;

  @override
  Future<LocalChatMessage?> fetchMessageById(String messageId) async {
    for (final message in chatPreviewMessages) {
      if (message.id == messageId) return message;
    }
    return null;
  }

  @override
  Future<bool> jumpToMessage(String messageId) async => true;

  @override
  Future<MessageLoadGap?> loadMessagesBetween(
    MessageLoadGap gap, {
    bool fromOlderSide = false,
  }) async => null;

  @override
  Future<bool> hasMessagesBetween(
    String newerMessageId,
    String olderMessageId,
  ) async => false;

  @override
  Future<void> retryMessage(String pendingMessageId) async {}

  @override
  Future<void> deleteMessage(String messageId) async {}

  @override
  Future<void> pinMessage(String messageId, {DateTime? expiresAt}) async {}

  @override
  Future<void> unpinMessage(String messageId) async {}
}

class _PreviewJoinedRooms extends ChatRoomJoinedNotifier {
  @override
  Stream<List<SnChatRoom>> build() => Stream.value(chatPreviewRooms);
}

class _PreviewSummaries extends ChatSummary {
  @override
  Future<Map<String, SnChatSummary>> build() async => chatPreviewSummaries;
}

class _PreviewUnreadCount extends ChatUnreadCountNotifier {
  @override
  Future<int> build() async {
    var total = 0;
    for (final summary in chatPreviewSummaries.values) {
      total += summary.unreadCount;
    }
    return total;
  }
}

/// Returns null without starting the real notifier's 75-second poll.
class _PreviewAccountStatus extends ChatAccountStatus {
  @override
  Future<SnChatAccountStatus?> build() async => null;
}

/// An unsubscribed room: no websocket frames, no typing/refresh timers.
class _PreviewSubscribe extends ChatSubscribeNotifier {
  @override
  List<ChatActivityStatus> build(String roomId) => const [];

  @override
  void sendReadReceipt() {}

  @override
  void sendTypingStatus() {}

  @override
  void sendUploadingStatus(double progress, {bool force = false}) {}
}

class _PreviewGlobalSync extends ChatGlobalSyncNotifier {
  @override
  Future<void> build() async {}

  @override
  Future<void> syncAllMessages({bool force = false}) async {}
}

class _PreviewUserInfo extends UserInfoNotifier {
  @override
  Future<SnAccount?> build() async => chatPreviewSelf;
}

/// The overrides every chat preview surface needs.
///
/// [database] must be a disposable in-memory store (`AppDatabase.web()`) and
/// [realtime] an inert [ChatPreviewRealtimeService]; the caller owns both so a
/// test can close them in its own teardown.
///
/// The return type is left inferred on purpose: `Override` is not re-exported
/// by `hooks_riverpod`, and the inferred `List<Override>` is what
/// `ProviderScope.overrides` / `ProviderContainer.overrides` ask for.
// ignore: strict_top_level_inference
chatPreviewOverrides({
  required SharedPreferences preferences,
  required AppDatabase database,
  required Dio chatApi,
  required SolarWebSocketService realtime,
}) {
  return [
    sharedPreferencesProvider.overrideWithValue(preferences),
    databaseProvider.overrideWithValue(database),
    tokenProvider.overrideWithValue(null),
    chatApiProvider.overrideWithValue(chatApi),
    chatRealtimeProvider.overrideWithValue(realtime),
    chatClientProvider.overrideWith((ref) async => ChatPreviewTransport()),
    lkmMeProvider.overrideWith((ref) async => null),
    userInfoProvider.overrideWith(_PreviewUserInfo.new),
    chatGroupsProvider.overrideWith((ref) async => const <SnChatGroup>[]),
    friendsOverviewProvider.overrideWith((ref) async => chatPreviewFriends),
    friendsOverviewExpandedProvider.overrideWith(
      (ref) async => chatPreviewFriends,
    ),
    chatRoomJoinedProvider.overrideWith(_PreviewJoinedRooms.new),
    chatSummaryProvider.overrideWith(_PreviewSummaries.new),
    chatUnreadCountProvider.overrideWith(_PreviewUnreadCount.new),
    chatAccountStatusProvider.overrideWith(_PreviewAccountStatus.new),
    chatGlobalSyncProvider.overrideWith(_PreviewGlobalSync.new),
    chatRoomProvider(
      kPreviewRoomId,
    ).overrideWith(_PreviewRoomNotifier.new),
    chatRoomIdentityProvider(
      kPreviewRoomId,
    ).overrideWith(_PreviewIdentityNotifier.new),
    messagesProvider(
      kPreviewRoomId,
    ).overrideWith(_PreviewMessagesNotifier.new),
    chatOnlineCountProvider(
      kPreviewRoomId,
    ).overrideWith(_PreviewOnlineCountNotifier.new),
    chatSubscribeProvider(
      kPreviewRoomId,
    ).overrideWith(_PreviewSubscribe.new),
  ];
}
