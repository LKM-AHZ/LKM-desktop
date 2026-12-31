import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/models/dashboard_layout.dart';
import 'package:island/dashboard/models/mobile_dashboard_layout.dart';
import 'package:island/dashboard/pods/mobile_dashboard_layout.dart';
import 'package:island/dashboard/widgets/community_cards.dart';
import 'package:island/dashboard/widgets/community_spotlight.dart';
import 'package:island/dashboard/widgets/dash_customize.dart';
import 'package:island/dashboard/widgets/dashboard_hero.dart';
import 'package:island/dashboard/widgets/dashboard_home_header.dart';
import 'package:island/dashboard/widgets/dashboard_utilities.dart';
import 'package:island/route.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardEnabled = ref.watch(
      appSettingsProvider.select((settings) => settings.dashboardEnabled),
    );
    if (!dashboardEnabled) return const _DisabledDashboardRedirect();

    return const AppScaffold(isNoBackground: false, body: DashboardGrid());
  }
}

/// Stands in for the dashboard when it is turned off in settings. Explore
/// becomes the landing surface, so anything that lands on `/` — launch, the
/// back-to-home button, a `/dashboard` deep link — is sent there instead.
class _DisabledDashboardRedirect extends HookConsumerWidget {
  const _DisabledDashboardRedirect();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        // The root router resolves `/explore` through the tab shell; the
        // router scoped to this tab cannot.
        ref.read(routerProvider).navigatePath('/explore');
      });
      return null;
    }, []);

    return const AppScaffold(isNoBackground: false, body: SizedBox.shrink());
  }
}

/// The V2 desktop workbench dashboard.
///
/// Layout, top to bottom:
/// 1. compact greeting + weather + customise
/// 2. dark project card + "up next"
/// 3. mini apps + guest welcome / signed-in personal overview
/// 4. community spotlight (column feature + mixed picks)
/// 5. the four configurable community cards, reached by scrolling
class DashboardGrid extends ConsumerWidget {
  const DashboardGrid({super.key, this.showNavigation = false});

  /// Retained for older embedders; the V2 dashboard no longer draws its own
  /// hamburger button because navigation lives in the workbench shell.
  final bool showNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final safeArea = MediaQuery.paddingOf(context);
    final mobileDashboard = ref.watch(mobileDashboardConfigProvider);

    void customize() => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => const DashboardCustomizationSheet(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final desktop = maxWidth >= 1000;
        final phone = maxWidth < 600;
        final contentPadding = maxWidth >= 1340
            ? 36.0
            : maxWidth >= 900
            ? 28.0
            : 16.0;
        final rightColumn = maxWidth >= 1340
            ? 464.0
            : maxWidth >= 1120
            ? 424.0
            : 390.0;
        final gap = maxWidth >= 1340 ? 22.0 : 18.0;
        final ids = DashboardLayout.resolveCardLayouts(
          desktop
              ? settings.dashboardConfig?.horizontalLayouts
              : settings.dashboardConfig?.verticalLayouts,
        );

        final topRow = desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: DashboardHeroCard()),
                  SizedBox(width: gap),
                  SizedBox(
                    width: rightColumn,
                    child: const DashboardNextUpCard(),
                  ),
                ],
              )
            : const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardHeroCard(),
                  SizedBox(height: 16),
                  DashboardNextUpCard(),
                ],
              );

        final utilityRow = desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: DashboardMiniAppsPanel()),
                  SizedBox(width: gap),
                  SizedBox(
                    width: rightColumn,
                    child: const DashboardIdentityCard(),
                  ),
                ],
              )
            : const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardMiniAppsPanel(),
                  SizedBox(height: 16),
                  DashboardIdentityCard(),
                ],
              );

        final children = <Widget>[];
        if (phone) {
          children.add(
            DashboardHomeHeader(onCustomize: customize, compact: true),
          );
          String? previousId;
          for (final id in mobileDashboard.visibleModuleIds) {
            final module = _buildMobileModule(id);
            if (module == null) continue;
            final gap = _mobileGapBefore(id, previousId);
            if (gap > 0) children.add(SizedBox(height: gap));
            children.add(module);
            previousId = id;
          }
          children.add(const SizedBox(height: 24));
          children.add(
            Center(
              child: Text(
                'startupCommunityMotto'.tr(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.faint,
                  fontSize: 8.5,
                  letterSpacing: 2.5,
                ),
              ),
            ),
          );
        } else {
          children.addAll([
            DashboardHomeHeader(onCustomize: customize),
            topRow,
            const SizedBox(height: 17),
            utilityRow,
            const SizedBox(height: 26),
            const CommunitySpotlight(),
            const SizedBox(height: 38),
            _MoreCommunitySections(ids: ids),
            const SizedBox(height: 27),
            Center(
              child: Text(
                'startupCommunityMotto'.tr(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.faint,
                  fontSize: 10,
                  letterSpacing: 3,
                ),
              ),
            ),
          ]);
        }

        return Theme(
          data: palette.applyTo(theme),
          child: ColoredBox(
            color: palette.canvas,
            child: CustomScrollView(
              key: const PageStorageKey('lkm-home-scroll'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    contentPadding,
                    13,
                    contentPadding,
                    safeArea.bottom + 28,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1360),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget? _buildMobileModule(String id) {
    return switch (id) {
      MobileDashboardModules.hero => const DashboardHeroCard(compact: true),
      MobileDashboardModules.nextUp => const DashboardNextUpCard(compact: true),
      MobileDashboardModules.miniApps => const DashboardMiniAppsPanel(
        compact: true,
      ),
      MobileDashboardModules.overview => const DashboardIdentityCard(
        compact: true,
      ),
      MobileDashboardModules.spotlight => const CommunitySpotlight(
        compact: true,
      ),
      _ when MobileDashboardModules.isCommunity(id) => CommunityDashboardCard(
        kind: id,
        compact: true,
      ),
      _ => null,
    };
  }

  static double _mobileGapBefore(String id, String? previousId) {
    if (previousId == null) return 0;
    if (id == MobileDashboardModules.spotlight) return 23;
    if (MobileDashboardModules.isCommunity(id)) {
      return MobileDashboardModules.isCommunity(previousId) ? 11 : 23;
    }
    return 12;
  }
}

class _MoreCommunitySections extends StatelessWidget {
  const _MoreCommunitySections({required this.ids});
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final labels = <String, String>{
      'questions': 'home.questions'.tr(),
      'projects': 'home.projects'.tr(),
      'columns': 'home.columns'.tr(),
      'competitions': 'home.competitions'.tr(),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showChips = width >= 940;
        final twoColumns = width >= 760;
        final cardWidth = twoColumns ? (width - 18) / 2 : width;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    'home.moreCommunityTitle'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: palette.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'home.moreCommunitySubtitle'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                      fontSize: 10.8,
                    ),
                  ),
                ),
                if (showChips) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (index, id) in ids.indexed) ...[
                            if (index > 0) const SizedBox(width: 6),
                            Container(
                              height: 23,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                              ),
                              decoration: BoxDecoration(
                                color: palette.panel.withValues(alpha: .65),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: palette.line),
                              ),
                              child: Text(
                                '${'${index + 1}'.padLeft(2, '0')} ${labels[id] ?? id}',
                                style: TextStyle(
                                  color: palette.muted,
                                  fontSize: 10,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 13),
            Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                for (final id in ids)
                  SizedBox(
                    width: cardWidth,
                    child: CommunityDashboardCard(kind: id),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
