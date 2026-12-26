import 'package:island/core/api/file_upload_service.dart';
import 'dart:async';
import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/chat/data/message_cache.dart';
import 'package:island/chat/data/message_repository.dart';
import 'package:island/chat/e2ee/e2ee_message_service.dart';
import 'package:island/chat/send/message_send_session.dart';
import 'package:island/core/services/attachment_upload_manager.dart';
import 'package:island/chat/backend/chat_realtime.dart';
import 'package:island/chat/backend/chat_api.dart';
import 'package:island/core/server_compatibility.dart';
import 'package:island/data/message.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:uuid/uuid.dart';

/// Handles message sending, including uploads, encryption, and retries.
class MessageSender {
  final _logger = Logger('MessageSender');
  final String _roomId;
  final MessageRepository _repository;
  final PendingMessageCache _pendingCache;
  final E2eeMessageService? _e2eeService;
  final String? _fileEncryptKey;
  final Ref _ref;

  // Retry configuration
  MessageSender(
    this._ref,
    this._roomId,
    this._repository,
    this._pendingCache, {
    E2eeMessageService? e2eeService,
    String? fileEncryptKey,
  }) : _e2eeService = e2eeService,
       _fileEncryptKey = fileEncryptKey;

  /// Sends a text message with optional attachments.
  ///
  /// The returned session exposes the optimistic bubble, upload progress and
  /// the final result independently. Callers never pass callbacks through the
  /// upload/encryption pipeline.
  MessageSendSession sendTextMessage(MessageSendRequest request) {
    final events = _SendEvents();
    unawaited(_runSend(events, () => _sendTextMessage(request, events)));
    return events.session;
  }

  Future<SendResult> _sendTextMessage(
    MessageSendRequest request,
    _SendEvents events, {
    bool forceDirect = false,
  }) async {
    final clientMessageId = const Uuid().v4();
    _logger.info('[send:$clientMessageId] Starting message send');

    if (!forceDirect &&
        _shouldUseAttachmentPlaceholder(
          attachments: request.attachments,
          editingTo: request.editingTo,
          replyingTo: request.replyingTo,
          forwardingTo: request.forwardingTo,
          embeds: request.embeds,
          threadingTo: request.threadingTo,
        )) {
      return _sendWithAttachmentPlaceholder(request, events);
    }

    final isEditing = request.editingTo != null;
    LocalChatMessage? pending;

    try {
      if (!isEditing) {
        // Create pending message only for new messages; edits update an
        // existing row in place rather than inserting a new optimistic bubble.
        pending = _createPendingMessage(
          clientMessageId: clientMessageId,
          content: request.content,
          sender: request.sender,
          attachments: request.attachments,
          replyingTo: request.replyingTo,
          forwardingTo: request.forwardingTo,
          threadingTo: request.threadingTo,
        );

        // Add to pending cache
        _pendingCache.add(pending);
        events.pendingCreated(pending);
      }

      _logger.info(
        '[send:$clientMessageId] Uploading ${request.attachments.length} attachments',
      );

      // Upload attachments
      final cloudAttachments = await _uploadAttachments(
        attachments: request.attachments,
        pendingMessageId: pending?.id ?? request.editingTo!.id,
        events: events,
        trackInPendingCache: pending != null,
      );

      _logger.info('[send:$clientMessageId] Building payload');

      // Build payload
      final (:payload, :plaintextEnvelope) = await _buildPayload(
        clientMessageId: clientMessageId,
        content: request.content,
        attachmentIds: cloudAttachments.map((a) => a.id).toList(),
        attachments: cloudAttachments,
        isEditing: isEditing,
        replyingTo: request.replyingTo,
        forwardingTo: request.forwardingTo,
        threadingTo: request.threadingTo,
        embeds: request.embeds,
        membersMentioned: request.membersMentioned,
      );

      _logger.info('[send:$clientMessageId] Sending to server');

      // Send to server
      final remoteMessage = await _sendToServer(
        payload: payload,
        editingTo: request.editingTo,
      );

      _logger.info(
        '[send:$clientMessageId] Message sent successfully: ${remoteMessage.id}',
      );

      // Preserve plaintext for E2EE
      final withPlaintext = _e2eeService?.isE2eeRoom == true
          ? E2eeMessageService.preserveSenderPlaintext(
              remoteMessage,
              plaintextEnvelope: plaintextEnvelope,
            )
          : remoteMessage;

      final sent = LocalChatMessage.fromRemoteMessage(
        isEditing
            ? _buildEditedTargetMessage(request.editingTo!, withPlaintext)
            : withPlaintext,
        MessageStatus.sent,
      );
      final eventMessage = !isEditing
          ? null
          : LocalChatMessage.fromRemoteMessage(
              withPlaintext,
              MessageStatus.sent,
            );

      // Remove pending and save sent message
      if (pending != null) {
        _pendingCache.remove(pending.id);
      }
      await _repository.saveMessage(sent);
      // Some servers return the edit event with the target message's ID. The
      // target has just been persisted above, so writing that event as a
      // separate timeline record would overwrite the edited message in the
      // local database. This is only visible after the notifier is rebuilt:
      // the event is then treated as a system message and can be filtered out.
      if (eventMessage != null && eventMessage.id != sent.id) {
        await _repository.saveMessage(eventMessage);
      }

      return SendResult.success(sent, eventMessage: eventMessage);
    } catch (e, stackTrace) {
      _logger.severe('[send:$clientMessageId] Send failed', e, stackTrace);

      // Mark pending as failed
      if (pending != null) {
        _pendingCache.markFailed(pending.id);
        await _repository.updateStatus(pending.id, MessageStatus.failed);
      }

      return SendResult.failure(e.toString());
    }
  }

