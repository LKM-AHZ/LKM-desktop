import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/pods/event_calendar.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The dark editorial project card at the top of the V2 dashboard.
class DashboardHeroCard extends ConsumerWidget {
  const DashboardHeroCard({super.key, this.compact = false});

  /// Phone presentation: shorter card, tighter type scale and the CTA shares a
  /// row with the project tags.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = WorkbenchPalette.of(context);
    final projects = ref.watch(dashboardEntriesProvider('projects')).value;
    final featured = projects == null || projects.isEmpty
        ? null
        : projects.firstWhere(
            (entry) => entry.isOwned,
            orElse: () => projects.first,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final dense = constraints.maxWidth < 540;
        final height = dense ? 238.0 : 190.0;
        final title =
            featured?.title ?? 'home.startTitle'.tr().replaceAll('\n', ' ');
        final eyebrow = featured == null
            ? 'home.startLabel'.tr()
            : (featured.isOwned ? 'home.continueLabel' : 'home.featuredLabel')
                  .tr();
        final ctaLabel = featured == null
            ? 'home.exploreProjects'.tr()
            : (featured.isOwned ? 'home.continueEditing' : 'home.viewProject')
                  .tr();
        final tags = featured == null
            ? const <String>[]
            : (featured.tags.isNotEmpty ? featured.tags : featured.roles)
                  .take(2)
                  .toList();
        final note = featured == null || featured.roles.isEmpty
            ? null
            : 'home.heroRoles'.tr(args: ['${featured.roles.length}']);
        final status = featured == null
            ? null
            : featured.progress > 0
            ? 'home.heroProgress'.tr(args: ['${featured.progress}'])
            : featured.roles.isNotEmpty
            ? 'home.heroRecruitingStatus'.tr()
            : null;

        void onCta() {
          final route = featured?.route ?? HubRoute(initialTab: 2);
          context.router.push(route);
        }

        if (compact) {
          return _MobileDashboardHero(
            eyebrow: eyebrow,
            title: title,
            tags: tags,
            status: status,
            ctaLabel: ctaLabel,
            palette: palette,
            onCta: onCta,
          );
        }

        return SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF102920),
                    Color(0xFF15342A),
                    Color(0xFF21493B),
                  ],
                  stops: [0, .48, 1],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _HeroOrbitPainter(
                      mint: WorkbenchPalette.mint,
                      amber: palette.gold,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      dense ? 20 : 21,
                      dense ? 20 : 24,
                      dense ? 18 : 19,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7AF61),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFE7AF61,
                                    ).withValues(alpha: .22),
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF9BCFBF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.only(right: dense ? 0 : 110),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFFF7FBF8),
                              fontSize: dense ? 25 : 30,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              letterSpacing: .1,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.only(
                            right: dense ? 0 : 128,
                            bottom: dense ? 44 : 0,
                          ),
                          child: Wrap(
                            spacing: 9,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final tag in tags)
                                Container(
                                  height: 27,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: WorkbenchPalette.mint.withValues(
                                      alpha: .07,
                                    ),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: WorkbenchPalette.mint.withValues(
                                        alpha: .24,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    tag,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFB8DDCF),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              if (note != null)
                                Text(
                                  note,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF8FA99E),
                                    fontSize: 10.2,
                                    height: 1.3,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!dense && status != null)
                    Positioned(
                      right: 25,
                      top: 22,
                      child: Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE7AF61),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status,
                            style: const TextStyle(
                              color: Color(0xFF99C9B9),
                              fontFamily: 'Nunito',
                              fontSize: 8.3,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  PositionedDirectional(
                    end: dense ? null : 24,
                    start: dense ? 24 : null,
                    bottom: dense ? 19 : 19,
                    child: _HeroButton(label: ctaLabel, onTap: onCta),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Phone-sized project card. It reuses the same featured project, copy and
/// destination as the desktop card while fitting the entire first-screen story
/// above the fold.
class _MobileDashboardHero extends StatelessWidget {
  const _MobileDashboardHero({
    required this.eyebrow,
    required this.title,
    required this.tags,
    required this.status,
    required this.ctaLabel,
    required this.palette,
    required this.onCta,
  });

  final String eyebrow;
  final String title;
  final List<String> tags;
  final String? status;
  final String ctaLabel;
  final WorkbenchPalette palette;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    // Grow with accessibility text sizes instead of clipping the CTA row.
    final height = 162 + (textScale - 1).clamp(0.0, 1.0) * 60;
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF102920), Color(0xFF15342A), Color(0xFF21493B)],
              stops: [0, .48, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _HeroOrbitPainter(
                  mint: WorkbenchPalette.mint,
                  amber: palette.gold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(19, 17, 17, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7AF61),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFE7AF61,
                                ).withValues(alpha: .22),
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF9BCFBF),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.15,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (status != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            status!,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Color(0xFF99C9B9),
                              fontFamily: 'Nunito',
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.05,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF7FBF8),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        letterSpacing: .1,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final tag in tags)
                                Container(
                                  height: 25,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: WorkbenchPalette.mint.withValues(
                                      alpha: .07,
                                    ),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: WorkbenchPalette.mint.withValues(
                                        alpha: .24,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    tag,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFB8DDCF),
                                      fontSize: 9.1,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (tags.isNotEmpty) const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: Ink(
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF8CE9D8), Color(0xFF6ED8C6)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .24),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: InkWell(
                              key: const ValueKey('dashboard-hero-cta'),
                              onTap: onCta,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 12,
                                  end: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      ctaLabel,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        color: Color(0xFF12392F),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Symbols.arrow_forward,
                                      size: 14,
                                      color: Color(0xFF12392F),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        height: 38,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8CE9D8), Color(0xFF6ED8C6)],
          ),
          borderRadius: BorderRadius.circular(11),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .24),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          key: const ValueKey('dashboard-hero-cta'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF12392F),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Symbols.arrow_forward,
                  size: 16,
                  color: Color(0xFF12392F),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroOrbitPainter extends CustomPainter {
  const _HeroOrbitPainter({required this.mint, required this.amber});

  final Color mint;
  final Color amber;

  @override
  void paint(Canvas canvas, Size size) {
    final artWidth = math.min(390.0, size.width * .58);
    final dx = size.width - artWidth + 12;
    final scale = artWidth / 390;
    canvas.save();
    canvas.translate(dx, 0);
    canvas.scale(scale);

    void ring(
      double radius,
      Color color, {
      double stroke = 1,
      List<double>? dash,
    }) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color;
      if (dash == null) {
        canvas.drawCircle(const Offset(276, 86), radius, paint);
      } else {
        final path = Path()
          ..addOval(
            Rect.fromCircle(center: const Offset(276, 86), radius: radius),
          );
        for (final metric in path.computeMetrics()) {
          var distance = 0.0;
          while (distance < metric.length) {
            canvas.drawPath(
              metric.extractPath(
                distance,
                math.min(distance + dash[0], metric.length),
              ),
              paint,
            );
            distance += dash[0] + (dash.length > 1 ? dash[1] : 0);
          }
        }
      }
    }

    ring(126, mint.withValues(alpha: .07));
    ring(96, mint.withValues(alpha: .14), dash: [3, 6]);
    canvas.drawCircle(
      const Offset(276, 86),
      63,
      Paint()..color = mint.withValues(alpha: .035),
    );
    ring(63, mint.withValues(alpha: .16));

    final orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..color = mint.withValues(alpha: .14);
    canvas.drawPath(
      Path()
        ..moveTo(144, 170)
        ..cubicTo(221, 48, 322, 24, 389, 93),
      orbit,
    );
    canvas.drawPath(
      Path()
        ..moveTo(195, 190)
        ..cubicTo(246, 119, 317, 123, 372, 168),
      orbit..color = mint.withValues(alpha: .08),
    );
    canvas.drawCircle(
      const Offset(307, 143),
      4.5,
      Paint()..color = mint.withValues(alpha: .85),
    );
    canvas.drawCircle(
      const Offset(307, 143),
      11,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = mint.withValues(alpha: .24),
    );
    canvas.drawCircle(
      const Offset(343, 118),
      2,
      Paint()..color = amber.withValues(alpha: .75),
    );

    final cross = Paint()
      ..strokeWidth = 1
      ..color = mint.withValues(alpha: .28);
    canvas.drawLine(const Offset(309, 24), const Offset(319, 24), cross);
    canvas.drawLine(const Offset(314, 19), const Offset(314, 29), cross);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeroOrbitPainter oldDelegate) =>
      oldDelegate.mint != mint || oldDelegate.amber != amber;
}

