import 'package:dio/dio.dart';
import 'package:island/dashboard/models/weather.dart';
import 'package:island/dashboard/models/weather_location.dart';

/// Legacy-server fallback. Shared/licensed API credentials are never shipped here.
class OpenMeteoWeatherAdapter {
  OpenMeteoWeatherAdapter(
    this.dio, {
    this.endpoint = 'https://api.open-meteo.com/v1/forecast',
  });
  final Dio dio;
  final String endpoint;
  Future<WeatherSnapshot> fetch(
    WeatherLocation location, {
    CancelToken? cancelToken,
  }) async {
    final result = await dio.get<Map<String, dynamic>>(
      endpoint,
      cancelToken: cancelToken,
      queryParameters: {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'timezone': 'auto',
        'timeformat': 'unixtime',
        'temperature_unit': 'celsius',
        'wind_speed_unit': 'kmh',
        'forecast_days': 7,
        'forecast_hours': 24,
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,wind_direction_10m,wind_gusts_10m,precipitation,pressure_msl,cloud_cover,weather_code,is_day',
        'hourly':
            'temperature_2m,weather_code,precipitation_probability,is_day',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,precipitation_sum,uv_index_max,wind_speed_10m_max,sunrise,sunset',
      },
    );
    return decodeOpenMeteo(result.data ?? {});
  }
}

WeatherSnapshot decodeOpenMeteo(Map<String, dynamic> data, {DateTime? now}) {
  if (data['error'] == true) {
    throw const FormatException('weather upstream error');
  }
  now ??= DateTime.now().toUtc();
  final c = Map<String, dynamic>.from(data['current'] as Map);
  DateTime? stamp(Object? v) {
    final n = weatherNumber(v);
    return n == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((n * 1000).round(), isUtc: true);
  }

  final zone = data['timezone'] as String;
  final observed = stamp(c['time']);
  final anchor = observed != null && observed.isBefore(now) ? observed : now;
  final h = Map<String, dynamic>.from(data['hourly'] as Map? ?? {}),
      d = Map<String, dynamic>.from(data['daily'] as Map? ?? {});
  double? series(Map<String, dynamic> b, String k, int i) {
    final list = b[k] as List? ?? [];
    return i < list.length ? weatherNumber(list[i]) : null;
  }

  final hourly = <HourlyForecast>[];
  for (var i = 0; i < (h['time'] as List? ?? []).length; i++) {
    final time = stamp((h['time'] as List)[i]);
    if (time == null) continue;
    final flag = series(h, 'is_day', i);
    hourly.add(
      HourlyForecast(
        time: time,
        temperature: series(h, 'temperature_2m', i),
        weatherCode: canonicalWeatherCode(series(h, 'weather_code', i)),
        precipitationProbability: series(h, 'precipitation_probability', i),
        isDay: flag == null ? null : flag == 1,
      ),
    );
  }
  final daily = <DailyForecast>[];
  for (var i = 0; i < (d['time'] as List? ?? []).length; i++) {
    final time = stamp((d['time'] as List)[i]);
    if (time == null) continue;
    final date = weatherLocalTime(time, zone);
    daily.add(
      DailyForecast(
        date: DateTime.utc(date.year, date.month, date.day),
        weatherCode: canonicalWeatherCode(series(d, 'weather_code', i)),
        tempMax: series(d, 'temperature_2m_max', i),
        tempMin: series(d, 'temperature_2m_min', i),
        precipitationProbability: series(d, 'precipitation_probability_max', i),
        precipitationSum: series(d, 'precipitation_sum', i),
        uvIndexMax: series(d, 'uv_index_max', i),
        windSpeedMax: series(d, 'wind_speed_10m_max', i),
        sunrise: stamp(series(d, 'sunrise', i)),
        sunset: stamp(series(d, 'sunset', i)),
      ),
    );
  }
  return WeatherSnapshot(
    latitude: (data['latitude'] as num).toDouble(),
    longitude: (data['longitude'] as num).toDouble(),
    locationLabel: '',
    timezone: zone,
    temperature: weatherNumber(c['temperature_2m']),
    apparentTemperature: weatherNumber(c['apparent_temperature']),
    humidity: weatherNumber(c['relative_humidity_2m']),
    windSpeed: weatherNumber(c['wind_speed_10m']),
    windDirection: weatherNumber(c['wind_direction_10m']),
    windGusts: weatherNumber(c['wind_gusts_10m']),
    precipitation: weatherNumber(c['precipitation']),
    pressure: weatherNumber(c['pressure_msl']),
    cloudCover: weatherNumber(c['cloud_cover']),
    weatherCode: canonicalWeatherCode(c['weather_code']),
    isDay: c['is_day'] == null ? null : c['is_day'] == 1,
    observedAt: observed,
    fetchedAt: now,
    currentExpiresAt: anchor.add(const Duration(minutes: 20)),
    currentStaleUntil: anchor.add(const Duration(hours: 2)),
    forecastExpiresAt: now.add(const Duration(hours: 1)),
    forecastStaleUntil: now.add(const Duration(hours: 6)),
    hourly: hourly,
    daily: daily,
  );
}
