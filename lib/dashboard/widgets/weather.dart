import 'package:island/dashboard/models/weather.dart';
import 'package:island/dashboard/pods/weather.dart';
import 'package:island/dashboard/services/weather_location.dart';
import 'package:island/dashboard/widgets/weather_location.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:url_launcher/url_launcher.dart';

export 'package:island/dashboard/models/weather.dart';
export 'package:island/dashboard/pods/weather.dart';

// ---------------------------------------------------------------------------
// WMO weather code helpers (Open-Meteo)
// ---------------------------------------------------------------------------

class WeatherCodeInfo {
  const WeatherCodeInfo(
    this.icon,
    this.labelKey, {
    required this.colorLight,
    required this.colorDark,
  });

  final IconData icon;
  final String labelKey;
  final Color colorLight;
  final Color colorDark;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? colorDark : colorLight;

  /// Filled, condition-colored weather glyph.
  Widget buildIcon({
    required Brightness brightness,
    double size = 24,
    double fill = 1,
  }) {
    return Icon(icon, size: size, color: colorFor(brightness), fill: fill);
  }
}

// Semantic palette — vivid on light surfaces, slightly lifted on dark.
abstract final class _WeatherPalette {
  static const sun = Color(0xFFF59E0B);
  static const sunDark = Color(0xFFFBBF24);
  static const moon = Color(0xFF818CF8);
  static const moonDark = Color(0xFFA5B4FC);
  static const sky = Color(0xFF38BDF8);
  static const skyDark = Color(0xFF7DD3FC);
  static const cloud = Color(0xFF64748B);
  static const cloudDark = Color(0xFF94A3B8);
  static const fog = Color(0xFF9CA3AF);
  static const fogDark = Color(0xFFD1D5DB);
  static const drizzle = Color(0xFF0EA5E9);
  static const drizzleDark = Color(0xFF38BDF8);
  static const rain = Color(0xFF2563EB);
  static const rainDark = Color(0xFF60A5FA);
  static const snow = Color(0xFF22D3EE);
  static const snowDark = Color(0xFFA5F3FC);
  static const storm = Color(0xFF7C3AED);
  static const stormDark = Color(0xFFC4B5FD);
  static const unknown = Color(0xFF6B7280);
  static const unknownDark = Color(0xFF9CA3AF);
}

WeatherCodeInfo weatherCodeInfo(int code, {bool isDay = true}) {
  switch (code) {
    case 0:
      return WeatherCodeInfo(
        isDay ? Symbols.sunny : Symbols.clear_night,
        'weatherClear',
        colorLight: isDay ? _WeatherPalette.sun : _WeatherPalette.moon,
        colorDark: isDay ? _WeatherPalette.sunDark : _WeatherPalette.moonDark,
      );
    case 1:
      return WeatherCodeInfo(
        isDay ? Symbols.partly_cloudy_day : Symbols.partly_cloudy_night,
        'weatherMainlyClear',
        colorLight: isDay ? _WeatherPalette.sun : _WeatherPalette.moon,
        colorDark: isDay ? _WeatherPalette.sunDark : _WeatherPalette.moonDark,
      );
    case 2:
      return WeatherCodeInfo(
        isDay ? Symbols.partly_cloudy_day : Symbols.partly_cloudy_night,
        'weatherPartlyCloudy',
        colorLight: _WeatherPalette.sky,
        colorDark: _WeatherPalette.skyDark,
      );
    case 3:
      return const WeatherCodeInfo(
        Symbols.cloud,
        'weatherOvercast',
        colorLight: _WeatherPalette.cloud,
        colorDark: _WeatherPalette.cloudDark,
      );
    case 45:
    case 48:
      return const WeatherCodeInfo(
        Symbols.foggy,
        'weatherFog',
        colorLight: _WeatherPalette.fog,
        colorDark: _WeatherPalette.fogDark,
      );
    case 51:
    case 53:
    case 55:
    case 56:
    case 57:
      return const WeatherCodeInfo(
        Symbols.grain,
        'weatherDrizzle',
        colorLight: _WeatherPalette.drizzle,
        colorDark: _WeatherPalette.drizzleDark,
      );
    case 61:
    case 63:
    case 65:
    case 66:
    case 67:
      return const WeatherCodeInfo(
        Symbols.rainy,
        'weatherRain',
        colorLight: _WeatherPalette.rain,
        colorDark: _WeatherPalette.rainDark,
      );
    case 71:
    case 73:
    case 75:
    case 77:
      return const WeatherCodeInfo(
        Symbols.weather_snowy,
        'weatherSnow',
        colorLight: _WeatherPalette.snow,
        colorDark: _WeatherPalette.snowDark,
      );
    case 80:
    case 81:
    case 82:
      return const WeatherCodeInfo(
        Symbols.rainy,
        'weatherShowers',
        colorLight: _WeatherPalette.rain,
        colorDark: _WeatherPalette.rainDark,
      );
    case 85:
    case 86:
      return const WeatherCodeInfo(
        Symbols.weather_snowy,
        'weatherSnowShowers',
        colorLight: _WeatherPalette.snow,
        colorDark: _WeatherPalette.snowDark,
      );
    case 95:
      return const WeatherCodeInfo(
        Symbols.thunderstorm,
        'weatherThunderstorm',
        colorLight: _WeatherPalette.storm,
        colorDark: _WeatherPalette.stormDark,
      );
    case 96:
    case 99:
      return const WeatherCodeInfo(
        Symbols.thunderstorm,
        'weatherThunderstormHail',
        colorLight: _WeatherPalette.storm,
        colorDark: _WeatherPalette.stormDark,
      );
    default:
      return const WeatherCodeInfo(
        Symbols.thermostat,
        'weatherUnknown',
        colorLight: _WeatherPalette.unknown,
        colorDark: _WeatherPalette.unknownDark,
      );
  }
}

