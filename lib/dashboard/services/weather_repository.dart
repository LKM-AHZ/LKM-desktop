import 'dart:async';
import 'package:island/dashboard/data/weather_cache.dart';
import 'package:island/dashboard/models/weather.dart';
import 'package:island/dashboard/models/weather_location.dart';

class WeatherFetchException implements Exception {
  const WeatherFetchException();
  @override
  String toString() => 'weatherSourcesUnavailable';
}

class WeatherGatewayFailure implements Exception {
  const WeatherGatewayFailure({
    required this.directAllowed,
    this.retryAfter = const Duration(minutes: 1),
  });
  final bool directAllowed;
  final Duration retryAfter;
}

class WeatherGatewayPolicy {
  const WeatherGatewayPolicy({
    required this.supported,
    required this.directAllowed,
  });
  final bool supported, directAllowed;
}

typedef WeatherLoader =
    Future<WeatherSnapshot> Function(
      WeatherLocation location,
      String language,
      Duration timeout,
    );

class WeatherRepository {
  WeatherRepository({
    required this.cache,
    required this.policy,
    required this.gateway,
    required this.direct,
    DateTime Function()? clock,
  }) : clock = clock ?? (() => DateTime.now().toUtc());
  final WeatherCache cache;
  final Future<WeatherGatewayPolicy> Function() policy;
  final WeatherLoader gateway, direct;
  final DateTime Function() clock;
  final _flights = <String, Future<WeatherSnapshot>>{};
  final _retryAfter = <String, DateTime>{};
  DateTime? _gatewayRetryAfter;
  DateTime? _directRetryAfter;
  String key(WeatherLocation location, String language) =>
      '${location.cacheKey}:$language:24h-7d';
  WeatherSnapshot? cached(WeatherLocation location, String language) =>
      cache.read(key(location, language), clock());

  WeatherSnapshot _label(WeatherSnapshot data, WeatherLocation location) =>
      WeatherSnapshot.fromJson({
        ...data.toJson(),
        'location_label': location.label,
        'location_source': location.source,
        'country_code': location.countryCode,
      });

  Stream<WeatherSnapshot> watch(WeatherLocation location, String language) {
    late StreamController<WeatherSnapshot> controller;
    Timer? timer;
    var active = true, busy = false;
    Future<void> refresh() async {
      if (!active || busy) return;
      busy = true;
      final saved = cached(location, language);
      if (saved != null && active) {
        controller.add(_label(saved.forDisplay(clock()), location));
      }
      try {
        final result = await fetch(location, language);
        if (active) controller.add(result);
      } catch (error, stack) {
        final fallback = cached(location, language);
        if (active) {
          if (fallback != null) {
            controller.add(_label(fallback.forDisplay(clock()), location));
          } else {
            controller.addError(error, stack);
          }
        }
      } finally {
        busy = false;
      }
    }

    controller = StreamController<WeatherSnapshot>(
      onListen: () {
        unawaited(refresh());
        timer = Timer.periodic(
          const Duration(minutes: 1),
          (_) => unawaited(refresh()),
        );
      },
      onCancel: () {
        active = false;
        timer?.cancel();
      },
    );
    return controller.stream;
  }

  Future<WeatherSnapshot> fetch(
    WeatherLocation location,
    String language,
  ) async {
    if (!location.valid) throw ArgumentError('weather coordinates');
    _retryAfter.removeWhere((_, expiry) => !expiry.isAfter(clock()));
    final cacheKey = key(location, language), now = clock();
    final saved = cached(location, language);
    if (saved != null && saved.freshAt(now)) {
      return _label(saved.forDisplay(now), location);
    }
    if (_retryAfter[cacheKey]?.isAfter(now) == true) {
      if (saved != null) return _label(saved.forDisplay(now), location);
      throw const WeatherFetchException();
    }
    var future = _flights[cacheKey];
    if (future == null) {
      future = _load(location, language, cacheKey);
      _flights[cacheKey] = future;
    }
    try {
      return _label((await future).forDisplay(clock()), location);
    } finally {
      if (identical(_flights[cacheKey], future)) _flights.remove(cacheKey);
    }
  }

  Future<WeatherSnapshot> _load(
    WeatherLocation location,
    String language,
    String cacheKey,
  ) async {
    final revision = cache.revision;
    final elapsed = Stopwatch()..start();
    Duration remaining() => const Duration(seconds: 8) - elapsed.elapsed;
    final rules = await policy().timeout(
      const Duration(milliseconds: 1500),
      onTimeout: () =>
          const WeatherGatewayPolicy(supported: false, directAllowed: false),
    );
    WeatherSnapshot? result;
    try {
      if (rules.supported && !(_gatewayRetryAfter?.isAfter(clock()) ?? false)) {
        try {
          result = await gateway(
            location,
            language,
            remaining(),
          ).timeout(remaining());
        } on Exception catch (error) {
          final retry = error is WeatherGatewayFailure
              ? error.retryAfter
              : const Duration(minutes: 1);
          _gatewayRetryAfter = clock().add(retry);
          if (error is WeatherGatewayFailure && !error.directAllowed) {
            _directRetryAfter = clock().add(retry);
          }
        }
      }
      // An unavailable gateway uses an existing cache before spending on direct
      // fallback. Providers absent on old servers are handled by policy().
      final saved = cached(location, language);
      if (result == null && saved != null) return saved;
      if (result == null &&
          rules.directAllowed &&
          !(_directRetryAfter?.isAfter(clock()) ?? false) &&
          remaining() > Duration.zero) {
        result = await direct(
          location,
          language,
          remaining(),
        ).timeout(remaining());
      }
      if (result == null || !result.usableAt(clock())) {
        throw const WeatherFetchException();
      }
      if (result.temperature == null &&
          result.hourly.isEmpty &&
          result.daily.isEmpty) {
        throw const FormatException('weather empty snapshot');
      }
      await cache.write(cacheKey, result, clock(), expectedRevision: revision);
      _retryAfter.remove(cacheKey);
      return result;
    } on Exception {
      _retryAfter[cacheKey] = clock().add(const Duration(minutes: 1));
      final saved = cached(location, language);
      if (saved != null) return saved;
      rethrow;
    }
  }
}
