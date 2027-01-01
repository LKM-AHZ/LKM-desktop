import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/chat/pods/chat_summary.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/lkm_ws.dart';
import 'package:island/core/api/users_api.dart';
import 'package:island/core/config.dart';
import 'package:island/notifications/pods/notification.dart';
import 'package:island/shared/widgets/attention_modal.dart';
import 'package:island/shared/widgets/workbench_header.dart';
import 'package:island/shared/widgets/create_content_menu.dart';
import 'package:island/core/navigation/workbench_sidebar.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/core/services/responsive.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/pill_surface.dart' show kPillSideGutter;
import 'package:island/core/navigation/pill_bottom_nav.dart';
import 'package:island/core/navigation/conditional_bottom_nav.dart';
import 'package:island/core/navigation/navigation_rail_scope.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/discovery/utils/search_navigation.dart';
import 'package:material_symbols_icons/symbols.dart';

const double kBottomNavHeight = 56.0;

/// Blur sigma the incoming tab page settles out of, at the start of the
/// transition. Subtle: the page must stay readable while it resolves.
const double kTabBlurSigma = 12.0;

/// Switches the shell to the tab destination named [routeName], if it is one.
///
/// Tab pages live in the shell's own stack (`TabsScreen.routes`). Pushing one
/// from a page that is already inside the shell stacks a second `TabsScreen`,
/// which collides with the first on the shared [rootScaffoldKey]; the router
/// then throws every frame and the pushed page never paints. Entry points that
/// would otherwise push a tab route ask the shell for the tab instead.
///
/// Returns false when [routeName] is not a tab destination, or when [context]
/// is not inside the shell (a page pushed over it, such as a post detail), in
/// which case the caller keeps its own navigation.
bool openTabDestination(BuildContext context, String routeName) {
  final tabsRouter = TabsRouterScope.of(context, watch: false)?.controller;
  if (tabsRouter == null) return false;
  final index = tabsRouter.stackData.indexWhere(
    (data) => data.name == routeName,
  );
  if (index < 0) return false;
  if (tabsRouter.activeIndex != index) {
    tabsRouter.setActiveIndex(index);
  }
  return true;
}

@RoutePage()
class TabsScreen extends StatelessWidget {
  const TabsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: [
        DashboardRoute(),
        ExploreRoute(),
        UniversalSearchRoute(),
        ChatRoute(),
        AccountRoute(),
        CreatorHubRoute(),
        LibraryRoute(),
        NamedRoute('MiniAppsRoute'),
      ],
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      transitionBuilder: _buildTabTransition,
      builder: (context, child) {
        return _TabsScreenContent(child: child);
      },
    );
  }
}

Widget _buildTabTransition(
  BuildContext context,
  Widget child,
  Animation<double> animation,
) {
  final theme = Theme.of(context);
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);

  // The incoming page resolves out of a blur instead of sliding in: the
  // stack's outgoing page is already gone (auto_route keeps an
  // `IndexedStack`), so what the blur smears is the page's own content
  // settling into focus. Fading in alongside keeps the settle legible.
  //
  // `BackdropFilter` would be wrong here: it blurs whatever is painted
  // behind the child, which is the tab bar and the page under it, not the
  // page itself.
  return ColoredBox(
    color: theme.colorScheme.surface,
    child: FadeTransition(
      opacity: curved,
      child: ImageFiltered(
        enabled: animation.value < 1.0,
        imageFilter: ImageFilter.blur(
          sigmaX: kTabBlurSigma * (1 - animation.value),
          sigmaY: kTabBlurSigma * (1 - animation.value),
        ),
        child: child,
      ),
    ),
  );
}

class _TabsScreenContent extends ConsumerStatefulWidget {
  final Widget child;

  const _TabsScreenContent({required this.child});

  @override
  ConsumerState<_TabsScreenContent> createState() => _TabsScreenContentState();
}