String windDirectionLabel(double? degrees) {
  if (degrees == null || !degrees.isFinite) return '—';
  const dirKeys = [
    'weatherDirN',
    'weatherDirNE',
    'weatherDirE',
    'weatherDirSE',
    'weatherDirS',
    'weatherDirSW',
    'weatherDirW',
    'weatherDirNW',
  ];
  final index = ((degrees % 360) / 45).round() % 8;
  return dirKeys[index].tr();
}

String formatWeatherNumber(double? value, {int decimals = 0}) =>
    value == null || !value.isFinite ? '—' : value.toStringAsFixed(decimals);

String _localeTag(BuildContext context) =>
    Localizations.localeOf(context).toString();

String formatWeatherWindSpeed(double? kmh) => kmh == null || !kmh.isFinite
    ? '—'
    : 'weatherUnitKmh'.tr(args: [kmh.toStringAsFixed(0)]);

String formatWeatherPrecipitation(double? mm) => mm == null || !mm.isFinite
    ? '—'
    : 'weatherUnitMm'.tr(args: [mm.toStringAsFixed(1)]);

String formatWeatherPressure(double? hpa) => hpa == null || !hpa.isFinite
    ? '—'
    : 'weatherUnitHpa'.tr(args: [hpa.round().toString()]);

// ---------------------------------------------------------------------------
// Detail sheet
// ---------------------------------------------------------------------------

Future<void> showWeatherDetailSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (context) => const WeatherDetailSheet(),
  );
}

class WeatherDetailSheet extends ConsumerWidget {
  const WeatherDetailSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherSnapshotProvider);

    return SheetScaffold(
      titleText: 'weatherDetails'.tr(),
      heightFactor: 0.92,
      actions: [
        IconButton(
          tooltip: 'weatherRefresh'.tr(),
          onPressed: () => refreshWeather(ref),
          icon: const Icon(Symbols.refresh),
        ),
      ],
      child: weatherAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _WeatherDetailError(
          error: error,
          onRetry: () => refreshWeather(ref),
        ),
        data: (weather) => _WeatherDetailBody(weather: weather),
      ),
    );
  }
}

class _WeatherDetailBody extends StatelessWidget {
  const _WeatherDetailBody({required this.weather});

