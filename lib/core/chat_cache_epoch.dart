import 'package:shared_preferences/shared_preferences.dart';

const chatCacheEpochKey = 'lkm_chat_cache_epoch';

/// A local database reset must also invalidate its acknowledged server cursors.
Future<void> resetChatSyncCursors() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(chatCacheEpochKey, (prefs.getInt(chatCacheEpochKey) ?? 0) + 1);
  for (final key in prefs.getKeys().where((key) => key.startsWith('lkm_chat_seq_v1:')).toList()) {
    await prefs.remove(key);
  }
}
