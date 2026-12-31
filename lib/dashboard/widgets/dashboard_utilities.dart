import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/auth/widgets/login_modal.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/users_api.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/exam/pods/exam_pod.dart';
import 'package:island/mini_apps/models/mini_app_manifest.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

const _featuredMiniAppIds = ['notes', 'pomodoro'];

/// The V2 "小程序" panel. It surfaces the bundled Notes and Pomodoro apps from
/// the real manifest catalogue and links to the full mini app hub.
class DashboardMiniAppsPanel extends ConsumerWidget {
  const DashboardMiniAppsPanel({super.key, this.compact = false});

  /// Phone presentation: one compact card with three sideways tool tiles.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (compact) return const _CompactMiniAppsPanel();
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final catalog = ref.watch(miniAppCatalogProvider);
    final locale = context.locale.toLanguageTag();

    return Container(
      height: 186,
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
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
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Symbols.apps, size: 18, color: palette.accent),
              ),
              const SizedBox(width: 9),
              Text(
                'miniApps.title'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: palette.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  'home.miniAppsCommon'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.faint,
                    fontSize: 10,
                    letterSpacing: .1,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                key: const ValueKey('dashboard-manage-mini-apps'),
                onTap: () => context.router.pushPath('/mini-apps'),
                borderRadius: BorderRadius.circular(7),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'home.manageMiniApps'.tr(),
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 10.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        Symbols.chevron_right,
                        size: 15,
                        color: palette.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: catalog.when(
              skipLoadingOnRefresh: true,
              loading: () => const Row(
                children: [
                  Expanded(child: _MiniTileSkeleton()),
                  SizedBox(width: 12),
                  Expanded(child: _MiniTileSkeleton()),
                  SizedBox(width: 12),
                  Expanded(child: _MiniTileSkeleton()),
                ],
              ),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'miniApps.loadFailed'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 11.5,
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(miniAppCatalogProvider),
                      child: Text('miniApps.retry'.tr()),
                    ),
                  ],
                ),
              ),
              data: (apps) {
                final byId = {for (final app in apps) app.id: app};
                final featured = [
                  for (final id in _featuredMiniAppIds)
                    if (byId[id] != null) byId[id]!,
                ];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, app) in featured.indexed) ...[
                      if (index > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _MiniAppTile(
                          app: app,
                          locale: locale,
                          palette: palette,
                        ),
                      ),
                    ],
                    if (featured.isNotEmpty) const SizedBox(width: 12),
                    Expanded(child: _AllMiniAppsTile(palette: palette)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMiniAppsPanel extends ConsumerWidget {
  const _CompactMiniAppsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final catalog = ref.watch(miniAppCatalogProvider);
    final locale = context.locale.toLanguageTag();

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 13),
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
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Symbols.apps, size: 17, color: palette.accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'miniApps.title'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'home.miniAppsCommon'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: TextStyle(
                          color: palette.faint,
                          fontSize: 9.3,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const ValueKey('dashboard-manage-mini-apps'),
                onTap: () => context.router.pushPath('/mini-apps'),
                borderRadius: BorderRadius.circular(7),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'home.manageMiniApps'.tr(),
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      Icon(
                        Symbols.chevron_right,
                        size: 14,
                        color: palette.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          catalog.when(
            skipLoadingOnRefresh: true,
            loading: () => const Row(
              children: [
                Expanded(child: _CompactToolSkeleton()),
                SizedBox(width: 7),
                Expanded(child: _CompactToolSkeleton()),
                SizedBox(width: 7),
                Expanded(child: _CompactToolSkeleton()),
              ],
            ),
            error: (_, _) => SizedBox(
              height: 58,
              child: Center(
                child: Text(
                  'miniApps.loadFailed'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.muted,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            data: (apps) {
              final byId = {for (final app in apps) app.id: app};
              final featured = [
                for (final id in _featuredMiniAppIds)
                  if (byId[id] != null) byId[id]!,
              ];
              return Row(
                children: [
                  for (final (index, app) in featured.indexed) ...[
                    if (index > 0) const SizedBox(width: 7),
                    Expanded(
                      child: _CompactMiniAppTile(
                        app: app,
                        locale: locale,
                        palette: palette,
                      ),
                    ),
                  ],
                  if (featured.isNotEmpty) const SizedBox(width: 7),
                  Expanded(child: _CompactAllMiniAppsTile(palette: palette)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CompactMiniAppTile extends StatelessWidget {
  const _CompactMiniAppTile({
    required this.app,
    required this.locale,
    required this.palette,
  });

  final MiniAppManifest app;
  final String locale;
  final WorkbenchPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (
      IconData icon,
      Color iconColor,
      Color iconBackground,
    ) = switch (app.id) {
      'notes' => (Symbols.edit_note, palette.accent, palette.accentSoft),
      'pomodoro' => (Symbols.timer, palette.gold, palette.amberSoft),
      _ => (Symbols.extension, palette.muted, palette.soft),
    };
    final warm = app.id == 'pomodoro';
    final isDark = palette.isDark;
    final background = isDark
        ? palette.soft.withValues(alpha: .55)
        : (warm ? const Color(0xFFFDF7EC) : const Color(0xFFF4F8F5));
    final border = isDark
        ? palette.line
        : (warm ? const Color(0xFFF3EAD9) : const Color(0xFFE8EEE8));
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: border),
        ),
        child: InkWell(
          key: ValueKey('dashboard-mini-app-${app.id}'),
          onTap: () => context.router.pushPath('/mini-apps/${app.id}'),
          borderRadius: BorderRadius.circular(11),
          hoverColor: palette.accent.withValues(alpha: .07),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 7, end: 6),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 15, color: iconColor),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          app.name(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.ink,
                            fontSize: 11.2,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          app.description(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                            fontSize: 8.7,
                            height: 1.35,
                          ),
                        ),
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
}

class _CompactAllMiniAppsTile extends StatelessWidget {
  const _CompactAllMiniAppsTile({required this.palette});

  final WorkbenchPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = palette.isDark
        ? palette.soft.withValues(alpha: .4)
        : const Color(0xFFFAFAF6);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: palette.line),
        ),
        child: InkWell(
          key: const ValueKey('dashboard-mini-apps-all'),
          onTap: () => context.router.pushPath('/mini-apps'),
          borderRadius: BorderRadius.circular(11),
          hoverColor: palette.accent.withValues(alpha: .07),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 7, end: 6),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.isDark
                          ? palette.soft
                          : const Color(0xFFEDF1EB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Symbols.grid_view,
                      size: 15,
                      color: palette.muted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'home.allMiniApps'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.ink,
                            fontSize: 11.2,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'home.allMiniAppsDescription'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                            fontSize: 8.7,
                            height: 1.35,
                          ),
                        ),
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
}

class _CompactToolSkeleton extends StatelessWidget {
  const _CompactToolSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: palette.soft.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: palette.line.withValues(alpha: .9)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: palette.soft,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(child: Container(height: 8, color: palette.soft)),
        ],
      ),
    );
  }
}

class _MiniAppTile extends StatelessWidget {
  const _MiniAppTile({
    required this.app,
    required this.locale,
    required this.palette,
  });

  final MiniAppManifest app;
  final String locale;
  final WorkbenchPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (
      IconData icon,
      Color iconColor,
      Color iconBackground,
    ) = switch (app.id) {
      'notes' => (Symbols.edit_note, palette.accent, palette.accentSoft),
      'pomodoro' => (Symbols.timer, palette.gold, palette.amberSoft),
      _ => (Symbols.extension, palette.muted, palette.soft),
    };
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: palette.isDark
              ? palette.soft.withValues(alpha: .55)
              : const Color(0xFFF6F6F1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.line.withValues(alpha: .9)),
        ),
        child: InkWell(
          key: ValueKey('dashboard-mini-app-${app.id}'),
          onTap: () => context.router.pushPath('/mini-apps/${app.id}'),
          borderRadius: BorderRadius.circular(12),
          hoverColor: palette.accent.withValues(alpha: .07),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 19, color: iconColor),
                    ),
                    const Spacer(),
                    Text(
                      app.name(locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.ink,
                        fontSize: 12.3,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      app.description(locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 10.2,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Icon(Symbols.add, size: 16, color: palette.faint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllMiniAppsTile extends StatelessWidget {
  const _AllMiniAppsTile({required this.palette});
  final WorkbenchPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: palette.panel.withValues(alpha: .45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.line),
        ),
        child: InkWell(
          key: const ValueKey('dashboard-mini-apps-all'),
          onTap: () => context.router.pushPath('/mini-apps'),
          borderRadius: BorderRadius.circular(12),
          hoverColor: palette.accent.withValues(alpha: .07),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.soft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Symbols.apps, size: 19, color: palette.muted),
                    ),
                    const Spacer(),
                    Text(
                      'home.allMiniApps'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.ink,
                        fontSize: 12.3,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'home.allMiniAppsDescription'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 10.2,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Icon(Symbols.add, size: 16, color: palette.faint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTileSkeleton extends StatelessWidget {
  const _MiniTileSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.soft.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line.withValues(alpha: .9)),
      ),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: palette.soft,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const Spacer(),
          Container(width: 62, height: 10, color: palette.soft),
          const SizedBox(height: 6),
          Container(width: 110, height: 8, color: palette.soft),
        ],
      ),
    );
  }
}

