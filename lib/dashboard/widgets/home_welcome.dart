import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/theme.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/widgets/home_navigation.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeWelcome extends ConsumerWidget {
  const HomeWelcome({
    super.key,
    required this.onCustomize,
    this.showWeather = true,
  });
  final VoidCallback onCustomize;
  final bool showWeather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = WorkbenchPalette.of(context);
    final text = Theme.of(context).textTheme;
    final name = ref.watch(lkmMeProvider).value?.displayName;
    final now = DateTime.now();
    final greeting = now.hour < 6
        ? 'night'
        : now.hour < 12
        ? 'morning'
        : now.hour < 18
        ? 'afternoon'
        : 'evening';
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HomeCalendarButton(date: now),
                  const SizedBox(height: SolSpace.sm),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: name == null || name.isEmpty
                              ? 'home.greeting.$greeting'.tr()
                              : 'home.greeting.named'.tr(
                                  args: ['home.greeting.$greeting'.tr(), name],
                                ),
                        ),
                        TextSpan(
                          text: '。',
                          style: TextStyle(color: palette.accent),
                        ),
                      ],
                    ),
                    style: text.headlineMedium?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: SolSpace.sm),
                  Text(
                    'workbench.overviewHint'.tr(),
                    style: text.bodySmall?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            if (constraints.maxWidth >= 760 && showWeather) ...[
              const SizedBox(width: SolSpace.lg),
              const _HomeWeather(),
            ],
            const SizedBox(width: SolSpace.sm),
            IconButton(
              onPressed: onCustomize,
              tooltip: 'customize'.tr(),
              icon: Icon(Symbols.tune, size: 20, color: palette.muted),
            ),
          ],
        );
      },
    );
  }
}

class _HomeCalendarButton extends StatelessWidget {
  const _HomeCalendarButton({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Tooltip(
      message: 'eventCalendar'.tr(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const Key('home-calendar'),
          borderRadius: BorderRadius.circular(SolRadius.sm),
          onTap: () => context.router.push(EventHubRoute(name: 'me')),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: SolSpace.xxxl),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SolSpace.sm,
                vertical: SolSpace.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: SolSpace.lg,
                    height: SolSpace.xxs,
                    color: palette.accent,
                  ),
                  const SizedBox(width: SolSpace.sm),
                  Flexible(
                    child: Text(
                      DateFormat.yMMMEd(context.locale.toString()).format(date),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.muted,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: SolSpace.sm),
                  Icon(Symbols.calendar_month, size: 16, color: palette.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeWeather extends ConsumerWidget {
  const _HomeWeather();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherSnapshotProvider);
    final palette = WorkbenchPalette.of(context);
    // The full weather card retains loading, error, refresh and attribution UI.
    final data = weather.value;
    if (data == null) return const SizedBox.shrink();
    final info = weatherCodeInfo(data.weatherCode, isDay: data.isDay ?? true);
    return SizedBox(
      width: 300,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(SolRadius.sm),
          onTap: () => showWeatherDetailSheet(context),
          child: Padding(
            padding: const EdgeInsets.all(SolSpace.md),
            child: Row(
              children: [
                info.buildIcon(
                  brightness: Theme.of(context).brightness,
                  size: 28,
                ),
                const SizedBox(width: SolSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data.locationLabel} · ${formatWeatherNumber(data.temperature)}°',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: palette.ink),
                      ),
                      Text(
                        '${info.labelKey.tr()} · ${data.providerId == 'qweather' ? 'QWeather' : 'Open-Meteo'}${data.isStale ? ' · ${'weatherCachedShort'.tr()}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: palette.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeLaunchpad extends StatelessWidget {
  const HomeLaunchpad({super.key, required this.onOpen});
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final text = Theme.of(context).textTheme;
    final hero = DecoratedBox(
      key: const Key('home-launchpad'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [WorkbenchPalette.hero, WorkbenchPalette.heroEnd],
        ),
        borderRadius: BorderRadius.circular(SolRadius.md),
        boxShadow: [
          BoxShadow(
            color: WorkbenchPalette.hero.withValues(alpha: .12),
            blurRadius: SolSpace.xxl,
            offset: const Offset(0, SolSpace.sm),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SolRadius.md),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _OrbitPainter()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SolSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Symbols.circle,
                        size: 7,
                        color: WorkbenchPalette.amber,
                      ),
                      const SizedBox(width: SolSpace.sm),
                      Flexible(
                        child: Text(
                          'home.startLabel'.tr(),
                          style: text.labelSmall?.copyWith(
                            color: WorkbenchPalette.mint,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SolSpace.md),
                  Text(
                    'home.startTitle'.tr(),
                    style: text.headlineSmall?.copyWith(
                      color: WorkbenchPalette.heroText,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: SolSpace.xl),
                  FilledButton.icon(
                    key: const Key('home-start-projects'),
                    onPressed: () => onOpen('projects'),
                    style: FilledButton.styleFrom(
                      backgroundColor: WorkbenchPalette.mint,
                      foregroundColor: WorkbenchPalette.hero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SolRadius.xs),
                      ),
                    ),
                    icon: const Icon(Symbols.arrow_forward, size: 18),
                    label: Text('home.exploreProjects'.tr()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final tools = Container(
      padding: const EdgeInsets.all(SolSpace.lg),
      decoration: BoxDecoration(
        color: palette.panel,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(SolRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(Symbols.widgets, size: 18, color: palette.accent),
              const SizedBox(width: SolSpace.sm),
              Expanded(
                child: Text(
                  'home.shortcuts'.tr(),
                  style: text.titleSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SolSpace.lg),
          HomeNavigation(onOpen: onOpen),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep community content within reach on phone-sized panes.
        if (constraints.maxWidth < 600) return tools;
        // Avoid fixed heights when larger accessibility text needs to wrap.
        if (constraints.maxWidth < 900 ||
            MediaQuery.textScalerOf(context).scale(14) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              hero,
              const SizedBox(height: SolSpace.lg),
              tools,
            ],
          );
        }
        return SizedBox(
          height: 228,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: hero),
              const SizedBox(width: SolSpace.lg),
              Expanded(flex: 2, child: tools),
            ],
          ),
        );
      },
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .9, size.height * .35);
    final paint = Paint()
      ..color = WorkbenchPalette.mint.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final radius in [.28, .52, .78]) {
      canvas.drawCircle(center, size.width * radius, paint);
    }
    canvas.drawCircle(
      Offset(size.width * .78, size.height * .75),
      5,
      Paint()..color = WorkbenchPalette.mint.withValues(alpha: .5),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) => false;
}
