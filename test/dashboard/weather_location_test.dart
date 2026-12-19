import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/dashboard/models/weather_location.dart';
import 'package:island/dashboard/services/weather_location.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final Map<String, dynamic> Function(RequestOptions) respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(respond(options)),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
  @override
  void close({bool force = false}) {}
}

class _LocationService extends WeatherLocationService {
  _LocationService(super.dio);
  int deviceCalls = 0;
  @override
  Future<WeatherLocation> device() async {
    deviceCalls++;
    throw const WeatherLocationException('weatherLocationDenied');
  }
}

void main() {
  test(
    'IP-only never touches device geolocation and keeps country code',
    () async {
      final dio = Dio()
        ..httpClientAdapter = _Adapter(
          (options) => {
            'latitude': '39.9',
            'longitude': '116.4',
            'city': '北京',
            'country_code': 'CN',
          },
        );
      final service = _LocationService(dio);
      final location = await service.resolve(ipOnly: true);
      expect(service.deviceCalls, 0);
      expect(location.countryCode, 'CN');
      expect(location.source, 'ip');
      expect(location.region, 'cn');
      dio.close();
    },
  );
  test(
    'denied device permission falls back to an approximate IP location',
    () async {
      final dio = Dio()
        ..httpClientAdapter = _Adapter(
          (options) => {
            'latitude': '51.5',
            'longitude': '-.1',
            'city': 'London',
            'country_code': 'GB',
          },
        );
      final service = _LocationService(dio);
      final location = await service.resolve(ipOnly: false);
      expect(service.deviceCalls, 1);
      expect(location.label, 'London');
      expect(location.source, 'ip');
      expect(location.countryCode, 'GB');
      dio.close();
    },
  );
  test(
    'invalid IP coordinates are rejected instead of requesting wrong weather',
    () async {
      final dio = Dio()
        ..httpClientAdapter = _Adapter(
          (options) => {'latitude': 'NaN', 'longitude': '181'},
        );
      await expectLater(
        _LocationService(dio).resolve(ipOnly: true),
        throwsA(isA<WeatherLocationException>()),
      );
      dio.close();
    },
  );
}