class _AgendaItem {
  const _AgendaItem({
    required this.title,
    required this.meta,
    required this.start,
    required this.tag,
    required this.tone,
    this.isAllDay = false,
    this.onTap,
  });

  final String title;
  final String meta;
  final DateTime? start;
  final String tag;
  final DashboardTagTone tone;
  final bool isAllDay;
  final VoidCallback? onTap;
}

/// "接下来" — real calendar countdowns for signed-in users, with upcoming
/// public competitions as the guest fallback.
class DashboardNextUpCard extends ConsumerWidget {
  const DashboardNextUpCard({super.key, this.compact = false});

  /// Phone presentation: only the nearest item, with the card height following
  /// its content instead of reserving the desktop card's fixed 190px.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final now = DateTime.now();
    final signedIn = ref.watch(lkmApiSessionProvider).isSignedIn;
    final countdown = signedIn
        ? ref.watch(
            eventCountdownListProvider(
              const EventCountdownQuery(
                username: 'me',
                includeNotableDays: false,
              ),
            ),
          )
        : null;
    final competitions = ref.watch(dashboardEntriesProvider('competitions'));
    final items = <_AgendaItem>[];
    final countdownItems = countdown?.value?.items
        .where((item) => item.isOngoing || item.endTime.isAfter(now))
        .toList();
    if (countdownItems != null && countdownItems.isNotEmpty) {
      for (final item in countdownItems.take(2)) {
        final sameDay = _sameDay(item.startTime, now);
        final tag = item.isOngoing
            ? 'home.agendaOngoing'.tr()
            : sameDay
            ? (item.startTime.hour >= 17
                  ? 'home.agendaTonight'.tr()
                  : 'home.agendaToday'.tr())
            : 'home.agendaUpcoming'.tr();
        items.add(
          _AgendaItem(
            title: item.title,
            meta: (item.description?.trim().isNotEmpty ?? false)
                ? item.description!.trim()
                : (item.location?.trim().isNotEmpty ?? false)
                ? item.location!.trim()
                : '',
            start: item.isAllDay ? null : item.startTime,
            tag: tag,
            tone: item.isOngoing || !sameDay
                ? DashboardTagTone.accent
                : DashboardTagTone.amber,
            isAllDay: item.isAllDay,
            onTap: () => context.router.push(EventHubRoute(name: 'me')),
          ),
        );
      }
    } else if (competitions.value != null) {
      for (final entry in competitions.value!.take(2)) {
        final tag = entry.trailingTag ?? '';
        items.add(
          _AgendaItem(
            title: entry.title,
            meta: entry.meta ?? entry.subtitleKey.tr(args: entry.args),
            start: entry.startTime,
            tag: tag,
            tone: entry.trailingTone,
            onTap: () => context.router.push(entry.route),
          ),
        );
      }
    }
    final loading =
        (countdown?.isLoading ?? false) ||
        (items.isEmpty && competitions.isLoading);
    final monthDay = DateFormat(
      'EEE · MM.dd',
      'en_US',
    ).format(now).toUpperCase();

