import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:island/chat/backend/chat_api.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/discovery/models/autocomplete_response.dart';

final autocompleteServiceProvider = Provider<AutocompleteService>((ref) {
  final chatDio = ref.watch(chatApiProvider);
  final lkmDio = ref.watch(lkmApiSessionProvider).client.dio;
  return AutocompleteService(chatDio, lkmDio);
});

/// Composer suggestions. Room-scoped mentions are answered by [ChatBackend]
/// through [chatDio] (`/messager/chat/*`); the general mention/tag lookup is
/// served by the LKM content service through [lkmDio] (`/sphere/autocomplete`).
class AutocompleteService {
  final Dio _chatClient;
  final Dio _lkmClient;

  AutocompleteService(this._chatClient, this._lkmClient);

  Future<List<AutocompleteSuggestion>> getSuggestions(
    String roomId,
    String content,
  ) async {
    final response = await _chatClient.post(
      '/messager/chat/$roomId/autocomplete',
      data: {'content': content},
    );

    final data = response.data as List<dynamic>;
    return data.map((json) => AutocompleteSuggestion.fromJson(json)).toList();
  }

  Future<List<AutocompleteSuggestion>> getGeneralSuggestions(
    String content,
  ) async {
    final response = await _lkmClient.post(
      '/sphere/autocomplete',
      data: {'content': content},
    );

    final data = response.data as List<dynamic>;
    return data.map((json) => AutocompleteSuggestion.fromJson(json)).toList();
  }
}