/// One slot, two states: a guest welcome card or the signed-in personal
/// overview. Both share the same height so the surrounding grid never jumps
/// when the session changes.
class DashboardIdentityCard extends ConsumerWidget {
  const DashboardIdentityCard({super.key, this.compact = false});

  /// Phone presentation: a single-row overview or a compact sign-in strip.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(lkmApiSessionProvider).isSignedIn;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: compact
          ? (signedIn
                ? _MemberOverviewCard(
                    key: const ValueKey('member-overview'),
                    compact: true,
                  )
                : _GuestWelcomeCard(
                    key: const ValueKey('guest-welcome'),
                    compact: true,
                  ))
          : (signedIn
                ? const _MemberOverviewCard(key: ValueKey('member-overview'))
                : const _GuestWelcomeCard(key: ValueKey('guest-welcome'))),
    );
  }
}

class _GuestWelcomeCard extends StatelessWidget {
  const _GuestWelcomeCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) return const _CompactGuestWelcomeCard();
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final dark = palette.isDark;
    final primary = dark ? palette.accent : const Color(0xFF0A756D);
    final onPrimary = dark ? WorkbenchPalette.hero : Colors.white;
    final traits = [
      (Symbols.paid, 'home.guestTraitPoints'.tr()),
      (Symbols.workspace_premium, 'home.guestTraitCertificates'.tr()),
      (Symbols.forum, 'home.guestTraitChats'.tr()),
      (Symbols.notifications, 'home.guestTraitNotifications'.tr()),
    ];
    return Container(
      key: const ValueKey('dashboard-guest-card'),
      height: 186,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? palette.line : const Color(0xFFD4E5DD),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  Color.alphaBlend(
                    palette.accent.withValues(alpha: .13),
                    palette.panel,
                  ),
                  palette.panel,
                ]
              : const [Color(0xFFE7F3EE), Color(0xFFF4F9F6), Color(0xFFFCFDFB)],
          stops: dark ? null : const [0, .56, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -56,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: WorkbenchPalette.mint.withValues(alpha: .1),
                  width: 20,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dark
                            ? palette.accentSoft
                            : const Color(0xFFD4EAE3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: WorkbenchPalette.mint.withValues(alpha: .24),
                        ),
                      ),
                      child: Icon(
                        Symbols.waving_hand,
                        size: 21,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'home.guestCardKicker'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .7,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'home.guestCardTitle'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: palette.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'home.guestCardBody'.tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.inkSoft,
                    fontSize: 11.5,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (index, (icon, label)) in traits.indexed) ...[
                        if (index > 0) const SizedBox(width: 6),
                        Container(
                          height: 23,
                          padding: const EdgeInsetsDirectional.only(
                            start: 6,
                            end: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.panel.withValues(alpha: .7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: palette.isDark
                                  ? palette.line
                                  : const Color(0xFFC4DAD1),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 13, color: palette.accent),
                              const SizedBox(width: 4),
                              Text(
                                label,
                                style: TextStyle(
                                  color: palette.muted,
                                  fontSize: 10.3,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey('dashboard-login-button'),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      builder: (_) => const LoginModal(),
                    ),
                    child: SizedBox(
                      height: 35,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'home.guestLoginButton'.tr(),
                            style: TextStyle(
                              color: onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Symbols.arrow_forward,
                            size: 15,
                            color: onPrimary,
                          ),
                        ],
                      ),
                    ),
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

class _MemberOverviewCard extends ConsumerWidget {
  const _MemberOverviewCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final dark = palette.isDark;
    final me = ref.watch(lkmMeProvider).value;
    final balance = ref.watch(pointsBalanceProvider);
    final certificates = ref.watch(myCertificatesProvider);
    final name = me?.displayName ?? '';
    final avatarUrl = me == null
        ? null
        : userAvatarUrl(ref.watch(lkmServerUrlProvider), me.id, me.avatar);
    final primary = dark ? palette.accent : const Color(0xFF0A756D);
    final pointsText = balance.when(
      data: (data) => data == null ? '—' : '${data.balance}',
      loading: () => '…',
      error: (_, _) => '—',
    );
    final certsText = certificates.when(
      data: (items) =>
          '${items.where((certificate) => certificate.passed).length}',
      loading: () => '…',
      error: (_, _) => '—',
    );

    if (compact) {
      return _CompactMemberOverview(
        name: name,
        avatarUrl: avatarUrl,
        pointsText: pointsText,
        certsText: certsText,
      );
    }

    return Container(
      key: const ValueKey('dashboard-personal-overview'),
      height: 186,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? palette.line : const Color(0xFFD4E5DD),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  Color.alphaBlend(
                    palette.accent.withValues(alpha: .11),
                    palette.panel,
                  ),
                  palette.panel,
                ]
              : const [Color(0xFFE9F4EF), Color(0xFFF5FAF7), Color(0xFFFCFDFB)],
          stops: dark ? null : const [0, .56, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -56,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: WorkbenchPalette.mint.withValues(alpha: .09),
                  width: 20,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    avatarUrl != null
                        ? ProfilePictureWidget(
                            imageUrl: avatarUrl,
                            fallbackName: name.isEmpty ? 'Phientist' : name,
                            radius: 18,
                          )
                        : Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: palette.accentSoft,
                            ),
                            child: Icon(
                              Symbols.account_circle,
                              size: 24,
                              color: palette.accent,
                            ),
                          ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'home.personalOverview'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .7,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            name.isEmpty ? 'home.personalOverview'.tr() : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: palette.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        icon: Symbols.paid,
                        label: 'home.personalPoints'.tr(),
                        value: pointsText,
                        onTap: () => context.router.push(ProgressRoute()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        icon: Symbols.workspace_premium,
                        label: 'home.personalCertificates'.tr(),
                        value: certsText,
                        onTap: () => context.router.push(const ExamHallRoute()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: _SmallAction(
                        icon: Symbols.trending_up,
                        label: 'home.personalProgressAction'.tr(),
                        onTap: () => context.router.push(ProgressRoute()),
                      ),
                    ),
                    Expanded(
                      child: _SmallAction(
                        icon: Symbols.edit_note,
                        label: 'home.personalContentAction'.tr(),
                        onTap: () =>
                            context.router.push(const MyContentRoute()),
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

class _CompactMemberOverview extends StatelessWidget {
  const _CompactMemberOverview({
    required this.name,
    required this.avatarUrl,
    required this.pointsText,
    required this.certsText,
  });

  final String name;
  final String? avatarUrl;
  final String pointsText;
  final String certsText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final dark = palette.isDark;
    final primary = dark ? palette.accent : const Color(0xFF0A756D);
    final safeName = name.trim().isEmpty ? 'Phientist' : name.trim();

    return Container(
      key: const ValueKey('dashboard-personal-overview'),
      constraints: const BoxConstraints(minHeight: 76),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? palette.line : const Color(0xFFD4E5DD),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  Color.alphaBlend(
                    palette.accent.withValues(alpha: .11),
                    palette.panel,
                  ),
                  palette.panel,
                ]
              : const [Color(0xFFE9F4EF), Color(0xFFF5FAF7), Color(0xFFFCFDFB)],
          stops: dark ? null : const [0, .56, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -39,
            top: -61,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: WorkbenchPalette.mint.withValues(alpha: .085),
                  width: 20,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                if (avatarUrl != null)
                  ProfilePictureWidget(
                    imageUrl: avatarUrl,
                    fallbackName: safeName,
                    radius: 18,
                  )
                else
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary,
                    ),
                    child: Text(
                      safeName.characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFFFFFDF4),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'home.personalOverview'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primary,
                          fontSize: 8.8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .45,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        name.trim().isEmpty
                            ? 'home.personalOverview'.tr()
                            : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _CompactMetric(
                  icon: Symbols.paid,
                  label: 'home.personalPoints'.tr(),
                  value: pointsText,
                  onTap: () => context.router.push(ProgressRoute()),
                ),
                const SizedBox(width: 6),
                _CompactMetric(
                  icon: Symbols.workspace_premium,
                  label: 'home.personalCertificates'.tr(),
                  value: certsText,
                  onTap: () => context.router.push(const ExamHallRoute()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return SizedBox(
      width: 88,
      height: 50,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: palette.panel.withValues(alpha: palette.isDark ? .5 : .72),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: palette.isDark ? palette.line : const Color(0xFFD0E3DA),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 5, 8, 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 17, color: palette.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.muted,
                            fontSize: 8.3,
                            height: 1.35,
                          ),
                        ),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.ink,
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            height: 1.2,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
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
}

class _CompactGuestWelcomeCard extends StatelessWidget {
  const _CompactGuestWelcomeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    final dark = palette.isDark;
    final primary = dark ? palette.accent : const Color(0xFF0A756D);
    final onPrimary = dark ? WorkbenchPalette.hero : Colors.white;
    return Container(
      key: const ValueKey('dashboard-guest-card'),
      constraints: const BoxConstraints(minHeight: 76),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? palette.line : const Color(0xFFD4E5DD),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  Color.alphaBlend(
                    palette.accent.withValues(alpha: .13),
                    palette.panel,
                  ),
                  palette.panel,
                ]
              : const [Color(0xFFE7F3EE), Color(0xFFF4F9F6), Color(0xFFFCFDFB)],
          stops: dark ? null : const [0, .56, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: dark ? palette.accentSoft : const Color(0xFFD4EAE3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: WorkbenchPalette.mint.withValues(alpha: .24),
                ),
              ),
              child: Icon(Symbols.waving_hand, size: 20, color: palette.accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'home.guestCardKicker'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: primary,
                      fontSize: 8.8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .55,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'home.guestCardTitle'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: palette.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: primary,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('dashboard-login-button'),
                onTap: () => showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  builder: (_) => const LoginModal(),
                ),
                child: SizedBox(
                  height: 34,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 12,
                      end: 9,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'home.guestLoginButton'.tr(),
                          maxLines: 1,
                          style: TextStyle(
                            color: onPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Symbols.arrow_forward, size: 14, color: onPrimary),
                      ],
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: palette.panel.withValues(alpha: .68),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: palette.isDark ? palette.line : const Color(0xFFD0E3DA),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
            child: Row(
              children: [
                Icon(icon, size: 18, color: palette.accent),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 9.8,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.ink,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          height: 1.25,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Symbols.chevron_right, size: 16, color: palette.faint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: palette.accent),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.inkSoft,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
