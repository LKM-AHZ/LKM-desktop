import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:island/dashboard/models/weather.dart';

class WeatherCache {
  WeatherCache(this.preferences, this.scope);
  final SharedPreferences preferences;
  final String scope;
  int revision = 0;
  String get _storeKey => 'weather_cache_v1:${Uri.encodeComponent(scope)}';
  Map<String, dynamic> _entries() {
    try {
      return Map<String, dynamic>.from(
        jsonDecode(preferences.getString(_storeKey) ?? '{}') as Map,
      );
    } on FormatException {
      preferences.remove(_storeKey);
      return {};
    } on TypeError {
      preferences.remove(_storeKey);
      return {};
    }
  }

  WeatherSnapshot? read(String key, DateTime now) {
    try {
      final raw = _entries()[key];
      if (raw == null) return null;
      final result = WeatherSnapshot.fromJson(
        Map<String, dynamic>.from(raw as Map),
      );
      if (!result.usableAt(now)) {
        final entries = _entries()..remove(key);
        preferences.setString(_storeKey, jsonEncode(entries));
        return null;
      }
      return result;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> write(
    String key,
    WeatherSnapshot value,
    DateTime now, {
    int? expectedRevision,
  }) async {
    if (expectedRevision != null && expectedRevision != revision) return;
    final entries = _entries()..remove(key);
    entries.removeWhere((_, raw) {
      try {
        return !WeatherSnapshot.fromJson(
          Map<String, dynamic>.from(raw as Map),
        ).usableAt(now);
      } catch (_) {
        return true;
      }
    });
    entries[key] = value.toJson();
    while (entries.length > 8) {
      entries.remove(entries.keys.first);
    }
    await preferences.setString(_storeKey, jsonEncode(entries));
  }

  Future<void> clear() async {
    revision++;
    await preferences.remove(_storeKey);
  }

  Future<void> clearAllScopes() async {
    await clear();
    for (final key
        in preferences
            .getKeys()
            .where((k) => k.startsWith('weather_cache_v1:'))
            .toList()) {
      await preferences.remove(key);
    }
  }
}
