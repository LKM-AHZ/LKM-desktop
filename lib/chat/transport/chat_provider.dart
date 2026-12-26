import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:island/chat/centrifugo/centrifugo_client.dart';
import 'package:island/chat/transport/chat_transport.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/mock/mock_config.dart';

/// One PG-backed chat client for the current authenticated session.
final chatClientProvider = FutureProvider<ChatTransport?>((ref) async {
  final session = ref.watch(lkmApiSessionProvider);
  final serverUrl = ref.watch(lkmServerUrlProvider);
  final token = session.tokens?.accessToken;
  if (kMockExternalEnabled || !session.isSignedIn || token == null) return null;
  final host = Uri.parse(serverUrl);
  final endpoint = host.replace(
    scheme: host.scheme == 'https' ? 'wss' : 'ws',
    path: '/connection/websocket',
    query: null,
    fragment: null,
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
});
