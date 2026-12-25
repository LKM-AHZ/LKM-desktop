import 'dart:convert';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/data/weather_cache.dart';
import 'package:island/dashboard/models/weather.dart';
import 'package:island/dashboard/models/weather_location.dart';
import 'package:island/dashboard/services/open_meteo_weather.dart';
import 'package:island/dashboard/services/weather_location.dart';
import 'package:island/dashboard/services/weather_repository.dart';

const _manualLocationKey = 'weather_manual_location_v1';
const _lastLocationKey = 'weather_last_location_v1';
const _allowDirect = bool.fromEnvironment(
  'WEATHER_ALLOW_DIRECT',
  defaultValue: true,
);
const _directEndpoint = String.fromEnvironment(
  'WEATHER_OPEN_METEO_URL',
  defaultValue: 'https://api.open-meteo.com/v1/forecast',
);

final weatherExternalDioProvider = Provider<Dio>((ref) {
  // Isolated external client: app Authorization headers must never reach vendors.
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 5),
      headers: kIsWeb ? null : {'User-Agent': kAppUserAgent},
    ),
  );
  ref.onDispose(() => dio.close(force: true));
  return dio;
});

class WeatherManualLocation extends Notifier<WeatherLocation?> {
  @override
  WeatherLocation? build() {
    final raw = ref
        .watch(sharedPreferencesProvider)
        .getString(_manualLocationKey);
    if (raw == null) return null;
    try {
      return WeatherLocation.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> set(WeatherLocation? location) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (location == null) {
      await prefs.remove(_manualLocationKey);
    } else {
      if (!location.valid) throw ArgumentError('weather coordinates');
      await prefs.setString(_manualLocationKey, jsonEncode(location.toJson()));
    }
    state = location;
  }
}

final weatherManualLocationProvider =
    NotifierProvider<WeatherManualLocation, WeatherLocation?>(
      WeatherManualLocation.new,
    );

final weatherLocationProvider = FutureProvider<WeatherLocation>((ref) async {
  final manual = ref.watch(weatherManualLocationProvider);
  if (manual != null) return manual;
  final ipOnly = ref.watch(
    appSettingsProvider.select((settings) => settings.weatherNoGeolocation),
  );
  final prefs = ref.watch(sharedPreferencesProvider);
  try {
    final location = await WeatherLocationService(
      ref.watch(weatherExternalDioProvider),
    ).resolve(ipOnly: ipOnly);
    await prefs.setString(
      _lastLocationKey,
      jsonEncode({
        'saved_at': DateTime.now().toUtc().toIso8601String(),
        'location': location.toJson(),
      }),
    );
    return location;
  } on Exception {
    try {
      final raw = jsonDecode(prefs.getString(_lastLocationKey) ?? '{}') as Map;
      final saved = weatherDate(raw['saved_at']);
      if (saved != null &&
          DateTime.now().toUtc().difference(saved) < const Duration(hours: 6)) {
        final location = WeatherLocation.fromJson(
          Map<String, dynamic>.from(raw['location'] as Map),
        );
        if (!ipOnly || location.source == 'ip') return location;
      }
    } on FormatException {
      /* No valid last location. */
    } on TypeError {
      /* Discard corrupt data. */
    }
    rethrow;
  }
});

final weatherLanguageProvider = Provider<String>((ref) {
  final locale =
      ref.watch(sharedPreferencesProvider).getString('locale') ??
      PlatformDispatcher.instance.locale.languageCode;
  return locale.toLowerCase().startsWith('zh') ? 'zh' : 'en';
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final scope = ref.watch(lkmServerUrlProvider);
  final appDio = ref.watch(lkmApiSessionProvider).client.dio;
  final external = ref.watch(weatherExternalDioProvider);
  final policyKey = 'weather_gateway_policy_v1:${Uri.encodeComponent(scope)}';
  WeatherGatewayPolicy? knownPolicy;
  DateTime? policyUntil;
  try {
    final saved = jsonDecode(prefs.getString(policyKey) ?? '{}') as Map;
    if (saved['direct_allowed'] is bool && saved['supported'] is bool) {
      knownPolicy = WeatherGatewayPolicy(
        supported: saved['supported'] == true,
        directAllowed: _allowDirect && saved['direct_allowed'] == true,
      );
      policyUntil = DateTime.fromMillisecondsSinceEpoch(0);
    }
  } on FormatException {
    /* No remembered policy. */
  } on TypeError {
    /* Invalid policy. */
  }
  return WeatherRepository(
    cache: WeatherCache(prefs, scope),
    policy: () async {
      if (knownPolicy != null && DateTime.now().isBefore(policyUntil!)) {
        return knownPolicy!;
      }
      try {
        final response = await appDio.get<Map<String, dynamic>>(
          '/meta',
          options: Options(
            receiveTimeout: const Duration(milliseconds: 1200),
            validateStatus: (_) => true,
          ),
        );
        if ((response.statusCode ?? 500) >= 500) {
          return knownPolicy ??
              const WeatherGatewayPolicy(
                supported: false,
                directAllowed: _allowDirect,
              );
        }
        final caps = response.data?['capabilities'];
        final weather = caps is Map ? caps['weather'] : null;
        knownPolicy = weather is Map
            ? WeatherGatewayPolicy(
                supported:
                    weather['enabled'] == true &&
                    (weather['revision'] as num? ?? 0) >= 1,
                directAllowed:
                    _allowDirect && weather['direct_fallback'] == true,
              )
            : WeatherGatewayPolicy(
                supported: false,
                directAllowed: _allowDirect,
              );
        await prefs.setString(
          policyKey,
          jsonEncode({
            'supported': knownPolicy!.supported,
            'direct_allowed': knownPolicy!.directAllowed,
          }),
        );
        policyUntil = DateTime.now().add(const Duration(minutes: 5));
        return knownPolicy!;
      } on DioException {
        // When metadata cannot be read, retain a previously learned restrictive
        // policy rather than bypassing a server's disabled-provider setting.
        return knownPolicy ??
            const WeatherGatewayPolicy(
              supported: false,
              directAllowed: _allowDirect,
            );
      }
    },
    gateway: (location, language, timeout) async {
      final cancel = CancelToken();
      final deadline = Timer(timeout, () => cancel.cancel('weather timeout'));
      try {
        final response = await appDio.post<Map<String, dynamic>>(
          '/weather/snapshot',
          data: {
            'latitude': location.latitude,
            'longitude': location.longitude,
            if (location.countryCode != null)
              'country_code': location.countryCode!.toUpperCase(),
            'language': language,
          },
          options: Options(receiveTimeout: timeout, sendTimeout: timeout),
          cancelToken: cancel,
        );
        return WeatherSnapshot.fromJson(response.data ?? {});
      } on DioException catch (error) {
        final response = error.response;
        if (response != null) {
          final seconds =
              int.tryParse(response.headers.value('retry-after') ?? '') ?? 60;
          throw WeatherGatewayFailure(
            directAllowed:
                response.headers.value('x-weather-direct-fallback') == '1',
            retryAfter: Duration(seconds: seconds.clamp(1, 86400)),
          );
        }
        rethrow;
      } finally {
        deadline.cancel();
      }
    },
    direct: (location, language, timeout) async {
      final cancel = CancelToken();
      final deadline = Timer(timeout, () => cancel.cancel('weather timeout'));
      try {
        return await OpenMeteoWeatherAdapter(
          external,
          endpoint: _directEndpoint,
        ).fetch(location, cancelToken: cancel);
      } finally {
        deadline.cancel();
      }
    },
  );
});

// Preserve the FutureProvider override contract used by homepage previews/tests.
// A private stream carries stale-while-refresh updates into the public provider.
final _weatherStreamProvider = StreamProvider.autoDispose<WeatherSnapshot>((
  ref,
) async* {
  final locationFuture = ref.watch(weatherLocationProvider.future);
  final language = ref.watch(weatherLanguageProvider);
  final repository = ref.watch(weatherRepositoryProvider);
  final location = await locationFuture;
  yield* repository.watch(location, language);
});
final weatherSnapshotProvider = FutureProvider.autoDispose<WeatherSnapshot>((
  ref,
) async {
  final current = ref.watch(_weatherStreamProvider);
  if (current.hasError) {
    Error.throwWithStackTrace(
      current.error!,
      current.stackTrace ?? StackTrace.current,
    );
  }
  if (current.hasValue) return current.requireValue;
  return ref.watch(_weatherStreamProvider.future);
});

Future<void> clearWeatherCache(WidgetRef ref) async {
  await ref.read(weatherRepositoryProvider).cache.clearAllScopes();
  await ref.read(sharedPreferencesProvider).remove(_lastLocationKey);
  ref.invalidate(weatherLocationProvider);
  ref.invalidate(_weatherStreamProvider);
}

void refreshWeather(WidgetRef ref) {
  ref.invalidate(weatherLocationProvider);
  ref.invalidate(_weatherStreamProvider);
  ref.invalidate(weatherSnapshotProvider);
}
