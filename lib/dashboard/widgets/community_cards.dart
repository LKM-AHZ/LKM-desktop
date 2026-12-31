import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/exam/pods/exam_pod.dart';
import 'package:island/hub/pods/hub_pod.dart';
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum DashboardTagTone { neutral, amber, accent }

class DashboardEntry {
  const DashboardEntry(
    this.title,
    this.subtitleKey,
    this.args,
    this.route, {
    this.meta,
    this.trailingTag,
    this.trailingTone = DashboardTagTone.neutral,
    this.cover,
    this.tags = const [],
    this.roles = const [],
    this.progress = 0,
    this.isOwned = false,
    this.startTime,
    this.publishedAt,
  });

  final String title;

  /// Legacy localized format used by the old compact rows and the home preview
  /// fixtures. V2 rows prefer [meta] + [trailingTag].
  final String subtitleKey;
  final List<String> args;
  final PageRouteInfo route;
  final String? meta;
  final String? trailingTag;
  final DashboardTagTone trailingTone;
  final String? cover;
  final List<String> tags;
  final List<String> roles;
  final int progress;
  final bool isOwned;
  final DateTime? startTime;
  final DateTime? publishedAt;
}

/// Each section owns its request/error/retry; a failure never hides the rest.
final dashboardEntriesProvider = FutureProvider.autoDispose
    .family<List<DashboardEntry>, String>((ref, kind) async {
      final session = ref.watch(lkmApiSessionProvider);
      final now = DateTime.now();
      switch (kind) {
        case 'questions':
          // ponytail: rank/filter one 50-row page; use server-side eligibility
          // filters if the service later exposes them.
          final page = await session.run(
            () => ref.watch(qaApiProvider).questions(sort: 'bounty', limit: 50),
          );
          return page.items
              .where(
                (q) =>
                    q.isOpen &&
                    q.bountyTotal > q.bountyDistributed &&
                    (q.bountyExpiresAt == null ||
                        q.bountyExpiresAt!.isAfter(now)),
              )
              .take(5)
              .map((q) {
                final remaining = q.bountyTotal - q.bountyDistributed;
                return DashboardEntry(
                  q.title,
                  'home.bounty',
                  ['$remaining', q.authorName],
                  QaDetailRoute(id: q.id),
                  meta: 'home.questionAuthor'.tr(args: [q.authorName]),
                  trailingTag: 'home.pointsValue'.tr(args: ['$remaining']),
                  trailingTone: DashboardTagTone.amber,
                );
              })
              .toList();
        case 'projects':
          final me = ref.watch(lkmMeProvider).value;
          final projects = await ref.watch(projectsProvider.future);
          final recruiting = projects.where((p) => p.isRecruiting).toList()
            ..sort(
              (a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0),
            );
          return recruiting.take(5).map((p) {
            final owned =
                me != null &&
                (p.applicantId == me.id ||
                    p.members.any((member) => member.userId == me.id));
            return DashboardEntry(
              p.title,
              'home.projectDetail',
              [p.summary, p.recruitingRoles.join(' / ')],
              ProjectDetailRoute(id: p.id),
              meta: p.summary.isNotEmpty
                  ? p.summary
                  : p.recruitingRoles.join(' / '),
              trailingTag: 'home.tagRecruiting'.tr(),
              trailingTone: DashboardTagTone.accent,
              tags: p.tags,
              roles: p.recruitingRoles,
              progress: p.progress,
              isOwned: owned,
            );
          }).toList();
        case 'columns':
          // GraphQL cost budget rejects >21 rows for the 24-field item set
          // (1000 / ~45 per row); 50 failed with "query exceeds cost budget".
          final page = await session.run(
            () => ref
                .watch(contentApiProvider)
                .items(contentType: 'column_post', pageSize: 20),
          );
          final featured = page.items.where((p) => p.isFeatured).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return featured.take(5).map((p) {
            final minutes = (p.content.length ~/ 500) + 1;
            return DashboardEntry(
              p.title,
              'home.columnDetail',
              [p.columnTitle, p.authorName],
              ContentDetailRoute(id: p.id),
              meta: [
                p.columnTitle,
                p.authorName,
              ].where((v) => v.trim().isNotEmpty).join(' · '),
              trailingTag: 'home.readMinutes'.tr(args: ['$minutes']),
              trailingTone: DashboardTagTone.neutral,
              cover: p.cover,
              tags: p.tags,
              publishedAt: p.publishedAt ?? p.createdAt,
            );
          }).toList();
        case 'competitions':
          final page = await ref.watch(examsProvider('competition').future);
          return page.items
              .where(
                (e) =>
                    e.isPublished &&
                    (e.endsAt == null || e.endsAt!.isAfter(now)),
              )
              .take(5)
              .map((e) {
                final upcoming = e.startsAt != null && e.startsAt!.isAfter(now);
                return DashboardEntry(
                  e.title,
                  upcoming
                      ? 'home.competitionUpcoming'
                      : 'home.competitionOpen',
                  [e.subject, '${e.timeLimitMin}'],
                  ExamDetailRoute(id: e.id),
                  meta: 'home.examMeta'.tr(
                    args: [e.subject, '${e.timeLimitMin}'],
                  ),
                  trailingTag:
                      (upcoming ? 'home.agendaUpcoming' : 'home.agendaOngoing')
                          .tr(),
                  trailingTone: upcoming
                      ? DashboardTagTone.amber
                      : DashboardTagTone.accent,
                  startTime: e.startsAt,
                );
              })
              .toList();
        default:
          throw ArgumentError.value(kind, 'kind');
      }
    }, retry: (_, _) => null);

