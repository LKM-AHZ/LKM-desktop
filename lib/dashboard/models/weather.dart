import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const weatherMetricFields = [
  'temperature',
  'apparent_temperature',
  'humidity',
  'wind_speed',
  'wind_direction',
  'wind_gusts',
  'precipitation',
  'pressure',
  'cloud_cover',
];
bool _timezoneReady = false;
DateTime weatherLocalTime(DateTime value, String zone) {
  if (!_timezoneReady) {
    tzdata.initializeTimeZones();
    _timezoneReady = true;
  }
  try {
    return tz.TZDateTime.from(value.toUtc(), tz.getLocation(zone));
  } on tz.LocationNotFoundException {
    return value.toUtc();
  }
}

double? weatherNumber(Object? value) {
  final n = value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');
  return n != null && n.isFinite ? n : null;
}

DateTime? weatherDate(Object? value) {
  if (value is! String) return null;
  // Instants must carry an offset; date-only forecast labels are parsed separately.
  if (!RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) return null;
  return DateTime.tryParse(value)?.toUtc();
}

int canonicalWeatherCode(Object? value) {
  final code = weatherNumber(value);
  return const {
        0,
        1,
        2,
        3,
        45,
        48,
        51,
        53,
        55,
        56,
        57,
        61,
        63,
        65,
        66,
        67,
        71,
        73,
        75,
        77,
        80,
        81,
        82,
        85,
        86,
        95,
        96,
        99,
      }.contains(code)
      ? code!.toInt()
      : -1;
}

enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  rain,
  snow,
  showers,
  snowShowers,
  thunderstorm,
  hail,
  unknown;

  static WeatherCondition fromCode(int code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 || 56 || 57 => drizzle,
    61 || 63 || 65 || 66 || 67 => rain,
    71 || 73 || 75 || 77 => snow,
    80 || 81 || 82 => showers,
    85 || 86 => snowShowers,
    95 => thunderstorm,
    96 || 99 => hail,
    _ => unknown,
  };
}

