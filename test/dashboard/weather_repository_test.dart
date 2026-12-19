import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/dashboard/pods/weather.dart';
import 'package:island/dashboard/data/weather_cache.dart';
import 'package:island/dashboard/models/weather.dart';
import 'package:island/dashboard/models/weather_location.dart';
import 'package:island/dashboard/services/open_meteo_weather.dart';
import 'package:island/dashboard/services/weather_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _beijing = WeatherLocation(
  latitude: 39.92,
  longitude: 116.41,
  label: '北京',
  source: 'ip',
  countryCode: 'CN',
);
final _now = DateTime.utc(2026, 12, 19, 3);

WeatherSnapshot _snapshot({DateTime? at, String provider = 'open-meteo'}) {
  at ??= _now;
  return WeatherSnapshot.fromJson({
    'schema_version': 1,
    'latitude': 39.9,
    'longitude': 116.4,
    'timezone': 'Asia/Shanghai',
    'provider_id': provider,
    'attributions': [
      {'name': provider, 'url': 'https://example.com/'},
    ],
    'licence_url': 'https://example.com/licence',
    'temperature': 0,
    'weather_code': 0,
    'observed_at': at.toIso8601String(),
    'fetched_at': at.toIso8601String(),
    'current_expires_at': at.add(const Duration(minutes: 20)).toIso8601String(),
    'current_stale_until': at.add(const Duration(hours: 2)).toIso8601String(),
    'forecast_expires_at': at.add(const Duration(hours: 1)).toIso8601String(),
    'forecast_stale_until': at.add(const Duration(hours: 6)).toIso8601String(),
    'hourly': [
      {
        'time': _now.add(const Duration(hours: 1)).toIso8601String(),
        'temperature': 12,
        'weather_code': 2,
      },
    ],
    'daily': [
      {'date': '2026-12-19', 'weather_code': 2, 'temp_max': 20, 'temp_min': 10},
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WeatherCache cache;
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cache = WeatherCache(prefs, 'http://weather.test');
  });
  WeatherRepository repository({
    WeatherLoader? gateway,
    WeatherLoader? direct,
    bool supported = true,
    bool directAllowed = true,
  }) => WeatherRepository(
    cache: cache,
    clock: () => _now,
    policy: () async => WeatherGatewayPolicy(
      supported: supported,
      directAllowed: directAllowed,
    ),
    gateway: gateway ?? (_, _, _) async => _snapshot(),
    direct: direct ?? (_, _, _) async => _snapshot(),
  );

  test('roundtrip preserves nulls, true zero, source and timezone', () {
    final value = WeatherSnapshot.fromJson(
      jsonDecode(jsonEncode(_snapshot().toJson())) as Map<String, dynamic>,
    );
    expect(value.temperature, 0);
    expect(value.humidity, isNull);
    expect(value.isDay, isNull);
    expect(value.daily.single.precipitationProbability, isNull);
    expect(value.condition, WeatherCondition.clear);
    expect(value.localTime(_now).hour, 11);
    expect(value.attributions.single.name, 'open-meteo');
  });
  test('unknown provider codes never become sunny', () {
    final value = WeatherSnapshot.fromJson({
      ..._snapshot().toJson(),
      'weather_code': 999,
    });
    expect(value.weatherCode, -1);
    expect(value.condition, WeatherCondition.unknown);
  });
  test('current expires at two hours while forecast survives up to six', () {
    final old = _snapshot(at: _now.subtract(const Duration(hours: 3)));
    final display = old.forDisplay(_now);
    expect(display.temperature, isNull);
    expect(display.weatherCode, -1);
    expect(display.daily, isNotEmpty);
    expect(old.temperature, 0);
    expect(old.usableAt(_now.add(const Duration(hours: 4))), isFalse);
  });
  test('past daily forecasts are removed using location calendar date', () {
    final at = DateTime.utc(2026, 12, 19, 17);
    final value = _snapshot(at: at).forDisplay(at);
    expect(value.daily, isEmpty); // Beijing is already December 20.
  });
  test('CN requires country confirmation and grids stay region separated', () {
    expect(_beijing.region, 'cn');
    const unknown = WeatherLocation(
      latitude: 39.92,
      longitude: 116.41,
      label: '?',
      source: 'device',
    );
    const mongolia = WeatherLocation(
      latitude: 47.9,
      longitude: 106.9,
      label: 'Ulaanbaatar',
      source: 'manual',
      countryCode: 'MN',
    );
    expect(unknown.region, 'global');
    expect(mongolia.region, 'global');
    expect(unknown.cacheKey, isNot(_beijing.cacheKey));
  });
  test(
    'cache persists across repository construction and is bounded',
    () async {
      final value = _snapshot();
      for (var i = 0; i < 12; i++) {
        await cache.write('city$i', value, _now);
      }
      final reopened = WeatherCache(prefs, 'http://weather.test');
      expect(reopened.read('city0', _now), isNull);
      expect(reopened.read('city11', _now)?.temperature, 0);
      expect(
        WeatherCache(prefs, 'http://another.test').read('city11', _now),
        isNull,
      );
      expect(
        reopened.read('city11', _now.add(const Duration(hours: 7))),
        isNull,
      );
    },
  );
  test('corrupt cache is discarded', () async {
    await prefs.setString(
      'weather_cache_v1:${Uri.encodeComponent('http://weather.test')}',
      'broken',
    );
    expect(cache.read('anything', _now), isNull);
    await cache.write('good', _snapshot(), _now);
    expect(cache.read('good', _now), isNotNull);
  });
  test(
    'same grid concurrent requests fetch once but retain each caller label',
    () async {
      final pending = Completer<WeatherSnapshot>();
      var calls = 0;
      final repo = repository(
        gateway: (_, _, _) {
          calls++;
          return pending.future;
        },
      );
      const other = WeatherLocation(
        latitude: 39.921,
        longitude: 116.411,
        label: '另一个地点',
        source: 'manual',
        countryCode: 'CN',
      );
      final one = repo.fetch(_beijing, 'zh'), two = repo.fetch(other, 'zh');
      await Future<void>.delayed(Duration.zero);
      pending.complete(_snapshot());
      final results = await Future.wait([one, two]);
      expect(calls, 1);
      expect(results[0].locationLabel, '北京');
      expect(results[1].locationLabel, '另一个地点');
      await repo.fetch(_beijing, 'zh');
      expect(calls, 1);
    },
  );
  test('old server uses direct and known disabled policy never does', () async {
    var calls = 0;
    final old = repository(
      supported: false,
      direct: (_, _, _) async {
        calls++;
        return _snapshot();
      },
    );
    expect((await old.fetch(_beijing, 'zh')).providerId, 'open-meteo');
    expect(calls, 1);
    await cache.clear();
    final disabled = repository(
      supported: false,
      directAllowed: false,
      direct: (_, _, _) async {
        calls++;
        return _snapshot();
      },
    );
    await expectLater(
      disabled.fetch(_beijing, 'zh'),
      throwsA(isA<WeatherFetchException>()),
    );
    expect(calls, 1);
  });
  test('gateway failure uses stale data before direct requests', () async {
    var directCalls = 0;
    final repo = repository(
      gateway: (_, _, _) async => throw const FormatException('offline'),
      direct: (_, _, _) async {
        directCalls++;
        return _snapshot();
      },
    );
    await cache.write(
      repo.key(_beijing, 'zh'),
      _snapshot(at: _now.subtract(const Duration(minutes: 30))),
      _now,
    );
    final value = await repo.fetch(_beijing, 'zh');
    expect(value.fetchedAt, _now.subtract(const Duration(minutes: 30)));
    expect(directCalls, 0);
  });
  test(
    'expired cache does not mask unavailable sources and failures cool down',
    () async {
      var calls = 0;
      final repo = repository(
        supported: false,
        direct: (_, _, _) async {
          calls++;
          throw const FormatException('offline');
        },
      );
      await cache.write(
        repo.key(_beijing, 'zh'),
        _snapshot(at: _now.subtract(const Duration(hours: 7))),
        _now,
      );
      await expectLater(repo.fetch(_beijing, 'zh'), throwsFormatException);
      await expectLater(
        repo.fetch(_beijing, 'zh'),
        throwsA(isA<WeatherFetchException>()),
      );
      expect(calls, 1);
    },
  );
  test(
    'watch emits cached weather immediately and then refreshed source',
    () async {
      final pending = Completer<WeatherSnapshot>();
      final repo = repository(gateway: (_, _, _) => pending.future);
      await cache.write(
        repo.key(_beijing, 'zh'),
        _snapshot(at: _now.subtract(const Duration(minutes: 30))),
        _now,
      );
      final events = <WeatherSnapshot>[];
      final sub = repo.watch(_beijing, 'zh').listen(events.add);
      await Future<void>.delayed(Duration.zero);
      expect(events.single.providerId, 'open-meteo');
      pending.complete(_snapshot(provider: 'qweather'));
      await Future<void>.delayed(Duration.zero);
      expect(events.last.providerId, 'qweather');
      expect(events.last.attributions.single.name, 'qweather');
      await sub.cancel();
    },
  );
  test(
    'direct adapter handles null series and UTC instants without client timezone',
    () {
      final stamp = _now.millisecondsSinceEpoch ~/ 1000;
      final value = decodeOpenMeteo({
        'latitude': 39.9,
        'longitude': 116.4,
        'timezone': 'Asia/Shanghai',
        'current': {'time': stamp, 'temperature_2m': 0, 'weather_code': 999},
        'hourly': {
          'time': [stamp],
          'temperature_2m': [null],
        },
        'daily': {
          'time': [
            DateTime.utc(2026, 12, 18, 16).millisecondsSinceEpoch ~/ 1000,
          ],
        },
      }, now: _now);
      expect(value.humidity, isNull);
      expect(value.hourly.single.temperature, isNull);
      expect(value.weatherCode, -1);
      expect(value.daily.single.date, DateTime.utc(2026, 12, 19));
      expect(value.daily.single.tempMax, isNull);
    },
  );
  test(
    'gateway rate or budget rejection never bypasses through direct fallback',
    () async {
      var directCalls = 0;
      final repo = repository(
        gateway: (_, _, _) async =>
            throw const WeatherGatewayFailure(directAllowed: false),
        direct: (_, _, _) async {
          directCalls++;
          return _snapshot();
        },
      );
      await expectLater(
        repo.fetch(_beijing, 'zh'),
        throwsA(isA<WeatherFetchException>()),
      );
      await expectLater(
        repo.fetch(_beijing, 'en'),
        throwsA(isA<WeatherFetchException>()),
      );
      expect(directCalls, 0);
    },
  );
  test(
    'a request started before cache clear cannot resurrect location data',
    () async {
      final pending = Completer<WeatherSnapshot>();
      final repo = repository(gateway: (_, _, _) => pending.future);
      final future = repo.fetch(_beijing, 'zh');
      await Future<void>.delayed(Duration.zero);
      await cache.clear();
      pending.complete(_snapshot());
      await future;
      expect(repo.cached(_beijing, 'zh'), isNull);
    },
  );
  test('public provider carries cached and refreshed stream data without a second fetch', () async {
    final pending=Completer<WeatherSnapshot>();
    var calls=0;
    final repo=repository(gateway:(_,_,_){calls++;return pending.future;});
    await cache.write(repo.key(_beijing,'zh'),_snapshot(at:_now.subtract(const Duration(minutes:30))),_now);
    final container=ProviderContainer(overrides:[
      weatherLocationProvider.overrideWith((ref) async=>_beijing),
      weatherLanguageProvider.overrideWithValue('zh'),
      weatherRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    final sub=container.listen(weatherSnapshotProvider,(_,_){});
    expect((await container.read(weatherSnapshotProvider.future)).providerId,'open-meteo');
    pending.complete(_snapshot(provider:'qweather'));
    await Future<void>.delayed(const Duration(milliseconds:20));
    expect(container.read(weatherSnapshotProvider).requireValue.providerId,'qweather');
    expect(calls,1);
    sub.close();
  });

}