class CommunityDashboardCard extends ConsumerWidget {
  const CommunityDashboardCard({
    super.key,
    required this.kind,
    this.compact = false,
  });
  final String kind;

  /// Phone presentation: tighter header/rows, first two entries only.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final (
      IconData icon,
      String title,
      PageRouteInfo route,
      String countKey,
    ) = switch (kind) {
      'questions' => (
        Symbols.help_center,
        'home.questions'.tr(),
        HubRoute(),
        'home.countOngoing',
      ),
      'projects' => (
        Symbols.rocket_launch,
        'home.projects'.tr(),
        HubRoute(initialTab: 2),
        'home.countRecruiting',
      ),
      'columns' => (
        Symbols.auto_stories,
        'home.columns'.tr(),
        HubRoute(initialTab: 1),
        'home.countFeatured',
      ),
      _ => (
        Symbols.emoji_events,
        'home.competitions'.tr(),
        const ExamHallRoute(),
        'home.countCompetitions',
      ),
    };
    final footerLabel = switch (kind) {
      'questions' => 'home.viewAllQuestions'.tr(),
      'projects' => 'home.viewAllProjects'.tr(),
      'columns' => 'home.readAllColumns'.tr(),
      _ => 'home.enterExamHall'.tr(),
    };

    void refresh() {
      ref.invalidate(dashboardEntriesProvider(kind));
      if (kind == 'projects') ref.invalidate(projectsProvider);
      if (kind == 'competitions') {
        ref.invalidate(examsProvider('competition'));
      }
    }

    final value = ref.watch(dashboardEntriesProvider(kind));
    final count = value.value?.length ?? 0;

    return Material(
      color: palette.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: DecoratedBox(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: compact ? 50 : 58,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: compact ? 14 : 18,
                  end: compact ? 8 : 11,
                ),
                child: Row(
                  children: [
                    Container(
                      width: compact ? 30 : 32,
                      height: compact ? 30 : 32,
                      decoration: BoxDecoration(
                        color: palette.accentSoft,
                        borderRadius: BorderRadius.circular(compact ? 9 : 10),
                      ),
                      child: Icon(
                        icon,
                        size: compact ? 16 : 18,
                        color: palette.accent,
                      ),
                    ),
                    SizedBox(width: compact ? 9 : 10),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: palette.ink,
                                fontSize: compact ? 15 : 16.5,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (count > 0) ...[
                            SizedBox(width: compact ? 6 : 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: palette.soft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                countKey.tr(args: ['$count']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.muted,
                                  fontSize: compact ? 9.4 : 10.5,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'refresh'.tr(),
                      onPressed: refresh,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      iconSize: compact ? 16 : 18,
                      color: palette.muted,
                      icon: const Icon(Symbols.refresh),
                    ),
                  ],
                ),
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: palette.line.withValues(alpha: .62),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: value.when(
                skipLoadingOnRefresh: true,
                loading: () =>
                    _EntriesSkeleton(palette: palette, compact: compact),
                error: (_, _) => _SectionError(onRetry: refresh),
                data: (entries) => entries.isEmpty
                    ? _EmptyHint(text: 'home.empty'.tr())
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (index, entry)
                              in entries.take(compact ? 2 : 3).indexed)
                            _CommunityEntryRow(
                              entry: entry,
                              index: index,
                              compact: compact,
                            ),
                        ],
                      ),
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: palette.line.withValues(alpha: .62),
            ),
            SizedBox(
              height: compact ? 41 : 46,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: compact ? 14 : 18),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    key: ValueKey('dashboard-card-open-$kind'),
                    onTap: () => context.router.push(route),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            footerLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.isDark
                                  ? palette.accent
                                  : const Color(0xFF0A756D),
                              fontSize: compact ? 10.5 : 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: compact ? 4 : 6),
                          Icon(
                            Symbols.arrow_forward,
                            size: compact ? 14 : 15,
                            color: palette.isDark
                                ? palette.accent
                                : const Color(0xFF0A756D),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityEntryRow extends StatelessWidget {
  const _CommunityEntryRow({
    required this.entry,
    required this.index,
    this.compact = false,
  });
  final DashboardEntry entry;
  final int index;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final meta = entry.meta ?? entry.subtitleKey.tr(args: entry.args);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.router.push(entry.route),
        hoverColor: palette.panelHover,
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 54 : 62),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 18,
            vertical: compact ? 7 : 9,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.line.withValues(alpha: .55)),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: compact ? 23 : 24,
                child: Text(
                  '${index + 1}'.padLeft(2, '0'),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 10.4 : 11.5,
                    letterSpacing: .4,
                    color: palette.accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(width: compact ? 8 : 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.ink,
                        fontSize: compact ? 12.2 : 14,
                        fontWeight: compact ? FontWeight.w700 : FontWeight.w600,
                        height: 1.45,
                        letterSpacing: .05,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: compact ? 9.5 : 11.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.trailingTag != null) ...[
                SizedBox(width: compact ? 7 : 10),
                _DashboardTag(
                  label: entry.trailingTag!,
                  tone: entry.trailingTone,
                  emphasizedNumber:
                      entry.trailingTone == DashboardTagTone.amber,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTag extends StatelessWidget {
  const _DashboardTag({
    required this.label,
    required this.tone,
    this.emphasizedNumber = false,
  });

  final String label;
  final DashboardTagTone tone;
  final bool emphasizedNumber;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final (background, foreground) = switch (tone) {
      DashboardTagTone.amber => (palette.amberSoft, palette.amberInk),
      DashboardTagTone.accent => (palette.successSoft, palette.accent),
      DashboardTagTone.neutral => (Colors.transparent, palette.muted),
    };
    final text = Text(
      label,
      style: TextStyle(
        color: foreground,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: .1,
      ),
    );
    if (tone == DashboardTagTone.neutral) {
      return Padding(padding: const EdgeInsets.only(right: 2), child: text);
    }
    // Only point bounties ("120 积分") split out a prominent number. Other
    // amber labels such as "即将开始" are plain status copy.
    final emphasizeNumber = emphasizedNumber && label.contains(' ');
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: emphasizeNumber
          ? Text.rich(
              TextSpan(
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                children: [
                  TextSpan(
                    text: label.split(' ').first,
                    style: const TextStyle(fontFamily: 'Nunito', fontSize: 12),
                  ),
                  TextSpan(text: label.substring(label.indexOf(' '))),
                ],
              ),
            )
          : text,
    );
  }
}

class _EntriesSkeleton extends StatelessWidget {
  const _EntriesSkeleton({required this.palette, this.compact = false});
  final WorkbenchPalette palette;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < (compact ? 2 : 3); i++)
          Container(
            height: compact ? 54 : 62,
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.line.withValues(alpha: .55)),
              ),
            ),
            child: Row(
              children: [
                _skeleton(palette, 18, 10),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _skeleton(palette, 150 + (i % 2) * 40, 11),
                      const SizedBox(height: 7),
                      _skeleton(palette, 100, 9),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _skeleton(WorkbenchPalette palette, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        children: [
          Text(
            'home.loadFailed'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(onPressed: onRetry, child: Text('retry'.tr())),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: palette.muted, fontSize: 12),
        ),
      ),
    );
  }
}