class _TabsScreenContentState extends ConsumerState<_TabsScreenContent>
    with SingleTickerProviderStateMixin {
  /// Whether the wide layout's rail shows every destination (labels plus the
  /// destinations dropped from the rail).
  ///
  /// It replaces the drawer there, and the choice is kept while switching
  /// destinations. It also stays true for the length of the collapse
  /// animation, so the rail does not snap back to icons while closing.
  bool _railExpanded = false;

  /// The user's requested state. It flips as soon as the toggle is pressed,
  /// so a second press reverses an in-flight animation instead of waiting for
  /// [_railExpanded] to settle.
  bool _railTargetExpanded = false;

  /// Whether the page has reflowed out from under the rail.
  ///
  /// The page keeps its collapsed inset while the rail slides out over it;
  /// once the slide ends the page takes its expanded inset in one layout
  /// pass. Animating that inset would reflow long lists and churn
  /// `ResizeImage` cache keys on every frame.
  bool _contentPushed = false;

  static const _railSlideDuration = Duration(milliseconds: 200);

  late final AnimationController _railSlideController;

  @override
  void initState() {
    super.initState();
    final expandedByDefault = ref.read(appSettingsProvider).dashboardEnabled;
    _railExpanded = expandedByDefault;
    _railTargetExpanded = expandedByDefault;
    _contentPushed = expandedByDefault;
    final railSlideController = AnimationController(
      vsync: this,
      duration: _railSlideDuration,
    );
    if (expandedByDefault) railSlideController.value = 1;
    railSlideController.addStatusListener(_handleRailSlideStatus);
    _railSlideController = railSlideController;
  }

  @override
  void dispose() {
    _railSlideController.dispose();
    super.dispose();
  }

  void _handleRailSlideStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _railTargetExpanded) {
      // The rail covers the inset difference, so the page can take its final
      // width without its content visibly moving under the pointer.
      setState(() => _contentPushed = true);
    } else if (status == AnimationStatus.dismissed && _railExpanded) {
      setState(() => _railExpanded = false);
    }
  }

  void _toggleRail() {
    _railTargetExpanded = !_railTargetExpanded;
    if (_railTargetExpanded) {
      setState(() {
        _railExpanded = true;
        _contentPushed = false;
      });
      _railSlideController.forward();
    } else {
      // Restore the page first: the closing overlay must not keep pushing it.
      setState(() => _contentPushed = false);
      _railSlideController.reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Narrow layouts have no rail, so the drawer takes over there; a stale
    // expansion must not survive the width change.
    if (_railExpanded && !isWideScreen(context)) {
      _railTargetExpanded = false;
      _railExpanded = false;
      _contentPushed = false;
      _railSlideController.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _buildShell(context);
  }

  Widget _buildShell(BuildContext context) {
    final tabsRouter = AutoTabsRouter.of(context);

    final signedIn = ref.watch(lkmApiSessionProvider).isSignedIn;
    final userInfo = ref.watch(userInfoProvider);
    final me = ref.watch(lkmMeProvider).value;
    final unreadChatCount = signedIn
        ? (ref.watch(chatUnreadCountProvider).value ?? 0)
        : 0;
    final unreadNotifications = signedIn
        ? (ref.watch(notificationUnreadCountProvider).value ?? 0)
        : 0;
    final realtimeStatus = ref.watch(lkmRealtimeStatusProvider).asData?.value;
    final networkOnline =
        !signedIn ||
        realtimeStatus == null ||
        realtimeStatus == LkmWsStatus.connected;
    final wideScreen = isWideScreen(context);

    final dashboardEnabled = ref.watch(
      appSettingsProvider.select((settings) => settings.dashboardEnabled),
    );
    final hideBottomNavOnScroll = ref.watch(bottomNavHideOnScrollProvider);
    // A disabled dashboard is not reachable, so it is not a destination.
    final allDestinations = reachableTabDestinations(dashboardEnabled);
    final navCustomization = ref.watch(navCustomizationProvider);
    final destinationById = {for (final d in allDestinations) d.id: d};
    final defaultRailNavIds = allDestinations.map((e) => e.id).toList();

    List<TabDestination> resolveDestinations({
      required List<String> preferredIds,
      required List<String> fallbackIds,
      required bool useFallbackWhenEmpty,
    }) {
      final resolved = <TabDestination>[];
      for (final id in preferredIds) {
        final dest = destinationById[id];
        if (dest == null) continue;
        if (resolved.any((e) => e.id == dest.id)) continue;
        resolved.add(dest);
      }
      if (resolved.isEmpty && useFallbackWhenEmpty) {
        for (final id in fallbackIds) {
          final dest = destinationById[id];
          if (dest == null) continue;
          if (resolved.any((e) => e.id == dest.id)) continue;
          resolved.add(dest);
        }
      }
      return resolved;
    }

    final railDestinations = resolveDestinations(
      preferredIds: navCustomization.railIds,
      fallbackIds: defaultRailNavIds,
      useFallbackWhenEmpty: !navCustomization.hasRailOverride,
    );
    final bottomNavDestinations = resolveDestinations(
      preferredIds: navCustomization.bottomIds,
      fallbackIds: kDefaultBottomNavIds,
      useFallbackWhenEmpty: !navCustomization.hasBottomOverride,
    );
    final rootTabRoutes = allDestinations.map((d) => d.routePath).toList();
    final bottomNavRoutes = bottomNavDestinations
        .map((d) => d.routePath)
        .toList();
    final drawerDestinations = allDestinations;
    final accountRouteIndex = allDestinations
        .firstWhere((d) => d.id == 'account')
        .routeIndex;
    final activeDestination = allDestinations.firstWhere(
      (d) => d.routeIndex == tabsRouter.activeIndex,
      orElse: () => allDestinations.first,
    );
    final contextSearchScope = defaultSearchScopeForTab(activeDestination.id);
    final searchTabIndex = tabsRouter.stackData.indexWhere(
      (data) => data.name == UniversalSearchRoute.name,
    );

    // The rail stands in for the drawer on wide layouts, so expanding it has
    // to offer every destination — including the ones the user dropped from
    // the rail — with the customized rail order kept in front.
    final railExpanded = _railExpanded && railDestinations.isNotEmpty;
    // While the rail slides out (and while it closes) it floats above the
    // page; only a settled expansion is docked beside it.
    final railOverlay = railExpanded && !_contentPushed;
    final displayedRailDestinations = railExpanded
        ? <TabDestination>[
            ...railDestinations,
            ...allDestinations.where(
              (destination) =>
                  !railDestinations.any((rail) => rail.id == destination.id),
            ),
          ]
        : railDestinations;
    // A tab the surface does not carry selects nothing. Falling back to the
    // first entry would mark Dashboard selected while Creator Hub or Thoughts is
    // open, which reads as "you are on the dashboard" — and the first entry is
    // the one a tap on that false selection navigates to.
    final selectedRailIndex = displayedRailDestinations.indexWhere(
      (d) => d.routeIndex == tabsRouter.activeIndex,
    );
    final railCurrentIndex = selectedRailIndex >= 0 ? selectedRailIndex : null;
    final selectedBottomNavIndex = bottomNavDestinations.indexWhere(
      (d) => d.routeIndex == tabsRouter.activeIndex,
    );
    final bottomNavCurrentIndex = selectedBottomNavIndex >= 0
        ? selectedBottomNavIndex
        : null;
    final isDrawerEnabled =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        shouldShowBottomNavForCurrentPath(context, routes: rootTabRoutes);
    // The rail is the wide layout's navigation surface: whenever it is shown,
    // expanding it replaces the drawer entirely.
    final railAvailable = wideScreen && railDestinations.isNotEmpty;
    // In landscape the rail carries the navigation toggle in its bottom-left
    // corner, so pages no longer spend their leading slot on the hamburger.
    final showRailToggle =
        railAvailable &&
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final drawerEnabled = isDrawerEnabled && !railAvailable;

    /// Handles the "open the navigation" request: expand the rail where it
    /// stands in for the drawer, slide the drawer out everywhere else.
    void openNavigation() {
      if (railAvailable) {
        _toggleRail();
        return;
      }
      if (drawerEnabled) {
        rootScaffoldKey.currentState?.openDrawer();
      }
    }

    /// Wraps a layout in the ⌘` / Ctrl-` navigation shortcut.
    Widget withNavigationShortcut(Widget child) {
      return Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.backquote, meta: true):
              _OpenNavigationIntent(),
          SingleActivator(LogicalKeyboardKey.backquote, control: true):
              _OpenNavigationIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            _OpenNavigationIntent: CallbackAction<_OpenNavigationIntent>(
              onInvoke: (_) {
                openNavigation();
                return null;
              },
            ),
          },
          child: Focus(autofocus: true, child: child),
        ),
      );
    }

    void onDestinationSelected(int index) {
      tabsRouter.setActiveIndex(index);
    }

    void onRailDestinationSelected(int index) {
      if (index < 0 || index >= displayedRailDestinations.length) return;
      tabsRouter.setActiveIndex(displayedRailDestinations[index].routeIndex);
    }

    void onBottomNavDestinationSelected(int index) {
      if (index < 0 || index >= bottomNavDestinations.length) return;
      tabsRouter.setActiveIndex(bottomNavDestinations[index].routeIndex);
    }

    Widget buildNavigationDrawerContent() {
      return SafeArea(
        child: NavigationDrawer(
          // Destinations are indexed by position in `drawerDestinations`,
          // so the active tab must be mapped onto it.
          selectedIndex: drawerDestinations.indexWhere(
            (d) => d.routeIndex == tabsRouter.activeIndex,
          ),
          onDestinationSelected: (index) {
            Navigator.of(context).pop();
            if (index < 0 || index >= drawerDestinations.length) return;
            tabsRouter.setActiveIndex(drawerDestinations[index].routeIndex);
          },
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                onDestinationSelected(accountRouteIndex);
              },
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                height: 120,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (signedIn && userInfo.value?.profile.background != null)
                      CloudImageWidget(
                        file: userInfo.value!.profile.background!,
                        fit: BoxFit.cover,
                        imageOnly: true,
                      ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.12),
                            Colors.black.withOpacity(0.48),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (signedIn && userInfo.value != null)
                            ProfilePictureWidget(
                              file: userInfo.value!.profile.picture,
                              fallbackName: userInfo.value!.nick,
                              radius: 18,
                            )
                          else
                            CircleAvatar(
                              radius: 18,
                              child: Icon(
                                signedIn
                                    ? Symbols.account_circle_rounded
                                    : Symbols.login_rounded,
                              ),
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: !signedIn
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'notLoggedIn'.tr(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(color: Colors.white),
                                      ),
                                      Text(
                                        'tapToSignIn'.tr(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userInfo.value?.nick ?? 'Account',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(color: Colors.white),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '@${userInfo.value?.name ?? ''}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.white70),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                          ),
                          const Icon(
                            Symbols.chevron_right_rounded,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...drawerDestinations.map((d) {
              return NavigationDrawerDestination(
                label: Text(d.label),
                icon: Icon(d.navigationIcon),
                selectedIcon: Icon(d.navigationIcon, fill: 1),
              );
            }),
          ],
        ),
      );
    }

    if (wideScreen) {
      if (railDestinations.isEmpty) {
        // No rail to expand: the drawer stays the navigation surface.
        return withNavigationShortcut(
          Scaffold(
            key: rootScaffoldKey,
            drawer: drawerEnabled
                ? Drawer(child: buildNavigationDrawerContent())
                : null,
            drawerEnableOpenDragGesture: drawerEnabled,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            body: SafeArea(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                ),
                child: RepaintBoundary(child: widget.child),
              ),
            ),
          ),
        );
      }
      const collapsedRailWidth = WorkbenchSidebar.collapsedWidth;
      const expandedRailWidth = WorkbenchSidebar.expandedWidth;
      final railSurfaceColor = WorkbenchPalette.of(context).rail;
      final rail = WorkbenchSidebar(
        expanded: railExpanded,
        destinations: displayedRailDestinations,
        selectedIndex: railCurrentIndex,
        onSelect: onRailDestinationSelected,
        onToggle: showRailToggle ? _toggleRail : null,
        onAccount: () => tabsRouter.setActiveIndex(accountRouteIndex),
        displayName: me?.displayName,
        handle: me?.username,
        signedIn: signedIn,
        unreadChatCount: unreadChatCount,
        online: networkOnline,
        onOpenProjects: () => context.router.push(HubRoute(initialTab: 2)),
        onOpenColumns: () => context.router.push(HubRoute(initialTab: 1)),
        onSettings: () => context.router.push(const SettingsRoute()),
        onAppearance: () => context.router.push(const SettingsRoute()),
        onWorkspaceTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => const NavigationCustomizationSheet(),
        ),
        avatarUrl: me == null
            ? null
            : userAvatarUrl(ref.watch(lkmServerUrlProvider), me.id, me.avatar),
      );

      final railBorderRadius = railOverlay
          ? BorderRadiusDirectional.horizontal(
              end: const Radius.circular(16),
            ).resolve(Directionality.of(context))
          : BorderRadius.zero;

      final railContent = Scaffold(
        key: rootScaffoldKey,
        backgroundColor: railSurfaceColor,
        body: SafeArea(
          child: Stack(
            children: [
              // The page sits under the rail while it slides out and takes the
              // expanded inset only after the slide ends. Resizing it on every
              // frame would reflow timelines like `RoomMessageList` and churn
              // image caches, so the layout changes in a single pass instead.
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: _contentPushed ? expandedRailWidth : collapsedRailWidth,
                end: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: Column(
                    children: [
                      WorkbenchHeader(
                        title: activeDestination.id == 'dashboard'
                            ? 'workbench.overview'.tr()
                            : activeDestination.label,
                        avatarUrl: me == null
                            ? null
                            : userAvatarUrl(
                                ref.watch(lkmServerUrlProvider),
                                me.id,
                                me.avatar,
                              ),
                        fallbackName: me?.displayName,
                        onSearch: () {
                          ref
                              .read(searchFocusRequestProvider.notifier)
                              .request();
                          if (searchTabIndex >= 0) {
                            tabsRouter.setActiveIndex(searchTabIndex);
                          }
                        },
                        searchScope: contextSearchScope,
                        onSearchQuery: activeDestination.id == 'search'
                            ? null
                            : (query) {
                                final origin = tabsRouter.activeIndex;
                                ref
                                    .read(searchScopeProvider.notifier)
                                    .select(contextSearchScope);
                                ref
                                    .read(searchReturnTabProvider.notifier)
                                    .set(origin);
                                ref
                                    .read(searchQuerySeedProvider.notifier)
                                    .seed(query);
                                if (searchTabIndex >= 0) {
                                  tabsRouter.setActiveIndex(searchTabIndex);
                                }
                              },
                        onCreateKind: (kind) {
                          switch (kind) {
                            case CreateContentKind.post:
                              context.router.push(PostComposeRoute());
                              break;
                            case CreateContentKind.article:
                              context.router.push(ArticleComposeRoute());
                              break;
                            case CreateContentKind.blog:
                              context.router.push(BlogComposeRoute());
                              break;
                          }
                        },
                        onNotifications: () {
                          if (!signedIn) {
                            tabsRouter.setActiveIndex(accountRouteIndex);
                            return;
                          }
                          showAttentionModal(
                            id: 'notifications',
                            replaceIfExists: true,
                            barrierDismissible: true,
                            builder: (context, dismiss) =>
                                NotificationModal(onDismiss: dismiss),
                          );
                        },
                        signedIn: signedIn,
                        unreadNotifications: unreadNotifications,
                        onAccount: () =>
                            tabsRouter.setActiveIndex(accountRouteIndex),
                        onSettings: () =>
                            context.router.push(const SettingsRoute()),
                      ),
                      Expanded(child: RepaintBoundary(child: widget.child)),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: 0,
                child: AnimatedBuilder(
                  animation: _railSlideController,
                  builder: (context, rail) {
                    final railWidth =
                        collapsedRailWidth +
                        (expandedRailWidth - collapsedRailWidth) *
                            _railSlideController.value;
                    // Lay the rail out at its target width and reveal it from
                    // the start edge; clipping keeps labels from wrapping
                    // while the rail opens or closes.
                    final railLayoutWidth = railExpanded
                        ? expandedRailWidth
                        : collapsedRailWidth;
                    return AnimatedPhysicalModel(
                      duration: _railSlideDuration,
                      curve: Curves.easeOutCubic,
                      shape: BoxShape.rectangle,
                      borderRadius: railBorderRadius,
                      elevation: railOverlay ? 6 : 0,
                      color: railSurfaceColor,
                      shadowColor: Colors.black.withValues(alpha: 0.25),
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox(
                        width: railWidth,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: AlignmentDirectional.centerStart.resolve(
                              Directionality.of(context),
                            ),
                            minWidth: railLayoutWidth,
                            maxWidth: railLayoutWidth,
                            child: rail,
                          ),
                        ),
                      ),
                    );
                  },
                  child: rail,
                ),
              ),
            ],
          ),
        ),
      );
      return withNavigationShortcut(
        NavigationRailScope(
          available: true,
          expanded: railExpanded,
          toggle: _toggleRail,
          child: railContent,
        ),
      );
    }

    // `extendBody: true` makes Scaffold inject the floating bar's full slot
    // height (`PillNavigationBar` + the `PillBottomNav` bottom gutter + the
    // bottom safe area) as `MediaQuery.padding.bottom` here, which is exactly
    // the clearance a tab page needs. Do not add the device safe area on top
    // of it: that double counts the home indicator and leaves pages hovering
    // above the tab bar.
    final mobileTabBody = ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
      ),
      child: widget.child,
    );

    // The Material pill bar is the shell's bottom navigation on every
    // platform, iOS included.
    final pillBar = PillBottomNav(
      child: PillNavigationBar(
        height: kBottomNavHeight,
        // `PillNavigationBar` accepts any index; a route the bar does not
        // carry (reached from the drawer) collapses the bar's slot instead, so
        // this fallback is never painted.
        selectedIndex: bottomNavCurrentIndex ?? 0,
        onDestinationSelected: onBottomNavDestinationSelected,
        destinations: [
          for (final destination in bottomNavDestinations)
            PillNavigationDestination(
              label: destination.label,
              iconBuilder: destination.iconBuilder,
            ),
        ],
      ),
    );

    final scaffold = Scaffold(
      key: rootScaffoldKey,
      backgroundColor: Colors.transparent,
      extendBody: true,
      resizeToAvoidBottomInset: false,
      drawer: drawerEnabled
          ? Drawer(child: buildNavigationDrawerContent())
          : null,
      drawerEnableOpenDragGesture: drawerEnabled,
      body: mobileTabBody,
      bottomNavigationBar: ConditionalBottomNav(
        routes: bottomNavRoutes,
        hideOnScroll: hideBottomNavOnScroll,
        collapsedChild: _CollapsedBottomNavIcon(destination: activeDestination),
        // The drawer's only entry point is the app bar's leading slot, so the
        // tab bar no longer carries a leading menu destination.
        child: pillBar,
      ),
    );

    return withNavigationShortcut(scaffold);
  }
}

class _OpenNavigationIntent extends Intent {
  const _OpenNavigationIntent();
}

/// The small circle that replaces the icon-only bar after a downward scroll.
/// It shows the active page's own icon so the reader still knows where they
/// are, and tapping it brings the full icon row back.
class _CollapsedBottomNavIcon extends StatelessWidget {
  const _CollapsedBottomNavIcon({required this.destination});

  final TabDestination destination;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '${destination.label} · 展开导航',
      child: Padding(
        padding: EdgeInsets.only(
          left: kPillSideGutter + 2,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: Container(
          key: const ValueKey('bottom-nav-collapsed-icon'),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surface.withValues(alpha: .94),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: .55),
            ),
          ),
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(size: 20, fill: 1, color: scheme.primary),
              child: destination.iconBuilder(true),
            ),
          ),
        ),
      ),
    );
  }
}