  Future<SendResult> _sendWithAttachmentPlaceholder(
    MessageSendRequest request,
    _SendEvents events,
  ) async {
    final placeholder = await createPlaceholder('uploading');
    if (placeholder == null) {
      _logger.warning(
        '[placeholder] Failed to create upload placeholder, falling back to normal send',
      );
      return _sendTextMessage(request, events, forceDirect: true);
    }

    var pending = LocalChatMessage.fromRemoteMessage(
      placeholder,
      MessageStatus.pending,
    )..localAttachments = request.attachments;
    // Keep the typed text visible on the placeholder bubble while files
    // upload; the server only learns the content at finalize time.
    if (request.content.trim().isNotEmpty) {
      pending = pending.copyWith(
        meta: Map<String, dynamic>.from(pending.meta)
          ..['placeholder_content'] = request.content,
      );
    }

    _pendingCache.add(pending);
    await _repository.saveMessage(pending);
    events.pendingCreated(pending);

    late List<IDisplayableCloudFile> cloudAttachments;
    try {
      cloudAttachments = await _uploadAttachments(
        attachments: request.attachments,
        pendingMessageId: pending.id,
        events: events,
      );

      final finalized = await _finalizePlaceholderAndWait(
        pending.id,
        content: request.content,
        attachmentsId: cloudAttachments.map((file) => file.id).toList(),
        attachments: [for (final file in cloudAttachments) file.toJson()],
      );

      final sent = LocalChatMessage.fromRemoteMessage(
        finalized,
        MessageStatus.sent,
      );

      _pendingCache.remove(pending.id);
      await _repository.saveMessage(sent);

      return SendResult.success(sent);
    } catch (e, stackTrace) {
      if (e is TimeoutException) {
        // The server may have committed the finalization but its WebSocket
        // acknowledgement was lost. The files are already uploaded and the
        // final payload is known locally, so finish the timeline optimistically
        // instead of reverting the message to a failed placeholder.
        _logger.warning(
          '[placeholder:${pending.id}] Finalize acknowledgement timed out; '
          'marking the message finalized locally',
        );
        final finalizedJson = pending.toRemoteMessage().toJson()
          ..['type'] = 'text'
          ..['content'] = request.content
          ..['attachments'] = cloudAttachments
              .map((attachment) => attachment.toJson())
              .toList();
        final meta = Map<String, dynamic>.from(pending.meta)
          ..remove('placeholder_kind')
          ..remove('placeholder_content')
          ..remove('placeholder_progress')
          ..remove('placeholder_expires_at');
        finalizedJson['meta'] = meta;

        final finalized = LocalChatMessage.fromRemoteMessage(
          SnChatMessage.fromJson(finalizedJson),
          MessageStatus.sent,
        );
        _pendingCache.remove(pending.id);
        await _repository.saveMessage(finalized);
        return SendResult.success(finalized);
      }

      _logger.severe(
        '[placeholder:${pending.id}] Placeholder send failed',
        e,
        stackTrace,
      );
      _pendingCache.markFailed(pending.id);
      await _repository.updateStatus(pending.id, MessageStatus.failed);
      return SendResult.failure(e.toString());
    }
  }