  final WeatherSnapshot weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final info = weatherCodeInfo(
      weather.weatherCode,
      isDay: weather.isDay ?? true,
    );
    final today = weather.daily.isNotEmpty ? weather.daily.first : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        // Hero current conditions
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            info.buildIcon(brightness: theme.brightness, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${formatWeatherNumber(weather.temperature)}°',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    info.labelKey.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Symbols.location_on,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          weather.locationLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (today != null)
                    Text(
                      'weatherHighLow'.tr(
                        args: [
                          (formatWeatherNumber(today.tempMax)),
                          (formatWeatherNumber(today.tempMin)),
                        ],
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ).padding(top: 2),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'weatherUpdatedAt'.tr(
            args: [
              DateFormat.Hm(_localeTag(context)).format(
                weather.localTime(weather.observedAt ?? weather.fetchedAt),
              ),
            ],
          ),
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.outline,
          ),
        ),
        if (weather.isStale)
          Text(
            'weatherCachedData'.tr(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.tertiary,
            ),
          ),
        if (weather.locationSource == 'ip')
          Text(
            'weatherApproximateLocation'.tr(),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: SolSpace.sm),
        const WeatherLocationControls(),
        const SizedBox(height: 20),

        // Current metrics grid
        _SectionTitle(title: 'weatherNow'.tr()),
        const SizedBox(height: 8),
        _MetricGrid(
          items: [
            _MetricItem(
              icon: Symbols.thermostat,
              label: 'weatherFeelsLike'.tr(),
              value: '${formatWeatherNumber(weather.apparentTemperature)}°',
            ),
            _MetricItem(
              icon: Symbols.humidity_percentage,
              label: 'weatherHumidity'.tr(),
              value: '${formatWeatherNumber(weather.humidity)}%',
            ),
            _MetricItem(
              icon: Symbols.air,
              label: 'weatherWind'.tr(),
              value: (weather.windSpeed == null || !weather.windSpeed!.isFinite)
                  ? '—'
                  : 'weatherWindWithDirection'.tr(
                      args: [
                        formatWeatherWindSpeed(weather.windSpeed),
                        windDirectionLabel(weather.windDirection),
                      ],
                    ),
            ),
            _MetricItem(
              icon: Symbols.storm,
              label: 'weatherWindGusts'.tr(),
              value: (weather.windGusts == null || !weather.windGusts!.isFinite)
                  ? '—'
                  : formatWeatherWindSpeed(weather.windGusts),
            ),
            _MetricItem(
              icon: Symbols.water_drop,
              label: 'weatherPrecipitation'.tr(),
              value:
                  (weather.precipitation == null ||
                      !weather.precipitation!.isFinite)
                  ? '—'
                  : formatWeatherPrecipitation(weather.precipitation),
            ),
            _MetricItem(
              icon: Symbols.compress,
              label: 'weatherPressure'.tr(),
              value: (weather.pressure == null || !weather.pressure!.isFinite)
                  ? '—'
                  : formatWeatherPressure(weather.pressure),
            ),
            _MetricItem(
              icon: Symbols.cloud,
              label: 'weatherCloudCover'.tr(),
              value:
                  (weather.cloudCover == null || !weather.cloudCover!.isFinite)
                  ? '—'
                  : '${formatWeatherNumber(weather.cloudCover)}%',
            ),
            if (today != null)
              _MetricItem(
                icon: Symbols.wb_sunny,
                label: 'weatherUvIndex'.tr(),
                value: formatWeatherNumber(today.uvIndexMax, decimals: 1),
              ),
          ],
        ),

