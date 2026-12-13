import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import 'package:island/shared/widgets/pill_surface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/account/friends_overview.dart';
import 'package:island/chat/pods/chat_room.dart';
import 'package:island/chat/pods/chat_summary.dart';
import 'package:island/accounts/event_calendar.dart';
import 'package:island/chat/widgets/chat_room_list_tile.dart';
import 'package:island/notifications/notification.dart';
import 'package:island/posts/widgets/compose/post_featured.dart';
import 'package:island/route.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/attention_modal.dart';
import 'package:island/shared/widgets/confuse_spinner.dart';
import 'package:island/notifications/notification_tile.dart';
import 'package:island/accounts/check_in.dart';
import 'package:island/auth/login_modal.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:slide_countdown/slide_countdown.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:island/misc/dashboard/dash_customize.dart';
import 'package:island/misc/dashboard/dashboard_layout.dart';
import 'package:island/misc/dashboard/community_cards.dart';
import 'package:island/misc/dashboard/home_navigation.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/community/user_pod.dart';
import 'package:island/misc/dashboard/weather.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

const _kCardPadding = SolSpace.card;
const _kCardHeaderPadding = SolSpace.lg;

@RoutePage()
class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardEnabled = ref.watch(
      appSettingsProvider.select((settings) => settings.dashboardEnabled),
    );
    if (!dashboardEnabled) return const _DisabledDashboardRedirect();

    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;

    return AppScaffold(
      isNoBackground: false,
      body: Stack(
        children: [
          Center(child: DashboardGrid(showNavigation: isPortrait)),
          // The dashboard no longer carries a header pill, so portrait keeps a
          // single glass hamburger at the top-left as its navigation entry.
          if (isPortrait)
            Positioned(
              left: kPillSideGutter,
              top: MediaQuery.paddingOf(context).top + kPillSideGutter,
              child: const GlassNavigationButton(),
            ),
        ],
      ),
    );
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

// Helper functions for dynamic dashboard rendering
class DashboardRenderer {
  // Map individual card IDs to widgets
  static Widget buildCard(String cardId, WidgetRef ref) {
    switch (cardId) {
      case 'personal':
        ref.watch(lkmMeProvider);
        return ref.watch(lkmApiSessionProvider).isSignedIn
            ? const PersonalDashboardCard()
            : const _UnauthorizedCard();
      case 'questions':
      case 'projects':
      case 'columns':
      case 'competitions':
        return CommunityDashboardCard(kind: cardId);
      case 'leaderboard':
        return const DashboardLeaderboardCard();
      case 'checkIn':
        return CheckInWidget(margin: EdgeInsets.zero);
      case 'fortuneGraph':
        return const TodayOracleCard();
      case 'fortuneCard':
        return FortuneCard(unlimited: true);
      case 'postFeatured':
        return ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: PostFeaturedList(),
        );
      case 'friendsOverview':
        return FriendsOverviewWidget();
      case 'notifications':
        return NotificationsCard();
      case 'chatList':
        return ChatListCard();
      case 'weather':
        return const WeatherCard();
      default:
        return const SizedBox.shrink();
    }
  }
}

class DashboardGrid extends HookConsumerWidget {
  const DashboardGrid({super.key, this.showNavigation = false});