  /// Sends a voice message.
  MessageSendSession sendVoiceMessage(MessageSendRequest request) {
    final events = _SendEvents();
    unawaited(_runSend(events, () => _sendVoiceMessage(request, events)));
    return events.session;
  }

  Future<SendResult> _sendVoiceMessage(
    MessageSendRequest request,
    _SendEvents events,
  ) async {
    // Voice messages not supported in E2EE rooms yet
    if (_e2eeService?.isE2eeRoom == true) {
      return SendResult.failure(
        'Voice messages are not supported in encrypted rooms yet',
      );
    }

    final clientMessageId = const Uuid().v4();
    _logger.info('[voice:$clientMessageId] Sending voice message');

    // Create pending message
    final pending = _createVoicePendingMessage(
      clientMessageId: clientMessageId,
      filePath: request.voiceFilePath!,
      sender: request.sender,
      durationMs: request.voiceDurationMs,
      replyingTo: request.replyingTo,
      forwardingTo: request.forwardingTo,
    );

    _pendingCache.add(pending);
    events.pendingCreated(pending);

    return _sendVoiceRecording(
      pending: pending,
      filePath: request.voiceFilePath!,
      durationMs: request.voiceDurationMs,
      events: events,
    );
  }

  /// Retries a failed voice message in place.
  MessageSendSession retryVoiceMessage(
    String pendingMessageId, {
    required MessageSendRequest request,
  }) {
    final events = _SendEvents();
    unawaited(
      _runSend(
        events,
        () => _retryVoiceMessage(
          pendingMessageId,
          request: request,
          events: events,
        ),
      ),
    );
    return events.session;
  }

  Future<SendResult> _retryVoiceMessage(
    String pendingMessageId, {
    required MessageSendRequest request,
    required _SendEvents events,
  }) async {
    final pending = _pendingCache.get(pendingMessageId);
    if (pending == null) {
      events.pendingFailed(
        StateError('Pending message not found'),
        StackTrace.current,
      );
      return SendResult.failure('Pending message not found');
    }

    _logger.info('[voice:$pendingMessageId] Retrying voice message');

    // Reset status to pending
    pending.status = MessageStatus.pending;
    _pendingCache.add(pending);
    events.pendingCreated(pending);
    events.reportProgress(pendingMessageId, const {});

    return _sendVoiceRecording(
      pending: pending,
      filePath: request.voiceFilePath!,
      durationMs: request.voiceDurationMs,
      events: events,
    );
  }

