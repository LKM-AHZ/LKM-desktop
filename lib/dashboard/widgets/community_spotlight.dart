import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

typedef _SpotlightPick = ({DashboardEntry entry, String kind});

/// The large combined community recommendation below "社区正在发生".
///
/// One editorial column feature on the left and three mixed picks (question,
/// project, column) on the right. All text and routes come from the existing
/// public dashboard providers.
class CommunitySpotlight extends ConsumerWidget {
  const CommunitySpotlight({super.key, this.compact = false});

  /// Phone presentation: a shorter warm feature card followed by a separate
  /// compact picks card, instead of stacking the two desktop art panels.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final questions = ref.watch(dashboardEntriesProvider('questions'));
    final projects = ref.watch(dashboardEntriesProvider('projects'));
    final columns = ref.watch(dashboardEntriesProvider('columns'));
    final competitions = ref.watch(dashboardEntriesProvider('competitions'));

    final qs = questions.value ?? const <DashboardEntry>[];
    final ps = projects.value ?? const <DashboardEntry>[];
    final cs = columns.value ?? const <DashboardEntry>[];
    final updates =
        qs.length + ps.length + cs.length + (competitions.value?.length ?? 0);
    final featured = cs.isEmpty ? null : cs.first;
    final picks = <_SpotlightPick>[];

    void addPick(DashboardEntry? entry, String kind) {
      if (entry == null || picks.length >= 3) return;
      if (picks.any((pick) => pick.entry.route == entry.route)) return;
      picks.add((entry: entry, kind: kind));
    }

    addPick(qs.isNotEmpty ? qs.first : null, 'questions');
    addPick(ps.isNotEmpty ? ps.first : null, 'projects');
    for (var index = 1; index < cs.length; index++) {
      addPick(cs[index], 'columns');
    }
    for (var index = 1; index < qs.length; index++) {
      addPick(qs[index], 'questions');
    }
    for (var index = 1; index < ps.length; index++) {
      addPick(ps[index], 'projects');
    }

    final loading =
        questions.isLoading && ps.isEmpty && cs.isEmpty ||
        projects.isLoading && qs.isEmpty && cs.isEmpty ||
        columns.isLoading && qs.isEmpty && ps.isEmpty;
    final failed = questions.hasError || projects.hasError || columns.hasError;
    final hasContent = featured != null || picks.isNotEmpty;

    void retry() {
      ref.invalidate(dashboardEntriesProvider('questions'));
      ref.invalidate(dashboardEntriesProvider('projects'));
      ref.invalidate(dashboardEntriesProvider('columns'));
      ref.invalidate(dashboardEntriesProvider('competitions'));
    }

    void openCommunity() {
      final tabs = TabsRouterScope.of(context, watch: false)?.controller;
      if (tabs != null) {
        final index = tabs.stackData.indexWhere(
          (data) => data.name == ExploreRoute.name,
        );
        if (index >= 0) {
          tabs.setActiveIndex(index);
          return;
        }
      }
      context.router.push(const ExploreRoute());
    }

    if (compact) {
      return _CompactCommunitySpotlight(
        featured: featured,
        picks: picks,
        updates: updates,
        loading: loading,
        failed: failed,
        onRetry: retry,
        onEnterCommunity: openCommunity,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'home.communityTitle'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: palette.ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -.05,
                height: 1.35,
              ),
            ),
            if (updates > 0) ...[
              const SizedBox(width: 9),
              Container(
                height: 22,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: palette.panel.withValues(alpha: .62),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.line),
                ),
                child: Text(
                  'home.communityUpdates'.tr(args: ['$updates']),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.muted,
                    fontSize: 10,
                    height: 1.1,
                  ),
                ),
              ),
            ],
            const Spacer(),
            InkWell(
              key: const ValueKey('dashboard-enter-community'),
              onTap: openCommunity,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'home.enterCommunity'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.isDark
                            ? palette.accent
                            : const Color(0xFF0A756D),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Symbols.arrow_forward,
                      size: 15,
                      color: palette.isDark
                          ? palette.accent
                          : const Color(0xFF0A756D),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        if (!hasContent)
          SizedBox(
            height: 328,
            child: Material(
              color: palette.panel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: palette.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: loading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: palette.accent,
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            failed
                                ? 'home.loadFailed'.tr()
                                : 'home.spotlightEmpty'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                              fontSize: 12,
                            ),
                          ),
                          if (failed) ...[
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: retry,
                              child: Text('retry'.tr()),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          )
        else
          _SpotlightCard(featured: featured, picks: picks),
      ],
    );
  }
}

