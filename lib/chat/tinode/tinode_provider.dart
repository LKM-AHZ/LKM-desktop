import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:island/chat/tinode/tinode_client.dart';
import 'package:island/chat/transport/chat_transport.dart';
import 'package:island/chat/centrifugo/centrifugo_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/mock/mock_config.dart';

/// Public Tinode client API key, generated once by `keygen` alongside the
/// server-side `api_key_salt` (see deploy/tinode). Build with
/// `--dart-define=TINODE_API_KEY=…`.
const kTinodeApiKey = String.fromEnvironment('TINODE_API_KEY');

/// The Tinode websocket endpoint on the LKM host: `/v0/*` is proxied by the
/// gateway to the chat server.
Uri? tinodeEndpoint(Uri serverUrl) {
  if (serverUrl.host.isEmpty) return null;
  return serverUrl.replace(
    scheme: switch (serverUrl.scheme) {
      'https' => 'wss',
      'http' => 'ws',
      _ => serverUrl.scheme,
    },
    path: '/v0/channels',
    query: null,
    fragment: null,
  );
}

final tinodeApiKeyProvider = Provider<String>((ref) => kTinodeApiKey);

/// A connected Tinode client for the current LKM session, or null when the
/// user is signed out or no API key was compiled in.
const kChatTransport = String.fromEnvironment('CHAT_TRANSPORT', defaultValue: 'tinode');
final chatTransportKindProvider = Provider<String>((ref) => kChatTransport);

// Name retained so existing test overrides and session consumers remain valid.
final tinodeClientProvider = FutureProvider<ChatTransport?>((ref) async {
  final session = ref.watch(lkmApiSessionProvider);
  final serverUrl = ref.watch(lkmServerUrlProvider);
  final apiKey = ref.watch(tinodeApiKeyProvider);
  final token = session.tokens?.accessToken;
  // The external mock servers (Prism/WireMock) implement the HTTP API only.
  // Tinode lives on `/v0/channels` over WebSocket, so dialing it would just
  // fail with "connection refused" and retry. Treat chat as unavailable in
  // mock runs, exactly like a build without a Tinode API key.
  if (kMockExternalEnabled) return null;
  if (!session.isSignedIn || token == null) return null;
  final transport = ref.watch(chatTransportKindProvider);
  if (transport == 'centrifugo') {
    final advertised = await session.client.getObject('/chat/transport');
    if (advertised['transport'] != 'centrifugo') {
      throw StateError('服务器尚未启用新版聊天，请等待迁移完成');
    }
    final host = Uri.parse(serverUrl);
    final endpoint = host.replace(
      scheme: host.scheme == 'https' ? 'wss' : 'ws',
      path: '/connection/websocket', query: null, fragment: null,
    );
    final client = CentrifugoClient(endpoint: endpoint, api: session.client);
    ref.onDispose(client.close);
    try {
      await client.connect(token);
      return client;
    } catch (_) {
      await client.close();
      rethrow;
    }
  }
  if (transport != 'tinode') throw StateError('Unknown chat transport');
  if (apiKey.isEmpty) return null;

  final endpoint = tinodeEndpoint(Uri.parse(serverUrl));
  if (endpoint == null) return null;

  final client = TinodeClient(endpoint: endpoint, apiKey: apiKey);
  ref.onDispose(client.close);
  await client.connect(token);
  return client;
});