  /// Uploads the recording for [pending] and sends the voice payload.
  Future<SendResult> _sendVoiceRecording({
    required LocalChatMessage pending,
    required String filePath,
    required int? durationMs,
    required _SendEvents events,
  }) async {
    final clientMessageId = pending.clientMessageId!;
    try {
      // Upload the recording to the LKM file library, then send it as an
      // ordinary chat message: the backend has no dedicated voice endpoint.
      final cloudFile = await _ref
          .read(fileUploadServiceProvider)
          .createCloudFile(
            fileData: UniversalFile(
              data: XFile(filePath),
              type: UniversalFileType.audio,
              displayName: p.basename(filePath),
            ),
            usage: 'chat_message',
            chatRoomId: _roomId,
          )
          .future;
      if (cloudFile == null) {
        throw Exception('Failed to upload voice message');
      }
      final voiceUrl = cloudFile.storageUrl ?? '';

      final payload = <String, dynamic>{
        'type': 'voice',
        'content': '',
        'client_message_id': clientMessageId,
        'attachments': [
          {
            'id': cloudFile.id,
            'name': cloudFile.name,
            'mime_type': cloudFile.mimeType,
            'size': cloudFile.size,
            if (voiceUrl.isNotEmpty) 'url': voiceUrl,
          },
        ],
        'meta': {
          if (voiceUrl.isNotEmpty) 'voice_url': voiceUrl,
          'duration_ms': ?durationMs,
          'file_name': p.basename(filePath),
        },
      };

      final remoteMessage = await _sendToServer(payload: payload);
      final sent = LocalChatMessage.fromRemoteMessage(
        remoteMessage,
        MessageStatus.sent,
      );

      // Prefetch voice media
      final remoteVoiceUrl = remoteMessage.meta['voice_url']?.toString();
      if (remoteVoiceUrl != null && remoteVoiceUrl.isNotEmpty) {
        unawaited(_repository.prefetchVoiceMedia(remoteVoiceUrl));
      }

      _pendingCache.remove(pending.id);
      await _repository.saveMessage(sent);

      _logger.info('[voice:$clientMessageId] Voice message sent: ${sent.id}');
      return SendResult.success(sent);
    } catch (e, stackTrace) {
      _logger.severe(
        '[voice:$clientMessageId] Voice send failed',
        e,
        stackTrace,
      );

      _pendingCache.markFailed(pending.id);
      await _repository.updateStatus(pending.id, MessageStatus.failed);

      return SendResult.failure(e.toString());
    }
  }

  /// Retries a failed message.
  MessageSendSession retryMessage(
    String pendingMessageId, {
    required SnChatMember sender,
    MessageSendRequest? request,
  }) {
    final events = _SendEvents();
    unawaited(
      _runSend(
        events,
        () => _retryMessage(
          pendingMessageId,
          sender: sender,
          events: events,
          request: request,
        ),
      ),
    );
    return events.session;
  }

  Future<SendResult> _retryMessage(
    String pendingMessageId, {
    required SnChatMember sender,
    required _SendEvents events,
    MessageSendRequest? request,
  }) async {
    final pending = _pendingCache.get(pendingMessageId);
    if (pending == null) {
      events.pendingFailed(
        StateError('Pending message not found'),
        StackTrace.current,
      );
      return SendResult.failure('Pending message not found');
    }

    events.pendingCreated(pending);
    _logger.info('[retry:$pendingMessageId] Retrying message');

    // Reset status to pending
    pending.status = MessageStatus.pending;
    _pendingCache.add(pending);
    events.reportProgress(pendingMessageId, const {});

    try {
      // Extract local attachments
      final attachments = pending.localAttachments ?? [];

      // Re-upload attachments
      final cloudAttachments = await _uploadAttachments(
        attachments: attachments,
        pendingMessageId: pendingMessageId,
        events: events,
      );

      // Build and send payload
      final clientMessageId = pending.clientMessageId ?? const Uuid().v4();
      final (:payload, :plaintextEnvelope) = await _buildPayload(
        clientMessageId: clientMessageId,
        content: pending.content ?? '',
        attachmentIds: cloudAttachments.map((a) => a.id).toList(),
        attachments: cloudAttachments,
        repliedMessageId: pending.repliedMessageId,
        forwardedMessageId: pending.forwardedMessageId,
        threadId: pending.threadId,
        isEditing: request?.editingTo != null,
        embeds: request?.embeds,
      );

      final remoteMessage = await _sendToServer(
        payload: payload,
        editingTo: request?.editingTo,
      );

      final withPlaintext = _e2eeService?.isE2eeRoom == true
          ? E2eeMessageService.preserveSenderPlaintext(
              remoteMessage,
              plaintextEnvelope: plaintextEnvelope,
              pendingContent: pending.content,
            )
          : remoteMessage;

      final editingTo = request?.editingTo;
      final sent = LocalChatMessage.fromRemoteMessage(
        editingTo == null
            ? withPlaintext
            : _buildEditedTargetMessage(editingTo, withPlaintext),
        MessageStatus.sent,
      );
      final eventMessage = editingTo == null
          ? null
          : LocalChatMessage.fromRemoteMessage(
              withPlaintext,
              MessageStatus.sent,
            );

      _pendingCache.remove(pendingMessageId);
      await _repository.deleteMessage(pendingMessageId);
      await _repository.saveMessage(sent);
      if (eventMessage != null && eventMessage.id != sent.id) {
        await _repository.saveMessage(eventMessage);
      }

      _logger.info('[retry:$pendingMessageId] Retry successful: ${sent.id}');
      return SendResult.success(sent, eventMessage: eventMessage);
    } catch (e, stackTrace) {
      _logger.severe('[retry:$pendingMessageId] Retry failed', e, stackTrace);

      _pendingCache.markFailed(pendingMessageId);
      await _repository.updateStatus(pendingMessageId, MessageStatus.failed);

      return SendResult.failure(e.toString());
    }
  }