class WeatherAttribution {
  const WeatherAttribution(this.name, this.url);
  final String name, url;
  factory WeatherAttribution.fromJson(Map<String, dynamic> j) =>
      WeatherAttribution(j['name'] as String, j['url'] as String);
  Map<String, dynamic> toJson() => {'name': name, 'url': url};
}

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.latitude,
    required this.longitude,
    required this.locationLabel,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.windGusts,
    required this.precipitation,
    required this.pressure,
    required this.cloudCover,
    required this.weatherCode,
    required this.isDay,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    this.observedAt,
    this.timezone = 'UTC',
    this.providerId = 'open-meteo',
    this.attributions = const [
      WeatherAttribution('Open-Meteo.com', 'https://open-meteo.com/'),
    ],
    this.licenceUrl = 'https://open-meteo.com/en/licence',
    this.currentExpiresAt,
    this.currentStaleUntil,
    this.forecastExpiresAt,
    this.forecastStaleUntil,
    this.locationSource = 'unknown',
    this.countryCode,
  });

  final double latitude;
  final double longitude;
  final String locationLabel;
  final double? temperature;
  final double? apparentTemperature;
  final double? humidity;
  final double? windSpeed;
  final double? windDirection;
  final double? windGusts;
  final double? precipitation;
  final double? pressure;
  final double? cloudCover;
  final int weatherCode;
  final bool? isDay;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;
  final DateTime? observedAt;
  final String timezone;
  final String providerId;
  final List<WeatherAttribution> attributions;
  final String licenceUrl;
  final DateTime? currentExpiresAt, currentStaleUntil;
  final DateTime? forecastExpiresAt, forecastStaleUntil;
  final String locationSource;
  final String? countryCode;

  WeatherCondition get condition => WeatherCondition.fromCode(weatherCode);
  Set<String> get availableMetrics => {
    for (final entry in <String,double?>{
      'temperature':temperature,'apparent_temperature':apparentTemperature,
      'humidity':humidity,'wind_speed':windSpeed,'wind_direction':windDirection,
      'wind_gusts':windGusts,'precipitation':precipitation,'pressure':pressure,
      'cloud_cover':cloudCover,
    }.entries)
      if(entry.value?.isFinite == true) entry.key,
  };
  DateTime get currentExpiry =>
      currentExpiresAt ?? fetchedAt.add(const Duration(minutes: 20));
  DateTime get currentLimit =>
      currentStaleUntil ??
      (observedAt ?? fetchedAt).add(const Duration(hours: 2));
  DateTime get forecastExpiry =>
      forecastExpiresAt ?? fetchedAt.add(const Duration(hours: 1));
  DateTime get forecastLimit =>
      forecastStaleUntil ?? fetchedAt.add(const Duration(hours: 6));
  bool freshAt(DateTime now) =>
      now.isBefore(currentExpiry) && now.isBefore(forecastExpiry);
  bool usableAt(DateTime now) =>
      now.isBefore(currentLimit) || now.isBefore(forecastLimit);
  bool get isStale => !freshAt(DateTime.now().toUtc());
  DateTime localTime(DateTime value) => weatherLocalTime(value, timezone);

  WeatherSnapshot forDisplay(DateTime now) {
    final data = toJson();
    if (!now.isBefore(currentLimit)) {
      for (final field in weatherMetricFields) {
        data[field] = null;
      }
      data['weather_code'] = -1;
      data['is_day'] = null;
    }
    final localNow = localTime(now);
    final today = DateTime.utc(localNow.year, localNow.month, localNow.day);
    data['hourly'] = now.isBefore(forecastLimit)
        ? hourly
              .where(
                (h) => !h.time.isBefore(now.subtract(const Duration(hours: 1))),
              )
              .map((h) => h.toJson())
              .toList()
        : <Object>[];
    data['daily'] = now.isBefore(forecastLimit)
        ? daily
              .where((d) => !d.date.isBefore(today))
              .map((d) => d.toJson())
              .toList()
        : <Object>[];
    return WeatherSnapshot.fromJson(data);
  }

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    if (json['schema_version'] != 1) {
      throw const FormatException('weather schema');
    }
    final fetched = weatherDate(json['fetched_at']);
    if (fetched == null) throw const FormatException('weather fetched_at');
    return WeatherSnapshot(
      latitude:
          weatherNumber(json['latitude']) ??
          (throw const FormatException('weather latitude')),
      longitude:
          weatherNumber(json['longitude']) ??
          (throw const FormatException('weather longitude')),
      locationLabel: json['location_label'] as String? ?? '',
      temperature: weatherNumber(json['temperature']),
      apparentTemperature: weatherNumber(json['apparent_temperature']),
      humidity: weatherNumber(json['humidity']),
      windSpeed: weatherNumber(json['wind_speed']),
      windDirection: weatherNumber(json['wind_direction']),
      windGusts: weatherNumber(json['wind_gusts']),
      precipitation: weatherNumber(json['precipitation']),
      pressure: weatherNumber(json['pressure']),
      cloudCover: weatherNumber(json['cloud_cover']),
      weatherCode: canonicalWeatherCode(json['weather_code']),
      isDay: json['is_day'] as bool?,
      hourly: (json['hourly'] as List? ?? [])
          .map(
            (h) => HourlyForecast.fromJson(Map<String, dynamic>.from(h as Map)),
          )
          .toList(),
      daily: (json['daily'] as List? ?? [])
          .map(
            (d) => DailyForecast.fromJson(Map<String, dynamic>.from(d as Map)),
          )
          .toList(),
      fetchedAt: fetched,
      observedAt: weatherDate(json['observed_at']),
      timezone: json['timezone'] as String? ?? 'UTC',
      providerId: json['provider_id'] as String? ?? 'unknown',
      attributions: (json['attributions'] as List? ?? [])
          .map(
            (a) => WeatherAttribution.fromJson(
              Map<String, dynamic>.from(a as Map),
            ),
          )
          .toList(),
      licenceUrl: json['licence_url'] as String? ?? '',
      currentExpiresAt: weatherDate(json['current_expires_at']),
      currentStaleUntil: weatherDate(json['current_stale_until']),
      forecastExpiresAt: weatherDate(json['forecast_expires_at']),
      forecastStaleUntil: weatherDate(json['forecast_stale_until']),
      countryCode: json['country_code'] as String?,
      locationSource: json['location_source'] as String? ?? 'unknown',
    );
  }

  Map<String, dynamic> toJson() => {
    'schema_version': 1,
    'latitude': latitude,
    'longitude': longitude,
    'location_label': locationLabel,
    'temperature': temperature,
    'apparent_temperature': apparentTemperature,
    'humidity': humidity,
    'wind_speed': windSpeed,
    'wind_direction': windDirection,
    'wind_gusts': windGusts,
    'precipitation': precipitation,
    'pressure': pressure,
    'cloud_cover': cloudCover,
    'weather_code': weatherCode,
    'is_day': isDay,
    'hourly': hourly.map((h) => h.toJson()).toList(),
    'daily': daily.map((d) => d.toJson()).toList(),
    'fetched_at': fetchedAt.toUtc().toIso8601String(),
    'observed_at': observedAt?.toUtc().toIso8601String(),
    'timezone': timezone,
    'provider_id': providerId,
    'attributions': attributions.map((a) => a.toJson()).toList(),
    'licence_url': licenceUrl,
    'current_expires_at': currentExpiry.toUtc().toIso8601String(),
    'current_stale_until': currentLimit.toUtc().toIso8601String(),
    'forecast_expires_at': forecastExpiry.toUtc().toIso8601String(),
    'forecast_stale_until': forecastLimit.toUtc().toIso8601String(),
    'location_source': locationSource,
    'country_code': countryCode,
  };
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.isDay,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> j) => HourlyForecast(
    time:
        weatherDate(j['time']) ?? (throw const FormatException('weather hour')),
    temperature: weatherNumber(j['temperature']),
    weatherCode: canonicalWeatherCode(j['weather_code']),
    precipitationProbability: weatherNumber(j['precipitation_probability']),
    isDay: j['is_day'] as bool?,
  );
  Map<String, dynamic> toJson() => {
    'time': time.toUtc().toIso8601String(),
    'temperature': temperature,
    'weather_code': weatherCode,
    'precipitation_probability': precipitationProbability,
    'is_day': isDay,
  };
  final DateTime time;
  final double? temperature;
  final int weatherCode;
  final double? precipitationProbability;
  final bool? isDay;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.precipitationProbability,
    required this.precipitationSum,
    required this.uvIndexMax,
    required this.windSpeedMax,
    this.sunrise,
    this.sunset,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> j) => DailyForecast(
    // Forecast dates are location calendar labels, not device-local instants.
    date: _forecastDate(j['date'] as String),
    weatherCode: canonicalWeatherCode(j['weather_code']),
    tempMax: weatherNumber(j['temp_max']),
    tempMin: weatherNumber(j['temp_min']),
    precipitationProbability: weatherNumber(j['precipitation_probability']),
    precipitationSum: weatherNumber(j['precipitation_sum']),
    uvIndexMax: weatherNumber(j['uv_index_max']),
    windSpeedMax: weatherNumber(j['wind_speed_max']),
    sunrise: weatherDate(j['sunrise']),
    sunset: weatherDate(j['sunset']),
  );
  Map<String, dynamic> toJson() => {
    'date':
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    'weather_code': weatherCode,
    'temp_max': tempMax,
    'temp_min': tempMin,
    'precipitation_probability': precipitationProbability,
    'precipitation_sum': precipitationSum,
    'uv_index_max': uvIndexMax,
    'wind_speed_max': windSpeedMax,
    'sunrise': sunrise?.toUtc().toIso8601String(),
    'sunset': sunset?.toUtc().toIso8601String(),
  };
  final DateTime date;
  final int weatherCode;
  final double? tempMax;
  final double? tempMin;
  final double? precipitationProbability;
  final double? precipitationSum;
  final double? uvIndexMax;
  final double? windSpeedMax;
  final DateTime? sunrise;
  final DateTime? sunset;
}

DateTime _forecastDate(String value) {
  final parsed = DateTime.parse(value);
  return DateTime.utc(parsed.year, parsed.month, parsed.day);
}