class _CompactCommunitySpotlight extends StatelessWidget {
  const _CompactCommunitySpotlight({
    required this.featured,
    required this.picks,
    required this.updates,
    required this.loading,
    required this.failed,
    required this.onRetry,
    required this.onEnterCommunity,
  });

  final DashboardEntry? featured;
  final List<_SpotlightPick> picks;
  final int updates;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;
  final VoidCallback onEnterCommunity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final entry = featured;
    final hasContent = entry != null || picks.isNotEmpty;
    final linkColor = palette.isDark ? palette.accent : const Color(0xFF0A756D);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'home.communityTitle'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: palette.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.05,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (updates > 0) ...[
                    const SizedBox(width: 7),
                    Container(
                      height: 21,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: palette.panel.withValues(alpha: .62),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.line),
                      ),
                      child: Text(
                        'home.communityUpdates'.tr(args: ['$updates']),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                          fontSize: 8.9,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              key: const ValueKey('dashboard-enter-community'),
              onTap: onEnterCommunity,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'home.enterCommunity'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: linkColor,
                        fontSize: 10.4,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(Symbols.arrow_forward, size: 13, color: linkColor),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (!hasContent)
          SizedBox(
            height: 196,
            child: Material(
              color: palette.panel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: palette.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: loading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: palette.accent,
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            failed
                                ? 'home.loadFailed'.tr()
                                : 'home.spotlightEmpty'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                              fontSize: 12,
                            ),
                          ),
                          if (failed) ...[
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: onRetry,
                              child: Text('retry'.tr()),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          )
        else ...[
          if (entry != null)
            _CompactFeatureCard(
              entry: entry,
              onRead: () => context.router.push(entry.route),
            ),
          if (entry != null && picks.isNotEmpty) const SizedBox(height: 10),
          if (picks.isNotEmpty) _CompactPicksCard(picks: picks),
        ],
      ],
    );
  }
}

class _CompactFeatureCard extends StatelessWidget {
  const _CompactFeatureCard({required this.entry, required this.onRead});