  /// Deletes a message.
  Future<bool> deleteMessage(String messageId, {Options? options}) async {
    // Check if it's a pending/failed message
    final pending = _pendingCache.get(messageId);
    if (pending != null) {
      _pendingCache.remove(messageId);
      await _repository.deleteMessage(messageId);
      return true;
    }

    try {
      await _repository.deleteRemoteMessage(messageId, options: options);
      await _repository.deleteMessage(messageId);
      return true;
    } catch (e) {
      _logger.warning('Failed to delete message $messageId: $e');
      return false;
    }
  }

  Future<void> _runSend(
    _SendEvents events,
    Future<SendResult> Function() send,
  ) async {
    try {
      events.finish(await send());
    } catch (error, stackTrace) {
      events.pendingFailed(error, stackTrace);
      events.finish(SendResult.failure(error.toString()));
    }
  }

  // ── Private Helpers ──────────────────────────────────────────────────────

  LocalChatMessage _createPendingMessage({
    required String clientMessageId,
    required String content,
    required SnChatMember sender,
    required List<UniversalFile> attachments,
    SnChatMessage? replyingTo,
    SnChatMessage? forwardingTo,
    SnChatMessage? threadingTo,
  }) {
    final mock = SnChatMessage(
      id: 'pending_$clientMessageId',
      chatRoomId: _roomId,
      senderId: sender.id,
      content: content,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      clientMessageId: clientMessageId,
      sender: sender,
      attachments: const [],
      repliedMessageId: replyingTo?.id,
      forwardedMessageId: forwardingTo?.id,
      threadId: threadingTo?.id,
    );

    return LocalChatMessage.fromRemoteMessage(mock, MessageStatus.pending)
      ..localAttachments = attachments;
  }

  LocalChatMessage _createVoicePendingMessage({
    required String clientMessageId,
    required String filePath,
    required SnChatMember sender,
    int? durationMs,
    SnChatMessage? replyingTo,
    SnChatMessage? forwardingTo,
  }) {
    final mock = SnChatMessage(
      id: 'pending_$clientMessageId',
      chatRoomId: _roomId,
      senderId: sender.id,
      type: 'voice',
      content: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      clientMessageId: clientMessageId,
      sender: sender,
      repliedMessageId: replyingTo?.id,
      forwardedMessageId: forwardingTo?.id,
      meta: {
        'file_name': p.basename(filePath),
        ...?durationMs == null ? null : {'duration_ms': durationMs},
      },
    );

    return LocalChatMessage.fromRemoteMessage(mock, MessageStatus.pending);
  }

