import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// V2 dashboard header: date + greeting on the left, weather + customise on
/// the right. The old welcome block, hero launchpad and clock row are gone.
class DashboardHomeHeader extends ConsumerWidget {
  const DashboardHomeHeader({
    super.key,
    required this.onCustomize,
    this.compact = false,
  });

  final VoidCallback onCustomize;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = WorkbenchPalette.of(context);
    final theme = Theme.of(context);
    final name = ref.watch(lkmMeProvider).value?.displayName;
    final weatherAsync = ref.watch(weatherSnapshotProvider);
    final weather = weatherAsync.asData?.value;
    final now = DateTime.now();
    final greetingSlot = now.hour < 6
        ? 'night'
        : now.hour < 12
        ? 'morning'
        : now.hour < 18
        ? 'afternoon'
        : 'evening';
    final greeting = 'home.greeting.$greetingSlot'.tr();
    final greetingText = name == null || name.trim().isEmpty
        ? greeting
        : 'home.greeting.named'.tr(args: [greeting, name]);
    final dateText = DateFormat(
      'EEE · dd MMM yyyy',
      'en_US',
    ).format(now).toUpperCase();
    final location = weather?.locationLabel.trim();
    final dateLabel = location == null || location.isEmpty
        ? dateText
        : '$dateText · $location';

    if (compact) {
      final compactTools = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _WeatherPill(
            weather: weather,
            loading: weatherAsync.isLoading && weather == null,
            compact: true,
          ),
          const SizedBox(width: 7),
          _TuneButton(onTap: onCustomize, compact: true),
        ],
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (SolDrawerButton.isShownIn(context)) ...[
                  const SolDrawerButton(),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: const ValueKey('dashboard-home-date'),
                          onTap: () =>
                              context.router.push(EventHubRoute(name: 'me')),
                          borderRadius: BorderRadius.circular(8),
                          hoverColor: palette.panelHover,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 25,
                                  height: 2,
                                  decoration: BoxDecoration(
                                    color: palette.accent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    dateLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: palette.muted,
                                      fontFamily: 'Nunito',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 9.3,
                                      letterSpacing: 1.2,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Symbols.calendar_today,
                                  size: 12,
                                  color: palette.faint,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: greetingText),
                            TextSpan(
                              text: '。',
                              style: TextStyle(color: palette.accent),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: palette.ink,
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: -.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: compactTools,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'workbench.overviewHint'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.muted,
                fontSize: 10.8,
                height: 1.55,
                letterSpacing: .05,
              ),
            ),
          ],
        ),
      );
    }

    final greetingColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('dashboard-home-date'),
            onTap: () => context.router.push(EventHubRoute(name: 'me')),
            borderRadius: BorderRadius.circular(8),
            hoverColor: palette.panelHover,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 27,
                    height: 2,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.muted,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 9.5,
                        letterSpacing: 1.35,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: greetingText),
              TextSpan(
                text: '。',
                style: TextStyle(color: palette.accent),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: palette.ink,
            fontSize: 31,
            fontWeight: FontWeight.w700,
            height: 1.22,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'workbench.overviewHint'.tr(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.muted,
            fontSize: 12,
            height: 1.65,
            letterSpacing: .1,
          ),
        ),
      ],
    );

    final tools = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WeatherPill(
          weather: weather,
          loading: weatherAsync.isLoading && weather == null,
        ),
        const SizedBox(width: 9),
        _TuneButton(onTap: onCustomize),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 780) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(child: greetingColumn),
                const SizedBox(width: 24),
                tools,
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [greetingColumn, const SizedBox(height: 12), tools],
          ),
        );
      },
    );
  }
}

class _WeatherPill extends StatelessWidget {
  const _WeatherPill({
    required this.weather,
    required this.loading,
    this.compact = false,
  });
  final WeatherSnapshot? weather;
  final bool loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final data = weather;
    final info = data == null
        ? null
        : weatherCodeInfo(data.weatherCode, isDay: data.isDay ?? true);
    if (compact) {
      final label = data == null
          ? (loading
                ? 'home.weatherLoading'.tr()
                : 'home.weatherUnavailable'.tr())
          : '${data.locationLabel} ${formatWeatherNumber(data.temperature)}°';
      return Material(
        color: palette.panel.withValues(alpha: .88),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(color: palette.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('dashboard-weather-pill'),
          onTap: data == null ? null : () => showWeatherDetailSheet(context),
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, end: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.amberSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        info?.buildIcon(
                          brightness: theme.brightness,
                          size: 18,
                        ) ??
                        Icon(
                          Symbols.partly_cloudy_day,
                          size: 18,
                          color: palette.gold,
                        ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.inkSoft,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final details = data == null
        ? null
        : 'home.weatherDetails'.tr(
            args: [
              formatWeatherNumber(data.humidity),
              data.windSpeed == null || !data.windSpeed!.isFinite
                  ? '—'
                  : formatWeatherWindSpeed(data.windSpeed),
            ],
          );
    return Material(
      color: palette.panel.withValues(alpha: .88),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('dashboard-weather-pill'),
        onTap: data == null ? null : () => showWeatherDetailSheet(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 7,
              end: 15,
              top: 7,
              bottom: 7,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.amberSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child:
                      info?.buildIcon(brightness: theme.brightness, size: 22) ??
                      Icon(
                        Symbols.partly_cloudy_day,
                        size: 22,
                        color: palette.gold,
                      ),
                ),
                const SizedBox(width: 10),
                if (data == null)
                  Text(
                    loading
                        ? 'home.weatherLoading'.tr()
                        : 'home.weatherUnavailable'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                      fontSize: 11.5,
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'home.weatherHeadline'.tr(
                          args: [
                            data.locationLabel,
                            info?.labelKey.tr() ?? '',
                            formatWeatherNumber(data.temperature),
                            formatWeatherNumber(data.apparentTemperature),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.inkSoft,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.muted,
                          fontSize: 9.8,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TuneButton extends StatelessWidget {
  const _TuneButton({required this.onTap, this.compact = false});
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Tooltip(
      message: 'customize'.tr(),
      child: Material(
        color: compact
            ? palette.accentSoft
            : palette.panel.withValues(alpha: .88),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compact ? 12 : 13),
          side: BorderSide(
            color: compact
                ? palette.accent.withValues(alpha: .14)
                : palette.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('dashboard-customize-button'),
          onTap: onTap,
          child: SizedBox(
            width: compact ? 36 : 46,
            height: compact ? 36 : 46,
            child: Icon(
              Symbols.tune,
              size: compact ? 19 : 20,
              color: compact
                  ? (palette.isDark ? palette.accent : palette.inkSoft)
                  : palette.muted,
            ),
          ),
        ),
      ),
    );
  }
}