    if (compact) {
      return _buildCompact(
        context: context,
        theme: theme,
        palette: palette,
        monthDay: monthDay,
        items: items,
        loading: loading,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (!palette.isDark)
            BoxShadow(
              color: WorkbenchPalette.hero.withValues(alpha: .035),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Material(
        color: palette.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('dashboard-next-up-card'),
          onTap: () => context.router.push(EventHubRoute(name: 'me')),
          hoverColor: palette.panelHover,
          child: SizedBox(
            height: 190,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 11),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: palette.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Symbols.calendar_month,
                            size: 18,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'home.nextUp'.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: palette.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          monthDay,
                          style: TextStyle(
                            color: palette.faint,
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 8.7,
                            letterSpacing: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: loading
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: palette.accent,
                                    ),
                                  )
                                : Text(
                                    'home.agendaEmpty'.tr(),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: palette.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final (index, item) in items.indexed)
                                _AgendaRow(item: item, divider: index > 0),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompact({
    required BuildContext context,
    required ThemeData theme,
    required WorkbenchPalette palette,
    required String monthDay,
    required List<_AgendaItem> items,
    required bool loading,
  }) {
    final shown = items.take(1).toList();
    final linkColor = palette.isDark ? palette.accent : const Color(0xFF0A756D);
    void openCalendar() => context.router.push(EventHubRoute(name: 'me'));

    Widget emptyRow() {
      if (loading) {
        return SizedBox(
          height: 36,
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.accent,
              ),
            ),
          ),
        );
      }
      return SizedBox(
        height: 36,
        child: Row(
          children: [
            Icon(Symbols.event_available, size: 16, color: palette.faint),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'home.agendaEmpty'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                  fontSize: 11.5,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'home.agendaOpenCalendar'.tr(),
              maxLines: 1,
              style: TextStyle(
                color: linkColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(width: 1),
            Icon(Symbols.chevron_right, size: 14, color: linkColor),
          ],
        ),
      );
    }

    final surface = Material(
      color: palette.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('dashboard-next-up-card'),
        onTap: openCalendar,
        hoverColor: palette.panelHover,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 13, 13, 11),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 31,
                    height: 31,
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Symbols.calendar_month,
                      size: 17,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'home.nextUp'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: palette.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    monthDay,
                    style: TextStyle(
                      color: palette.faint,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 8.6,
                      letterSpacing: 1.05,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(width: 1),
                  Icon(Symbols.chevron_right, size: 16, color: palette.faint),
                ],
              ),
              Container(
                margin: const EdgeInsets.only(top: 5),
                padding: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: palette.line.withValues(alpha: .66)),
                  ),
                ),
                child: shown.isEmpty
                    ? emptyRow()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final item in shown)
                            _AgendaRow(
                              item: item,
                              divider: false,
                              compact: true,
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (!palette.isDark)
            BoxShadow(
              color: WorkbenchPalette.hero.withValues(alpha: .035),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: surface,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }
}