  Future<List<IDisplayableCloudFile>> _uploadAttachments({
    required List<UniversalFile> attachments,
    required String pendingMessageId,
    required _SendEvents events,
    bool trackInPendingCache = true,
  }) async {
    final cloudFiles = <IDisplayableCloudFile>[];
    final localProgress = <int, double?>{};
    // Attachments that auto upload already started keep uploading; the send
    // joins them and takes their progress over instead of uploading the same
    // file twice.
    final uploads = _ref.read(attachmentUploadManagerProvider);

    for (var i = 0; i < attachments.length; i++) {
      final attachment = attachments[i];

      // Skip already-uploaded files
      if (attachment.isOnCloud) {
        cloudFiles.add(attachment.data as IDisplayableCloudFile);
        continue;
      }

      void reportProgress(double? progress) {
        if (trackInPendingCache) {
          _pendingCache.updateProgress(pendingMessageId, i, progress);
          events.reportProgress(
            pendingMessageId,
            _pendingCache.getProgress(pendingMessageId) ?? const {},
          );
        } else {
          localProgress[i] = progress;
          events.reportProgress(pendingMessageId, localProgress);
        }
      }

      final running = uploads.entryFor(attachment);
      if (running != null && !running.isCancelled) {
        running.adoptProgress(reportProgress);
        final cloudFile = await running.completer.future;
        if (cloudFile == null) {
          throw Exception('Failed to upload attachment ${i + 1}');
        }
        cloudFiles.add(cloudFile);
        continue;
      }

      final cloudFile = await _ref
          .read(fileUploadServiceProvider)
          .createCloudFile(
            fileData: attachment,
            encryptPassword: _fileEncryptKey,
            usage: 'chat_message',
            chatRoomId: _roomId,
            onProgress: (progress, _) => reportProgress(progress),
          )
          .future;

      if (cloudFile == null) {
        throw Exception('Failed to upload attachment ${i + 1}');
      }

      cloudFiles.add(cloudFile);
    }

    return cloudFiles;
  }

  bool _shouldUseAttachmentPlaceholder({
    required List<UniversalFile> attachments,
    SnChatMessage? editingTo,
    SnChatMessage? replyingTo,
    SnChatMessage? forwardingTo,
    SnChatMessage? threadingTo,
    List<Map<String, dynamic>>? embeds,
  }) {
    // The two-step placeholder/finalize cycle requires server support: the
    // backend must advertise the `chat_placeholder` capability (placeholder
    // row creation + the `messages.sync.finalize` event row). Older backends
    // without it keep using the direct one-shot send, which already shows a
    // local uploading bubble.
    final capabilities = _ref.read(serverCapabilitiesProvider).value;
    if (capabilities == null) return false;
    if (capabilities['chat_placeholder']?.enabled != true) return false;
    if (attachments.isEmpty) return false;
    if (_e2eeService?.isE2eeRoom == true) return false;
    if (!_ref.read(chatRealtimeConnectedProvider)) return false;
    if (editingTo != null || replyingTo != null || forwardingTo != null) {
      return false;
    }
    // Placeholder finalization only carries content/attachments; thread
    // membership would be lost, so thread replies always use the direct path.
    if (threadingTo != null) return false;
    if (embeds != null && embeds.isNotEmpty) return false;
    return true;
  }