        if (today?.sunrise != null || today?.sunset != null) ...[
          const SizedBox(height: 16),
          _SectionTitle(title: 'weatherSun'.tr()),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SunTile(
                  icon: Symbols.wb_twilight,
                  label: 'weatherSunrise'.tr(),
                  time: today?.sunrise == null
                      ? null
                      : weather.localTime(today!.sunrise!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SunTile(
                  icon: Symbols.wb_twilight,
                  label: 'weatherSunset'.tr(),
                  time: today?.sunset == null
                      ? null
                      : weather.localTime(today!.sunset!),
                  evening: true,
                ),
              ),
            ],
          ),
        ],

        // Hourly
        if (weather.hourly.isNotEmpty) ...[
          const SizedBox(height: 24),
          _SectionTitle(title: 'weatherHourly'.tr()),
          const SizedBox(height: 10),
          SizedBox(
            height: 56 + MediaQuery.textScalerOf(context).scale(42) * 1.5,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: weather.hourly.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final hour = weather.hourly[index];
                final hourInfo = weatherCodeInfo(
                  hour.weatherCode,
                  isDay: hour.isDay ?? true,
                );
                final isNow = index == 0;
                return Container(
                  width: 56 + MediaQuery.textScalerOf(context).scale(12),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isNow
                        ? colorScheme.primaryContainer.withValues(alpha: 0.55)
                        : colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.45,
                          ),
                    borderRadius: BorderRadius.circular(14),
                    border: isNow
                        ? Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.35),
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isNow
                            ? 'weatherNow'.tr()
                            : DateFormat.Hm(
                                _localeTag(context),
                              ).format(weather.localTime(hour.time)),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: isNow ? FontWeight.w700 : FontWeight.w500,
                          color: isNow
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                      hourInfo.buildIcon(
                        brightness: theme.brightness,
                        size: 24,
                      ),
                      Text(
                        '${formatWeatherNumber(hour.temperature)}°',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Symbols.water_drop,
                            size: 10,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          Text(
                            '${formatWeatherNumber(hour.precipitationProbability)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],

        // Daily
        if (weather.daily.isNotEmpty) ...[
          const SizedBox(height: 24),
          _SectionTitle(title: 'weatherDailyForecast'.tr()),
          const SizedBox(height: 8),
          ...weather.daily.map((day) {
            final dayInfo = weatherCodeInfo(day.weatherCode);
            final isToday = DateUtils.isSameDay(
              day.date,
              weather.localTime(DateTime.now()),
            );
            final locale = _localeTag(context);
            final weekday = isToday
                ? 'weatherToday'.tr()
                : DateFormat.E(locale).format(day.date);
            final dateLabel = DateFormat.Md(locale).format(day.date);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weekday,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isToday ? colorScheme.primary : null,
                          ),
                        ),
                        Text(
                          dateLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  dayInfo.buildIcon(brightness: theme.brightness, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dayInfo.labelKey.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Row(
                      children: [
                        Icon(
                          Symbols.water_drop,
                          size: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        Flexible(
                          child: Text(
                            '${formatWeatherNumber(day.precipitationProbability)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 72,
                    child: Text(
                      '${formatWeatherNumber(day.tempMax)}° / ${formatWeatherNumber(day.tempMin)}°',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],

        const SizedBox(height: 20),
        WeatherAttributionView(weather: weather),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _MetricItem {
  const _MetricItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.items});

  final List<_MetricItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 420 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent:
                32 + MediaQuery.textScalerOf(context).scale(28) * 1.5,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(item.icon, size: 20, color: colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SunTile extends StatelessWidget {
  const _SunTile({
    required this.icon,
    required this.label,
    required this.time,
    this.evening = false,
  });

  final IconData icon;
  final String label;
  final DateTime? time;
  final bool evening;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: evening ? colorScheme.tertiary : colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time != null
                      ? DateFormat.Hm(_localeTag(context)).format(time!)
                      : '—',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherDetailError extends StatelessWidget {
  const _WeatherDetailError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final message = switch (error) {
      WeatherLocationException(:final messageKey) => messageKey.tr(),
      _ => 'weatherLoadFailed'.tr(),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.cloud_off,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Symbols.refresh, size: 18),
              label: Text('weatherRetry'.tr()),
            ),
            const WeatherLocationControls(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard card
// ---------------------------------------------------------------------------

class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherSnapshotProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title stays real (never skeletonized).
          _WeatherCardHeader(
            onRefresh: () => refreshWeather(ref),
            showChevron: weatherAsync.hasValue,
          ),
          weatherAsync.when(
            loading: () => const _WeatherCardSkeletonBody(),
            error: (error, _) => _WeatherCardErrorBody(
              error: error,
              onRetry: () => refreshWeather(ref),
            ),
            data: (weather) {
              final info = weatherCodeInfo(
                weather.weatherCode,
                isDay: weather.isDay ?? true,
              );
              final today = weather.daily.isNotEmpty
                  ? weather.daily.first
                  : null;

              return InkWell(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(SolRadius.card),
                ),
                onTap: () => showWeatherDetailSheet(context),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SolSpace.card,
                    0,
                    SolSpace.card,
                    SolSpace.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          info.buildIcon(
                            brightness: theme.brightness,
                            size: 38,
                          ),
                          const SizedBox(width: SolSpace.md),
                          Text(
                            '${formatWeatherNumber(weather.temperature)}°',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                          const SizedBox(width: SolSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  info.labelKey.tr(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  weather.locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (today != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SolSpace.sm + 2,
                                vertical: SolSpace.xs,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHigh,
                                borderRadius: SolRadius.pillRadius,
                              ),
                              child: Text(
                                '${formatWeatherNumber(today.tempMax)}° / ${formatWeatherNumber(today.tempMin)}°',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: SolSpace.md),
                      // Compact metric summary on a soft tonal surface
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: SolSpace.md,
                          vertical: SolSpace.sm,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer.withValues(
                            alpha: 0.75,
                          ),
                          borderRadius: BorderRadius.circular(SolRadius.sm),
                        ),
                        child: Text(
                          'weatherCardSummary'.tr(
                            args: [
                              (formatWeatherNumber(
                                weather.apparentTemperature,
                              )),
                              (formatWeatherNumber(weather.humidity)),
                              (weather.windSpeed == null ||
                                      !weather.windSpeed!.isFinite)
                                  ? '—'
                                  : formatWeatherWindSpeed(weather.windSpeed),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WeatherCardHeader extends StatelessWidget {
  const _WeatherCardHeader({required this.onRefresh, this.showChevron = false});

  final VoidCallback onRefresh;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SolSpace.card,
        SolSpace.lg,
        SolSpace.card,
        SolSpace.md,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(SolRadius.xs + 2),
            ),
            child: Icon(
              Symbols.partly_cloudy_day,
              size: 18,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: SolSpace.md),
          Expanded(
            child: Text(
              'weather'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (showChevron)
            Icon(
              Symbols.chevron_right,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'weatherRefresh'.tr(),
            onPressed: onRefresh,
            icon: Icon(
              Symbols.refresh,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Attribution always follows the displayed snapshot's actual supplier.
class WeatherAttributionView extends StatelessWidget {
  const WeatherAttributionView({
    super.key,
    required this.weather,
    this.compact = false,
  });
  final WeatherSnapshot weather;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Wrap(
      alignment: compact ? WrapAlignment.start : WrapAlignment.center,
      spacing: SolSpace.sm,
      runSpacing: SolSpace.xs,
      children: [
        for (final attribution
            in (compact ? weather.attributions.take(1) : weather.attributions))
          InkWell(
            onTap: () {
              final uri = Uri.tryParse(attribution.url);
              if (uri?.scheme == 'https') {
                launchUrl(uri!, mode: LaunchMode.externalApplication);
              }
            },
            borderRadius: BorderRadius.circular(SolRadius.sm),
            child: Text(
              '${'weatherDataBy'.tr()} ${attribution.name}',
              style: style,
            ),
          ),
        if (!compact && weather.licenceUrl.isNotEmpty)
          InkWell(
            onTap: () {
              final uri = Uri.tryParse(weather.licenceUrl);
              if (uri?.scheme == 'https') {
                launchUrl(uri!, mode: LaunchMode.externalApplication);
              }
            },
            child: Text('weatherLicencePrefix'.tr(), style: style),
          ),
      ],
    );
  }
}

/// Skeleton body only — header title stays outside Skeletonizer.
class _WeatherCardSkeletonBody extends StatelessWidget {
  const _WeatherCardSkeletonBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RepaintBoundary(
      child: Skeletonizer(
        enabled: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SolSpace.card,
            0,
            SolSpace.card,
            SolSpace.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Symbols.sunny, size: 38),
                  const SizedBox(width: SolSpace.md),
                  Text('22°', style: theme.textTheme.headlineMedium),
                  const SizedBox(width: SolSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Clear sky placeholder',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Location placeholder',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text('25° / 18°', style: theme.textTheme.labelSmall),
                ],
              ),
              const SizedBox(height: SolSpace.md),
              Text(
                'Feels like · Humidity · Wind',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherCardErrorBody extends StatelessWidget {
  const _WeatherCardErrorBody({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final message = switch (error) {
      WeatherLocationException(:final messageKey) => messageKey.tr(),
      _ => 'weatherLoadFailed'.tr(),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SolSpace.card,
        SolSpace.xs,
        SolSpace.card,
        SolSpace.card,
      ),
      child: Row(
        children: [
          Icon(
            Symbols.cloud_off,
            size: 28,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text('weatherRetry'.tr())),
        ],
      ),
    );
  }
}
