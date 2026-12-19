import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/models/weather_location.dart';

class WeatherLocationException implements Exception {
  const WeatherLocationException(this.messageKey);
  final String messageKey;
  @override
  String toString() => messageKey;
}

class WeatherLocationService {
  WeatherLocationService(this.dio);
  final Dio dio;

  Future<WeatherLocation> resolve({required bool ipOnly}) async {
    if (!ipOnly) {
      try {
        return await device().timeout(const Duration(seconds: 8));
      } on Exception {
        /* Platform, permission and timeout failures fall back to IP. */
      }
    }
    return ip();
  }

  Future<WeatherLocation> ip() async {
    final response = await dio.get<Map<String, dynamic>>(kGeoIpUrl);
    final data = response.data ?? {};
    final lat = double.tryParse('${data['latitude']}');
    final lon = double.tryParse('${data['longitude']}');
    if (lat == null || lon == null) {
      throw const WeatherLocationException('weatherIpLocationEmpty');
    }
    final parts = [
      data['city'],
      data['region'],
      data['country'],
    ].whereType<String>().where((s) => s.trim().isNotEmpty);
    final country = data['country_code']?.toString().toUpperCase();
    final result = WeatherLocation(
      latitude: lat,
      longitude: lon,
      label: parts.isEmpty
          ? '${lat.toStringAsFixed(2)}°, ${lon.toStringAsFixed(2)}°'
          : parts.join(', '),
      source: 'ip',
      countryCode: country != null && RegExp(r'^[A-Z]{2}$').hasMatch(country)
          ? country
          : null,
    );
    if (!result.valid) {
      throw const WeatherLocationException('weatherIpLocationEmpty');
    }
    return result;
  }

  Future<WeatherLocation> device() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const WeatherLocationException('weatherLocationDisabled');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const WeatherLocationException('weatherLocationDenied');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
    var label =
        '${position.latitude.toStringAsFixed(2)}°, ${position.longitude.toStringAsFixed(2)}°';
    String? country;
    if (!kIsWeb &&
            {
              TargetPlatform.android,
              TargetPlatform.iOS,
              TargetPlatform.macOS,
            }.contains(defaultTargetPlatform) ||
        (!kIsWeb && defaultTargetPlatform.name == 'ohos')) {
      try {
        final places = await Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (places.isNotEmpty) {
          final p = places.first;
          label =
              [p.locality, p.subAdministrativeArea, p.administrativeArea]
                  .whereType<String>()
                  .where((v) => v.trim().isNotEmpty)
                  .firstOrNull ??
              label;
          country = p.isoCountryCode?.toUpperCase();
        }
      } on Exception {
        /* Coordinates remain usable without a placename. */
      }
    }
    return WeatherLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      label: label,
      source: 'device',
      countryCode: country,
      accuracyMeters: position.accuracy,
    );
  }
}