  Future<
    ({Map<String, dynamic> payload, Map<String, dynamic>? plaintextEnvelope})
  >
  _buildPayload({
    required String clientMessageId,
    required String content,
    required List<String> attachmentIds,
    List<IDisplayableCloudFile>? attachments,
    bool isEditing = false,
    SnChatMessage? replyingTo,
    SnChatMessage? forwardingTo,
    SnChatMessage? threadingTo,
    String? repliedMessageId,
    String? forwardedMessageId,
    String? threadId,
    List<Map<String, dynamic>>? embeds,
    List<String> membersMentioned = const [],
  }) async {
    final resolvedRepliedId = repliedMessageId ?? replyingTo?.id;
    final resolvedForwardedId = forwardedMessageId ?? forwardingTo?.id;
    final resolvedThreadId = threadId ?? threadingTo?.id;

    if (_e2eeService?.isE2eeRoom == true) {
      // For E2EE, we need to extract survey and fund IDs for the encrypted payload
      String? surveyId;
      if (embeds != null) {
        for (final embed in embeds) {
          if (embed['type'] == 'survey') surveyId = embed['id'];
        }
      }
      final result = await _e2eeService!.buildMessagePayload(
        clientMessageId: clientMessageId,
        messageType: isEditing ? 'messages.update' : 'text',
        content: content,
        attachmentIds: attachmentIds,
        repliedMessageId: resolvedRepliedId,
        forwardedMessageId: resolvedForwardedId,
        threadId: resolvedThreadId,
        threadingTo: threadingTo,
        surveyId: surveyId,
      );
      return (
        payload: result.serverPayload,
        plaintextEnvelope: result.localEnvelope,
      );
    }

    final meta = <String, dynamic>{};
    final payload = {
      'content': content,
      'attachments_id': attachmentIds,
      if (attachments != null && attachments.isNotEmpty)
        'attachments': [
          for (final file in attachments)
            {
              'id': file.id,
              'name': file.name,
              'mime_type': file.mimeType,
              'size': file.size,
              if (file.storageUrl != null) 'url': file.storageUrl,
            },
        ],
      'replied_message_id': resolvedRepliedId,
      'thread_id': resolvedThreadId,
      'forwarded_message_id': resolvedForwardedId,
      if (membersMentioned.isNotEmpty) 'members_mentioned': membersMentioned,
      if (embeds != null && embeds.isNotEmpty) 'embeds': embeds,
      'meta': meta,
      'client_message_id': clientMessageId,
    };

    return (payload: payload, plaintextEnvelope: null);
  }

  Future<SnChatMessage> _sendToServer({
    required Map<String, dynamic> payload,
    SnChatMessage? editingTo,
  }) async {
    if (editingTo != null) {
      return _repository.editMessage(
        editingTo.id,
        payload,
        options: _e2eeService?.isE2eeRoom == true ? _mlsOptions : null,
      );
    }

    // The REST adapter and realtime bridge both publish through the backend.
    // Await that one request: replaying it after a shorter bridge timeout can
    // publish the same message twice while the original is still queued.
    return _repository.sendMessage(payload, options: _mlsOptions);
  }

  Future<SnChatMessage> _finalizePlaceholderAndWait(
    String messageId, {
    String? content,
    List<String>? attachmentsId,
    List<Map<String, dynamic>>? attachments,
  }) async {
    final ws = _ref.read(chatRealtimeProvider);
    final completer = Completer<SnChatMessage>();
    StreamSubscription? subscription;

    subscription = ws.dataStream.listen((packet) {
      final data = packet.data;
      if (data == null) return;

      final message = _parseMessage(data);
      if (message == null) return;

      if (packet.type == 'messages.placeholder.finalize' &&
          message.id == messageId) {
        subscription?.cancel();
        completer.complete(message);
        return;
      }

      // The finalize is published as a `messages.sync.finalize` event row and
      // delivered under that packet type; some server paths broadcast the
      // authoritative completion as a normal message-update packet instead. It
      // can arrive before the device-specific confirmation above, so treat
      // either as a successful finalize.
      if ((packet.type != 'messages.update' &&
              packet.type != 'messages.sync.finalize') ||
          message.type != 'messages.sync.finalize' ||
          message.meta['message_id']?.toString() != messageId) {
        return;
      }

      final finalizedData = Map<String, dynamic>.from(data)
        ..['id'] = messageId
        ..['type'] = 'text';
      final meta = Map<String, dynamic>.from(message.meta)
        ..remove('message_id');
      finalizedData['meta'] = meta;

      final finalized = _parseMessage(finalizedData);
      if (finalized == null) return;
      subscription?.cancel();
      completer.complete(finalized);
    });

    Future.delayed(const Duration(seconds: 12), () {
      if (completer.isCompleted) return;
      subscription?.cancel();
      completer.completeError(TimeoutException('Placeholder finalize timeout'));
    });

    unawaited(
      finalizePlaceholder(
        messageId,
        content: content,
        attachmentsId: attachmentsId,
        attachments: attachments,
      ),
    );

    return completer.future;
  }