  final DashboardEntry entry;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final sectionLabel = entry.tags.isNotEmpty
        ? entry.tags.take(2).join(' · ')
        : entry.args.isNotEmpty
        ? entry.args.first
        : '';
    final author = entry.args.length > 1 ? entry.args[1] : '';
    final date = entry.publishedAt;
    final metaParts = <String>[
      if (date != null)
        DateFormat('MMM d', context.locale.toLanguageTag()).format(date),
      if (entry.trailingTag?.isNotEmpty ?? false) entry.trailingTag!,
    ];
    return Container(
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4ECDA), Color(0xFFF1E4CA), Color(0xFFECD9B9)],
          stops: [0, .48, 1],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/images/dashboard_featured_coffee.svg',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            excludeFromSemantics: true,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFFF4ECDA).withValues(alpha: .97),
                  const Color(0xFFF4ECDA).withValues(alpha: .88),
                  const Color(0xFFF4ECDA).withValues(alpha: .35),
                  const Color(0xFFF4ECDA).withValues(alpha: 0),
                ],
                stops: const [0, .46, .68, .88],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 15, 17, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 24,
                      padding: const EdgeInsetsDirectional.only(
                        start: 7,
                        end: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF173E32),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Symbols.auto_stories,
                            size: 12,
                            color: Color(0xFF88DDCB),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'home.columns'.tr(),
                            style: const TextStyle(
                              color: Color(0xFFEEF8F3),
                              fontSize: 9.2,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (sectionLabel.isNotEmpty) ...[
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          sectionLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF8C7057),
                            fontSize: 9.4,
                            height: 1.3,
                            letterSpacing: .1,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 11),
                SizedBox(
                  width: 206,
                  child: _FeatureTitle(
                    text: entry.title,
                    warm: true,
                    compact: true,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(-.35, -.45),
                          radius: .95,
                          colors: [
                            Color(0xFFE4AD60),
                            Color(0xFFC78438),
                            Color(0xFFA56327),
                          ],
                          stops: [0, .58, 1],
                        ),
                      ),
                      child: Text(
                        author.isEmpty ? '文' : author.substring(0, 1),
                        style: const TextStyle(
                          color: Color(0xFFFFF8EC),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF4B3324),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                          if (metaParts.isNotEmpty)
                            Text(
                              metaParts.join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF8D7058),
                                fontSize: 8.3,
                                height: 1.4,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: const Color(0xFFFFFCF4).withValues(alpha: .86),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: const Color(0xFF634427).withValues(alpha: .14),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const ValueKey('dashboard-spotlight-read'),
                        onTap: onRead,
                        child: SizedBox(
                          height: 28,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 10,
                              end: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'home.readArticle'.tr(),
                                  style: const TextStyle(
                                    color: Color(0xFF5A3B25),
                                    fontSize: 9.1,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Symbols.arrow_outward,
                                  size: 12,
                                  color: Color(0xFF5A3B25),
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
    );
  }
}

class _CompactPicksCard extends StatelessWidget {
  const _CompactPicksCard({required this.picks});

  final List<_SpotlightPick> picks;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 13, 3),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line),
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
        children: [
          Row(
            children: [
              Text(
                'home.weeklyPicks'.tr(),
                style: TextStyle(
                  color: palette.inkSoft,
                  fontSize: 10.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .42,
                  height: 1.3,
                ),
              ),
              const Spacer(),
              Text(
                'home.curatedLabel'.tr(),
                style: TextStyle(
                  color: palette.faint,
                  fontSize: 9,
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          for (final (index, pick) in picks.indexed)
            _CompactPickRow(pick: pick, index: index),
        ],
      ),
    );
  }
}

class _CompactPickRow extends StatelessWidget {
  const _CompactPickRow({required this.pick, required this.index});

  final _SpotlightPick pick;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final entry = pick.entry;
    final meta = switch (pick.kind) {
      'questions' => 'home.pickQuestionMeta'.tr(args: entry.args),
      'projects' => 'home.pickProjectMeta'.tr(
        args: [
          entry.roles.isNotEmpty
              ? entry.roles.join(' / ')
              : (entry.args.length > 1 ? entry.args[1] : ''),
        ],
      ),
      _ => 'home.pickColumnMeta'.tr(
        args: [
          entry.args.isNotEmpty ? entry.args[0] : '',
          entry.args.length > 1 ? entry.args[1] : '',
        ],
      ),
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.router.push(entry.route),
        hoverColor: palette.panelHover,
        child: Container(
          constraints: const BoxConstraints(minHeight: 55),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: palette.line.withValues(alpha: .62)),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      '${index + 1}'.padLeft(2, '0'),
                      style: TextStyle(
                        color: palette.accent,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 9.2,
                        letterSpacing: .4,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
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
                        fontSize: 12.4,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 9.4,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.panel,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.line),
                ),
                child: Icon(
                  Symbols.arrow_outward,
                  size: 13,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.featured, required this.picks});

  final DashboardEntry? featured;
  final List<_SpotlightPick> picks;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 860;
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.line.withValues(alpha: .92)),
        );
        final content = narrow
            ? Column(
                children: [
                  SizedBox(height: 328, child: _FeatureArt(featured: featured)),
                  SizedBox(height: 300, child: _PicksPanel(picks: picks)),
                ],
              )
            : SizedBox(
                height: 328,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 462, child: _FeatureArt(featured: featured)),
                    Expanded(flex: 538, child: _PicksPanel(picks: picks)),
                  ],
                ),
              );
        return Material(
          color: palette.panel,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          elevation: 0,
          child: content,
        );
      },
    );
  }
}