class _AgendaRow extends StatelessWidget {
  const _AgendaRow({
    required this.item,
    required this.divider,
    this.compact = false,
  });
  final _AgendaItem item;
  final bool divider;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final now = DateTime.now();
    final start = item.start;
    final time = item.isAllDay
        ? 'home.agendaAllDay'.tr()
        : start == null
        ? '--:--'
        : DateFormat('HH:mm').format(start.toLocal());
    final day = start == null ? '' : _dayLabel(context, start.toLocal(), now);
    final barColor = item.tone == DashboardTagTone.amber
        ? palette.gold
        : (palette.isDark ? palette.accent : const Color(0xFF2FB18E));
    final content = Container(
      constraints: BoxConstraints(minHeight: compact ? 48 : 55),
      padding: EdgeInsets.symmetric(vertical: compact ? 4 : 9, horizontal: 2),
      decoration: BoxDecoration(
        border: divider
            ? Border(top: BorderSide(color: palette.line.withValues(alpha: .7)))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: compact ? 47 : 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.ink,
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (day.isNotEmpty)
                  Text(
                    day,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 10,
                      height: 1.35,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 2,
            height: 31,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.ink,
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
                if (item.meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                      fontSize: 10.3,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.tag.isNotEmpty) ...[
            const SizedBox(width: 8),
            Container(
              height: 23,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: item.tone == DashboardTagTone.amber
                    ? palette.amberSoft
                    : palette.successSoft,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                item.tag,
                style: TextStyle(
                  color: item.tone == DashboardTagTone.amber
                      ? palette.amberInk
                      : palette.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        hoverColor: palette.panelHover,
        child: content,
      ),
    );
  }

  String _dayLabel(BuildContext context, DateTime date, DateTime now) {
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'home.agendaToday'.tr();
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'home.agendaTomorrow'.tr();
    }
    return DateFormat('EEE', context.locale.toLanguageTag()).format(date);
  }
}