  SnChatMessage _buildEditedTargetMessage(
    SnChatMessage original,
    SnChatMessage updateEvent,
  ) {
    final mergedMeta = Map<String, dynamic>.of(original.meta)
      ..addAll(updateEvent.meta)
      ..remove('message_id');

    return original.copyWith(
      content: updateEvent.content,
      attachments: updateEvent.attachments,
      membersMentioned: updateEvent.membersMentioned,
      repliedMessageId: updateEvent.repliedMessageId,
      forwardedMessageId: updateEvent.forwardedMessageId,
      meta: mergedMeta,
      editedAt: updateEvent.createdAt,
    );
  }

  SnChatMessage? _parseMessage(Map<String, dynamic> data) {
    try {
      return SnChatMessage.fromJson(
        E2eeMessageService.sanitizeChatMessageJson(data),
      );
    } catch (e) {
      _logger.warning('Failed to parse message: $e');
      return null;
    }
  }

  Options? get _mlsOptions => null;

  // ── Placeholder Message Methods ──────────────────────────────────────────

  /// Creates a placeholder message for streaming or uploading.
  ///
  /// [kind] - "streaming" or "uploading".
  /// Returns the created placeholder message with its ID, or null when the
  /// server does not support placeholders (the caller falls back to a normal
  /// send without a transient bubble).
  Future<SnChatMessage?> createPlaceholder(String kind) async {
    try {
      final dio = _ref.read(chatApiProvider);
      final response = await dio.post(
        '/messager/chat/$_roomId/messages/placeholder',
        data: {'kind': kind},
      );
      return SnChatMessage.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _logger.warning('Failed to create placeholder: $e');
      return null;
    }
  }

  /// Finalizes a placeholder, converting it to a real message.
  ///
  /// [messageId] - The placeholder message ID.
  /// [content] - Optional final content (defaults to accumulated).
  /// [attachmentsId] - Optional file IDs to attach.
  /// [attachments] - Full attachment payloads so other devices render the
  /// finalized message without a metadata refetch.
  Future<void> finalizePlaceholder(
    String messageId, {
    String? content,
    List<String>? attachmentsId,
    List<Map<String, dynamic>>? attachments,
  }) async {
    final dio = _ref.read(chatApiProvider);
    await dio.post(
      '/messager/chat/$_roomId/messages',
      data: {
        'type': 'messages.sync.finalize',
        'content': ?content,
        'meta': {'message_id': messageId},
        'attachments_id': ?attachmentsId,
        'attachments': ?attachments,
      },
    );
  }
}

/// Bridges one send to its [MessageSendSession].
///
/// The controller is single-subscription, so progress emitted before the
/// caller attaches its listener is buffered instead of dropped.
class _SendEvents {
  final _pendingCompleter = Completer<LocalChatMessage?>();
  final _progressController = StreamController<MessageUploadProgress>();
  final _resultCompleter = Completer<SendResult>();

  MessageSendSession get session => MessageSendSession(
    pending: _pendingCompleter.future,
    progress: _progressController.stream,
    result: _resultCompleter.future,
  );

  void pendingCreated(LocalChatMessage message) {
    if (!_pendingCompleter.isCompleted) {
      _pendingCompleter.complete(message);
    }
  }

  void pendingFailed(Object error, StackTrace stackTrace) {
    if (!_pendingCompleter.isCompleted) {
      _pendingCompleter.completeError(error, stackTrace);
    }
  }

  void reportProgress(String messageId, Map<int, double?> attachments) {
    if (_progressController.isClosed) return;
    _progressController.add(
      MessageUploadProgress(messageId, Map<int, double?>.of(attachments)),
    );
  }

  void finish(SendResult result) {
    if (!_pendingCompleter.isCompleted) {
      _pendingCompleter.complete(null);
    }
    if (!_resultCompleter.isCompleted) {
      _resultCompleter.complete(result);
    }
    if (!_progressController.isClosed) {
      _progressController.close();
    }
  }
}