class _FeatureArt extends StatelessWidget {
  const _FeatureArt({required this.featured});
  final DashboardEntry? featured;

  @override
  Widget build(BuildContext context) {
    final entry = featured;
    final title = entry?.title ?? 'home.spotlightEmpty'.tr();
    final sectionLabel = entry == null
        ? ''
        : entry.tags.isNotEmpty
        ? entry.tags.take(2).join(' · ')
        : entry.args.isNotEmpty
        ? entry.args.first
        : '';
    final author = entry != null && entry.args.length > 1 ? entry.args[1] : '';
    final date = entry?.publishedAt;
    final metaParts = <String>[
      if (date != null)
        DateFormat('MMM d', context.locale.toLanguageTag()).format(date),
      if (entry?.trailingTag?.isNotEmpty ?? false) entry!.trailingTag!,
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4ECDA), Color(0xFFF1E4CA), Color(0xFFECD9B9)],
          stops: [0, .48, 1],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              'assets/images/dashboard_featured_coffee.svg',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              excludeFromSemantics: true,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFFF1E4CA).withValues(alpha: .48),
                    const Color(0xFFF1E4CA).withValues(alpha: 0),
                  ],
                  stops: const [0, .68],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 21, 20, 19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry != null)
                    Row(
                      children: [
                        Container(
                          height: 25,
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            end: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF173E32),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Symbols.auto_stories,
                                size: 13,
                                color: Color(0xFF88DDCB),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'home.columns'.tr(),
                                style: const TextStyle(
                                  color: Color(0xFFEEF8F3),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (sectionLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              sectionLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF8C7057),
                                fontSize: 10.3,
                                height: 1.3,
                                letterSpacing: .1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 282),
                    child: _FeatureTitle(text: title, warm: entry != null),
                  ),
                  const Spacer(),
                  if (entry != null)
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: Alignment(-.35, -.45),
                              radius: .95,
                              colors: [
                                Color(0xFFE4AD60),
                                Color(0xFFC78438),
                                Color(0xFFA56327),
                              ],
                              stops: [0, .58, 1],
                            ),
                          ),
                          child: Text(
                            author.isEmpty ? '文' : author.substring(0, 1),
                            style: const TextStyle(
                              color: Color(0xFFFFF8EC),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF4B3324),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                              if (metaParts.isNotEmpty)
                                Text(
                                  metaParts.join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF8D7058),
                                    fontSize: 9.5,
                                    height: 1.4,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: const Color(0xFFFFFCF4).withValues(alpha: .82),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: const Color(
                                0xFF634427,
                              ).withValues(alpha: .14),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const ValueKey('dashboard-spotlight-read'),
                            onTap: () => context.router.push(entry.route),
                            child: SizedBox(
                              height: 30,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 12,
                                  end: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'home.readArticle'.tr(),
                                      style: const TextStyle(
                                        color: Color(0xFF5A3B25),
                                        fontSize: 10.3,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Symbols.arrow_outward,
                                      size: 13,
                                      color: Color(0xFF5A3B25),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (entry != null) ...[
                    const SizedBox(height: 7),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'home.coffeeCaption'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF755638).withValues(alpha: .58),
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 8,
                          letterSpacing: .88,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTitle extends StatelessWidget {
  const _FeatureTitle({
    required this.text,
    required this.warm,
    this.compact = false,
  });
  final String text;
  final bool warm;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    var display = text.trim();
    if (!display.contains('\n')) {
      final comma = display.indexOf('，');
      if (comma >= 0 && comma < display.length - 1) {
        display =
            '${display.substring(0, comma + 1)}\n${display.substring(comma + 1)}';
      }
    }
    final baseStyle = TextStyle(
      color: const Color(0xFF4C3324),
      fontFamily: 'SimSun',
      fontFamilyFallback: [
        'Songti SC',
        'Noto Serif CJK SC',
        'Noto Serif SC',
        'serif',
      ],
      fontSize: compact ? 23 : 30,
      fontWeight: FontWeight.w700,
      height: compact ? 1.48 : 1.52,
      letterSpacing: .3,
      shadows: [Shadow(color: Color(0x73FFF8E8), offset: Offset(0, 1))],
    );
    final highlight = warm ? '热力学' : '';
    if (highlight.isEmpty || !display.contains(highlight)) {
      return Text(
        display,
        maxLines: compact ? 2 : 3,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }
    final children = <InlineSpan>[];
    var remaining = display;
    while (remaining.isNotEmpty) {
      final index = remaining.indexOf(highlight);
      if (index < 0) {
        children.add(TextSpan(text: remaining));
        break;
      }
      if (index > 0) {
        children.add(TextSpan(text: remaining.substring(0, index)));
      }
      children.add(
        const TextSpan(
          text: '热力学',
          style: TextStyle(color: Color(0xFF985823)),
        ),
      );
      remaining = remaining.substring(index + highlight.length);
    }
    return Text.rich(
      TextSpan(style: baseStyle, children: children),
      maxLines: compact ? 2 : 3,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _PicksPanel extends StatelessWidget {
  const _PicksPanel({required this.picks});
  final List<_SpotlightPick> picks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.panel, palette.panel.withValues(alpha: .96)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(27, 20, 25, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'home.weeklyPicks'.tr(),
                style: TextStyle(
                  color: palette.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .45,
                  height: 1.3,
                ),
              ),
              const Spacer(),
              Text(
                'home.curatedLabel'.tr(),
                style: TextStyle(
                  color: palette.faint,
                  fontSize: 9.8,
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: picks.isEmpty
                ? Center(
                    child: Text(
                      'home.spotlightEmpty'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 12,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (final (index, pick) in picks.indexed)
                        Expanded(
                          child: _PickRow(
                            pick: pick,
                            index: index,
                            divider: index < picks.length - 1,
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

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.pick,
    required this.index,
    required this.divider,
  });

  final _SpotlightPick pick;
  final int index;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final entry = pick.entry;
    final meta = switch (pick.kind) {
      'questions' => 'home.pickQuestionMeta'.tr(args: entry.args),
      'projects' => 'home.pickProjectMeta'.tr(
        args: [
          entry.roles.isNotEmpty
              ? entry.roles.join(' / ')
              : (entry.args.length > 1 ? entry.args[1] : ''),
        ],
      ),
      _ => 'home.pickColumnMeta'.tr(
        args: [
          entry.args.isNotEmpty ? entry.args[0] : '',
          entry.args.length > 1 ? entry.args[1] : '',
        ],
      ),
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.router.push(entry.route),
        hoverColor: palette.panelHover,
        child: Container(
          decoration: BoxDecoration(
            border: divider
                ? Border(
                    bottom: BorderSide(
                      color: palette.line.withValues(alpha: .6),
                    ),
                  )
                : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 27,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${index + 1}'.padLeft(2, '0'),
                      style: TextStyle(
                        color: palette.accent,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 9.5,
                        letterSpacing: .7,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 10.2,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 29,
                height: 29,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.panel,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.line),
                ),
                child: Icon(
                  Symbols.arrow_outward,
                  size: 14,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