  final bool showNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);
    final safeArea = MediaQuery.paddingOf(context);

    void customize() => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => const DashboardCustomizationSheet(),
    );

    void openSection(String kind) => context.router.push(switch (kind) {
      'questions' => HubRoute(),
      'columns' => HubRoute(initialTab: 1),
      'projects' => HubRoute(initialTab: 2),
      _ => const ExamHallRoute(),
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the actual pane width: desktop navigation also occupies space.
        final wide = constraints.maxWidth >= 760;
        final gutter = wide ? SolSpace.pageWide : SolSpace.page;
        final inset = constraints.maxWidth > 1344
            ? (constraints.maxWidth - 1280) / 2
            : gutter;
        final contentWidth = constraints.maxWidth - inset * 2;
        final columns = contentWidth >= 1120
            ? 3
            : contentWidth >= 680
            ? 2
            : 1;
        final ids = DashboardLayout.resolveCardLayouts(
          wide
              ? settings.dashboardConfig?.horizontalLayouts
              : settings.dashboardConfig?.verticalLayouts,
        );
        return CustomScrollView(
          key: const PageStorageKey('lkm-home-scroll'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                inset,
                safeArea.top + SolSpace.lg,
                inset,
                SolSpace.xxl,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    if (showNavigation) const SizedBox(width: SolSpace.control),
                    Expanded(
                      child: Wrap(
                        spacing: SolSpace.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'LKM',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'startupBrandName'.tr(),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: customize,
                      tooltip: 'customize'.tr(),
                      icon: const Icon(Symbols.tune, size: 20),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeNavigation(onOpen: openSection),
                    if (settings.dashboardConfig?.showClockAndCountdown ??
                        true) ...[
                      const SizedBox(height: SolSpace.lg),
                      const ClockCard(),
                    ],
                    const SizedBox(height: SolSpace.xxl),
                    Text(
                      'home.communityTitle'.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: SolSpace.xl),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              sliver: SliverMasonryGrid(
                gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                ),
                mainAxisSpacing: SolSpace.xl,
                crossAxisSpacing: SolSpace.xl,
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Consumer(
                    builder: (context, ref, _) =>
                        DashboardRenderer.buildCard(ids[index], ref),
                  ),
                  childCount: ids.length,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  SolSpace.xxxl,
                  inset,
                  safeArea.bottom + SolSpace.huge * 2,
                ),
                child: Center(
                  child: Text(
                    'startupCommunityMotto'.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ClockCard extends HookConsumerWidget {
  final bool compact;
  const ClockCard({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = useState(DateTime.now());
    final timer = useRef<Timer?>(null);
    final appSettings = ref.watch(appSettingsProvider);

    // Only fetch countdowns if user is authenticated
    // 倒计时数据来自 LKM-service，登录态也应以 LKM 会话为准。
    final isAuthenticated = ref.watch(lkmApiSessionProvider).isSignedIn;
    final query = isAuthenticated
        ? EventCountdownQuery(
            username: 'me',
            includeNotableDays:
                appSettings.dashboardConfig?.countdownIncludeNotableDays ??
                true,
          )
        : null;
    final countdowns = query != null
        ? ref.watch(eventCountdownListProvider(query))
        : null;

    // Determine icon based on time of day
    final int hour = time.value.hour;
    final IconData timeIcon = (hour >= 6 && hour < 18)
        ? Symbols.sunny
        : Symbols.dark_mode;

    useEffect(() {
      timer.value = Timer.periodic(const Duration(seconds: 1), (_) {
        time.value = DateTime.now();
      });
      return () => timer.value?.cancel();
    }, []);

    return InkWell(
      onTap: () {
        context.router.push(EventHubRoute(name: 'me'));
      },
      child: Padding(
        padding: compact
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: _kCardPadding),
        child: compact
            ? Column(
                mainAxisSize: .min,
                crossAxisAlignment: .center,
                children: [
                  Icon(
                    timeIcon,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const Gap(8),
                  Row(
                    textBaseline: .alphabetic,
                    crossAxisAlignment: .baseline,
                    mainAxisAlignment: .center,
                    spacing: 8,
                    children: [
                      Flexible(
                        child: Text(
                          '${time.value.hour.toString().padLeft(2, '0')}:${time.value.minute.toString().padLeft(2, '0')}:${time.value.second.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${time.value.month.toString().padLeft(2, '0')}/${time.value.day.toString().padLeft(2, '0')}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                  if (isAuthenticated && countdowns != null)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: 5,
                        children: [
                          countdowns.when(
                            data: (state) => state.items.isEmpty
                                ? Text('countdownEmpty').tr().fontSize(12)
                                : _buildCountdownText(
                                    context,
                                    state.items.first,
                                  ),
                            error: (err, _) =>
                                Text(err.toString()).fontSize(12),
                            loading: () =>
                                const Text('loading').tr().fontSize(12),
                          ),
                        ],
                      ),
                    ),
                ],
              )
            : Row(
                children: [
                  Icon(
                    timeIcon,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          spacing: 8,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.ideographic,
                          children: [
                            Flexible(
                              child: Text(
                                '${time.value.hour.toString().padLeft(2, '0')}:${time.value.minute.toString().padLeft(2, '0')}:${time.value.second.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontFeatures: [FontFeature.tabularFigures()],
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                '${time.value.month.toString().padLeft(2, '0')}/${time.value.day.toString().padLeft(2, '0')}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        if (isAuthenticated && countdowns != null)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              spacing: 5,
                              children: [
                                countdowns.when(
                                  data: (state) => state.items.isEmpty
                                      ? Text('countdownEmpty').tr().fontSize(12)
                                      : _buildCountdownText(
                                          context,
                                          state.items.first,
                                        ),
                                  error: (err, _) =>
                                      Text(err.toString()).fontSize(12),
                                  loading: () =>
                                      const Text('loading').tr().fontSize(12),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCountdownText(BuildContext context, SnEventCountdownItem item) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUserEvent = item.eventType == SnEventCountdownType.userEvent;
    final icon = isUserEvent ? Symbols.event : Symbols.celebration;

    if (item.isOngoing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(icon, size: 14, color: colorScheme.primary),
          Text(
            item.title,
            style: TextStyle(fontSize: 12, color: colorScheme.onSurface),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'countdownOngoing'.tr(),
              style: TextStyle(
                fontSize: 10,
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Icon(icon, size: 14, color: colorScheme.primary),
        Text(
          item.title,
          style: TextStyle(fontSize: 12, color: colorScheme.onSurface),
        ),
        SlideCountdown(
          decoration: const BoxDecoration(),
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
          separatorStyle: TextStyle(fontSize: 12, color: colorScheme.primary),
          padding: EdgeInsets.zero,
          duration: item.startTime.difference(DateTime.now()),
        ),
      ],
    );
  }
}

class NotificationsCard extends HookConsumerWidget {
  const NotificationsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationListProvider);
    final notificationsUnreadCount = ref.watch(notificationUnreadCountProvider);

    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: SolRadius.cardRadius,
        onTap: () {
          showAttentionModal(
            id: 'notifications',
            replaceIfExists: true,
            barrierDismissible: true,
            builder: (context, dismiss) =>
                NotificationModal(onDismiss: dismiss),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Symbols.notifications,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'notifications'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Badge.count(
                  count: notificationsUnreadCount.value ?? 0,
                  isLabelVisible: (notificationsUnreadCount.value ?? 0) > 0,
                ),
              ],
            ).padding(horizontal: _kCardPadding, vertical: _kCardHeaderPadding),
            notifications.when(
              loading: () => Skeletonizer(
                enabled: true,
                child: const SkeletonNotificationTile(),
              ),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (notificationList) {
                if (notificationList.items.isEmpty) {
                  return Center(child: Text('noNotificationsYet').tr());
                }
                // Get the most recent notification (first in the list)
                final recentNotification = notificationList.items.first;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'mostRecent'.tr(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ).padding(horizontal: _kCardPadding),
                    const SizedBox(height: 8),
                    NotificationTile(
                      notification: recentNotification,
                      compact: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: _kCardPadding,
                      ),
                      avatarRadius: 16.0,
                    ),
                  ],
                );
              },
            ),
            Text(
              'tapToViewAllNotifications'.tr(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ).padding(horizontal: _kCardPadding, vertical: 8),
          ],
        ),
      ),
    );
  }
}

class ChatListCard extends HookConsumerWidget {
  const ChatListCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRooms = ref.watch(chatRoomJoinedProvider);
    final chatSummaries = ref.watch(chatSummaryProvider);
    final chatUnreadCount = ref.watch(chatUnreadCountProvider);

    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Symbols.chat,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'recentChats'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Badge.count(
                  count: chatUnreadCount.value ?? 0,
                  isLabelVisible: (chatUnreadCount.value ?? 0) > 0,
                ),
              ],
            ).padding(horizontal: _kCardPadding, vertical: _kCardHeaderPadding),
            chatRooms.when(
              loading: () => Center(
                child: ConfuseSpinner(
                  size: 40,
                  speed: 6,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.65),
                ),
              ),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (rooms) {
                if (rooms.isEmpty) {
                  return Center(child: Text('noChatRoomsAvailable'.tr()));
                }
                // Sort rooms by last message time (most recent first), then take top 5
                final summaries = chatSummaries.asData?.value ?? {};
                final sortedRooms = List<SnChatRoom>.from(rooms)
                  ..sort((a, b) {
                    final aTime = summaries[a.id]?.lastMessage?.createdAt;
                    final bTime = summaries[b.id]?.lastMessage?.createdAt;
                    if (aTime == null && bTime == null) return 0;
                    if (aTime == null) return 1;
                    if (bTime == null) return -1;
                    return bTime.compareTo(aTime);
                  });
                final recentRooms = sortedRooms.take(5).toList();
                return Column(
                  children: recentRooms.map((room) {
                    return ChatRoomListTile(
                      room: room,
                      isDirect: room.type == 1,
                      onTap: () {
                        context.router.navigate(ChatRoomRoute(id: room.id));
                      },
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class FortuneCard extends HookConsumerWidget {
  final bool unlimited;
  const FortuneCard({super.key, this.unlimited = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fortuneAsync = ref.watch(randomFortuneSayingProvider);

    final child = Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: fortuneAsync.when(
        loading: () => Center(
          child: ConfuseSpinner(
            size: 40,
            speed: 6,
            color: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant.withOpacity(0.65),
          ),
        ),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (fortune) {
          return Row(
            spacing: 8,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  fortune.content,
                  maxLines: unlimited ? null : 2,
                  overflow: TextOverflow.fade,
                ),
              ),
              Text('—— ${fortune.source}').bold(),
            ],
          ).padding(
            horizontal: _kCardPadding,
            vertical: unlimited ? _kCardHeaderPadding : 0,
          );
        },
      ),
    );

    if (unlimited) return child;
    return child.height(48);
  }
}

class TodayOracleCard extends ConsumerWidget {
  const TodayOracleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayResult = ref.watch(checkInResultTodayProvider);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: todayResult.when(
        loading: () => Center(
          child: ConfuseSpinner(
            size: 36,
            speed: 6,
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.65),
          ),
        ).padding(vertical: 16),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            error.toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        data: (result) {
          final report = result?.fortuneReport;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Symbols.temple_buddhist,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'checkInTodayOracle'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Symbols.calendar_month, size: 20),
                    visualDensity: const VisualDensity(
                      horizontal: -4,
                      vertical: -4,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      context.router.push(EventHubRoute(name: 'me'));
                    },
                  ),
                ],
              ).padding(
                horizontal: _kCardPadding,
                vertical: _kCardHeaderPadding,
              ),
              if (result == null)
                Text(
                  'checkInViewTemple'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ).padding(horizontal: _kCardPadding, bottom: _kCardPadding)
              else ...[
                Text(
                  'checkInResultLevel${result.level}'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ).padding(horizontal: _kCardPadding),
                if (report != null) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _OracleMetaChip(
                        icon: Symbols.palette,
                        text: report.luckyColor,
                      ),
                      _OracleMetaChip(
                        icon: Symbols.schedule,
                        text: report.luckyTime,
                      ),
                      _OracleMetaChip(
                        icon: Symbols.explore,
                        text: report.luckyDirection,
                      ),
                    ],
                  ).padding(horizontal: 12),
                  if (result.tips.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _kCardPadding,
                      ),
                      child: Row(
                        children: [
                          if (result.tips.any((t) => t.isPositive)) ...[
                            Icon(
                              Symbols.thumb_up,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                result.tips
                                    .where((t) => t.isPositive)
                                    .map((t) => t.title)
                                    .join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (result.tips.any((t) => !t.isPositive))
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _kCardPadding,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Symbols.thumb_down,
                              size: 14,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                result.tips
                                    .where((t) => !t.isPositive)
                                    .map((t) => t.title)
                                    .join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  _OracleActionRow(
                    icon: Symbols.task_alt,
                    text: report.luckyAction,
                    color: theme.colorScheme.primary,
                  ).padding(horizontal: _kCardPadding),
                  const SizedBox(height: 8),
                  _OracleActionRow(
                    icon: Symbols.block,
                    text: report.avoidAction,
                    color: theme.colorScheme.error,
                  ).padding(horizontal: _kCardPadding),
                ],
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _OracleMetaChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _OracleMetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(text, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _OracleActionRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _OracleActionRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _UnauthorizedCard extends StatelessWidget {
  const _UnauthorizedCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer.withValues(alpha: 0.4),
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: SolRadius.cardRadius),
      child: Padding(
        padding: const EdgeInsets.all(SolSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.waving_hand, size: 28, color: colors.primary),
            const SizedBox(height: SolSpace.xl),
            Text(
              'home.welcome'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: SolSpace.md),
            Text(
              'home.signIn'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.7,
              ),
            ),
            const SizedBox(height: SolSpace.xxl),
            FilledButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                useRootNavigator: true,
                isScrollControlled: true,
                builder: (_) => const LoginModal(),
              ),
              icon: const Icon(Symbols.login, size: 18),
              label: Text('login'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
