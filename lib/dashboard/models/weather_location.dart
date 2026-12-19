class WeatherLocation {
  const WeatherLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.source,
    this.countryCode,
    this.accuracyMeters,
  });
  final double latitude, longitude;
  final String label, source;
  final String? countryCode;
  final double? accuracyMeters;
  bool get valid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;
  String get region =>
      countryCode?.toUpperCase() == 'CN' &&
          latitude >= 18 &&
          latitude <= 54 &&
          longitude >= 73 &&
          longitude <= 135
      ? 'cn'
      : 'global';
  String get cacheKey =>
      '${countryCode ?? 'unknown'}:$region:${(latitude / .05).floor()}:${(longitude / .05).floor()}';
  factory WeatherLocation.fromJson(Map<String, dynamic> j) {
    final location = WeatherLocation(
      latitude: (j['latitude'] as num).toDouble(),
      longitude: (j['longitude'] as num).toDouble(),
      label: j['label'] as String,
      source: j['source'] as String,
      countryCode: j['country_code'] as String?,
      accuracyMeters: (j['accuracy_meters'] as num?)?.toDouble(),
    );
    if (!location.valid) throw const FormatException('weather coordinates');
    return location;
  }
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'label': label,
    'source': source,
    'country_code': countryCode,
    'accuracy_meters': accuracyMeters,
  };
}
