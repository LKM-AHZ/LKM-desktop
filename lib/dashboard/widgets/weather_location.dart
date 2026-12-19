import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/theme.dart';
import 'package:island/dashboard/models/weather_location.dart';
import 'package:island/dashboard/pods/weather.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<void> chooseWeatherLocation(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _LocationDialog());

class WeatherLocationControls extends ConsumerWidget {
  const WeatherLocationControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: SolSpace.sm,
    children: [
      TextButton.icon(
        onPressed: () => chooseWeatherLocation(context),
        icon: const Icon(Symbols.location_on, size: 18),
        label: Text('weatherChooseLocation'.tr()),
      ),
      if (ref.watch(weatherManualLocationProvider) != null)
        TextButton(
          onPressed: () async {
            await ref.read(weatherManualLocationProvider.notifier).set(null);
            refreshWeather(ref);
          },
          child: Text('weatherAutomaticLocation'.tr()),
        ),
      TextButton(
        onPressed: () => clearWeatherCache(ref),
        child: Text('weatherClearCache'.tr()),
      ),
    ],
  );
}

class _LocationDialog extends ConsumerStatefulWidget {
  const _LocationDialog();
  @override
  ConsumerState<_LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends ConsumerState<_LocationDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _latitude = TextEditingController(),
      _longitude = TextEditingController(),
      _country = TextEditingController();
  List<WeatherLocation> _results = [];
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    for (final c in [_name, _latitude, _longitude, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choose(WeatherLocation location) async {
    await ref.read(weatherManualLocationProvider.notifier).set(location);
    if (!mounted) return;
    refreshWeather(ref);
    Navigator.of(context).pop();
  }

  Future<void> _search() async {
    final language = context.locale.languageCode == 'zh' ? 'zh' : 'en';
    final query = _name.text.trim();
    if (query.length < 2) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final policy = await ref.read(weatherRepositoryProvider).policy();
      if (!policy.directAllowed) {
        if (mounted) setState(() => _error = 'weatherCoordinatesRequired'.tr());
        return;
      }
      final response = await ref
          .read(weatherExternalDioProvider)
          .get<Map<String, dynamic>>(
            'https://geocoding-api.open-meteo.com/v1/search',
            queryParameters: {'name': query, 'count': 8, 'language': language},
          );
      final results = [
        for (final raw in response.data?['results'] as List? ?? [])
          if (raw is Map && raw['latitude'] is num && raw['longitude'] is num)
            WeatherLocation(
              latitude: (raw['latitude'] as num).toDouble(),
              longitude: (raw['longitude'] as num).toDouble(),
              label: [
                raw['name'],
                raw['admin1'],
                raw['country'],
              ].whereType<String>().toSet().join(', '),
              source: 'manual',
              countryCode: raw['country_code'] as String?,
            ),
      ];
      if (mounted) {
        setState(() {
          _results = results;
          if (results.isEmpty) _error = 'weatherNoLocations'.tr();
        });
      }
    } on Exception {
      if (mounted) setState(() => _error = 'weatherLocationSearchFailed'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String? coordinate(String? value, double limit) {
      final n = double.tryParse(value ?? '');
      return n == null || !n.isFinite || n.abs() > limit
          ? 'weatherInvalidCoordinate'.tr()
          : null;
    }

    return AlertDialog(
      title: Text('weatherChooseLocation'.tr()),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: 'weatherCityName'.tr(),
                  ),
                  onSubmitted: (_) => _search(),
                ),
                const SizedBox(height: SolSpace.sm),
                FilledButton.tonal(
                  onPressed: _busy ? null : _search,
                  child: Text('weatherSearchCity'.tr()),
                ),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                for (final location in _results)
                  ListTile(
                    title: Text(location.label),
                    onTap: () => _choose(location),
                  ),
                const SizedBox(height: SolSpace.md),
                Text(
                  'weatherCoordinateEntry'.tr(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                TextFormField(
                  controller: _latitude,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'weatherLatitude'.tr(),
                  ),
                  validator: (v) => coordinate(v, 90),
                ),
                TextFormField(
                  controller: _longitude,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'weatherLongitude'.tr(),
                  ),
                  validator: (v) => coordinate(v, 180),
                ),
                TextFormField(
                  controller: _country,
                  decoration: InputDecoration(
                    labelText: 'weatherCountryCode'.tr(),
                  ),
                  validator: (v) =>
                      v == null ||
                          v.trim().isEmpty ||
                          RegExp(r'^[A-Za-z]{2}$').hasMatch(v.trim())
                      ? null
                      : 'weatherInvalidCountry'.tr(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr()),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final lat = double.parse(_latitude.text.trim()),
                lon = double.parse(_longitude.text.trim());
            _choose(
              WeatherLocation(
                latitude: lat,
                longitude: lon,
                label: _name.text.trim().isEmpty
                    ? '${lat.toStringAsFixed(2)}°, ${lon.toStringAsFixed(2)}°'
                    : _name.text.trim(),
                source: 'manual',
                countryCode: _country.text.trim().isEmpty
                    ? null
                    : _country.text.trim().toUpperCase(),
              ),
            );
          },
          child: Text('weatherUseCoordinates'.tr()),
        ),
      ],
    );
  }
}
