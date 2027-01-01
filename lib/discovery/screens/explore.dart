import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/account/friends_overview.dart'
    show friendsOverviewExpandedProvider;
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/api/timeline_api.dart';
import 'package:island/core/config.dart';
import 'package:island/core/services/responsive.dart';
import 'package:island/discovery/models/explore_algorithm.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/pods/explore_content_pods.dart';
import 'package:island/discovery/utils/explore_ranking.dart';
import 'package:island/discovery/utils/search_navigation.dart';
import 'package:island/discovery/widgets/explore_algorithm_controls.dart';
import 'package:island/discovery/widgets/explore_create_fab.dart';
import 'package:island/discovery/widgets/explore_editorial.dart';
import 'package:island/discovery/widgets/explore_filter_sheet.dart';
import 'package:island/discovery/widgets/explore_post_tile.dart';
import 'package:island/discovery/widgets/explore_rail.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:island/discovery/widgets/explore_taxonomy_dialog.dart';
import 'package:island/notifications/pods/notification.dart';
import 'package:island/core/navigation/conditional_bottom_nav.dart';
import 'package:island/posts/screens/post_detail.dart'
    show contentBoardsProvider;
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/attention_modal.dart';
import 'package:island/shared/widgets/create_content_menu.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// 统一时间线 provider
//
// 该 provider 供仪表板等旧版组件使用，原先的 /timeline API 保持兼容；
// 新版探索页改用 ExploreFeedNotifier 从 contentItems 分页读取更丰富的字段。
// ---------------------------------------------------------------------------

final timelineApiProvider = Provider<TimelineApi>((ref) {
  return TimelineApi(ref.watch(lkmApiSessionProvider).client);
});

class CommunityFeedState {
  const CommunityFeedState({
    required this.mode,
    required this.items,
    this.nextCursor,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final String mode;
  final List<FeedItem> items;
  final String? nextCursor;
  final bool loadingMore;
  final String? loadMoreError;

  bool get hasMore => nextCursor != null;

  CommunityFeedState copyWith({
    List<FeedItem>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? loadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) => CommunityFeedState(
    mode: mode,
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: clearLoadMoreError
        ? null
        : (loadMoreError ?? this.loadMoreError),
  );
}

class CommunityFeedNotifier extends AsyncNotifier<CommunityFeedState> {
  static const int pageSize = 20;

  @override
  Future<CommunityFeedState> build() {
    final signedIn = ref.watch(lkmApiSessionProvider).isSignedIn;
    return _firstPage(signedIn ? 'follow' : 'hot');
  }

  Future<FeedPage> _fetch({required String mode, String? cursor}) {
    final session = ref.read(lkmApiSessionProvider);
    final api = ref.read(timelineApiProvider);
    return session.run(
      () => api.timeline(mode: mode, cursor: cursor, limit: pageSize),
    );
  }

  Future<CommunityFeedState> _firstPage(String mode) async {
    final page = await _fetch(mode: mode);
    return CommunityFeedState(
      mode: mode,
      items: page.items,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> switchMode(String mode) async {
    if (state.value?.mode == mode) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _firstPage(mode));
  }

  Future<void> refresh() async {
    final mode = state.value?.mode ?? 'hot';
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _firstPage(mode));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || !current.hasMore) return;

    state = AsyncData(
      current.copyWith(loadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await _fetch(mode: current.mode, cursor: current.nextCursor);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          loadingMore: false,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(loadingMore: false, loadMoreError: '$error'),
      );
    }
  }
}

final communityFeedProvider =
    AsyncNotifierProvider.autoDispose<
      CommunityFeedNotifier,
      CommunityFeedState
    >(CommunityFeedNotifier.new);

/// 桌面端右侧栏是否收起（收纳后仅保留一条可展开的窄栏）。
class ExploreRailCollapsed extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final exploreRailCollapsedProvider =
    NotifierProvider<ExploreRailCollapsed, bool>(ExploreRailCollapsed.new);

// ---------------------------------------------------------------------------
// 新版探索页
// ---------------------------------------------------------------------------

@RoutePage()
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _feedScroll = ScrollController();
  final _selectedCategoryIds = <String>{};
  final _followedCategoryIds = {...exploreTaxonomy.hotIds.take(6)};
  final _selectedTags = <String>{};
  final _enabledCommonTags = {...exploreTaxonomy.commonTags};
  final _enabledSecondaryTags = {...exploreTaxonomy.allSecondaryTags};
  final _enabledTopicTags = {...exploreTaxonomy.allTopicTags};
  final _customCommonTags = <String>{};
  bool _guestDismissed = false;
  String? _section; // null=全部, 'subscriptions', 'friends'

  static const _tagGroups = ['common', 'secondary', 'hot'];

  @override
  void initState() {
    super.initState();
    _feedScroll.addListener(_onFeedScroll);
  }

  @override
  void dispose() {
    _feedScroll.removeListener(_onFeedScroll);
    _feedScroll.dispose();
    super.dispose();
  }

  void _onFeedScroll() {
    if (!_feedScroll.hasClients) return;
    if (_feedScroll.position.extentAfter < 650) {
      // The notifier is a no-op while a page is already loading or exhausted.
      ref.read(exploreFeedProvider.notifier).loadMore();
    }
  }

  void _openItem(LkmContentItem item) {
    if (item.id.isEmpty) return;
    context.router.push(ContentDetailRoute(id: item.id));
  }

  void _toggleCategory(String id) {
    setState(() {
      if (!_selectedCategoryIds.add(id)) _selectedCategoryIds.remove(id);
    });
  }

  void _toggleTag(String tag) {
    setState(() {
      if (!_selectedTags.add(tag)) _selectedTags.remove(tag);
    });
  }

  void _toggleFollowCategory(String id) {
    setState(() {
      if (!_followedCategoryIds.add(id)) {
        _followedCategoryIds.remove(id);
        _selectedCategoryIds.remove(id);
      }
    });
  }

  void _togglePreference(String group, String tag) {
    setState(() {
      final Set<String> target;
      if (group == _tagGroups[0]) {
        target = _enabledCommonTags;
      } else if (group == _tagGroups[1]) {
        target = _enabledSecondaryTags;
      } else {
        target = _enabledTopicTags;
      }
      if (!target.add(tag)) target.remove(tag);
    });
  }

  void _addCustomCommonTag(String tag) {
    setState(() {
      _customCommonTags.add(tag);
      _enabledCommonTags.add(tag);
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedCategoryIds.clear();
      _selectedTags.clear();
    });
  }

  void _setAlgorithm(ExploreAlgorithm algorithm) {
    final settings = ref.read(appSettingsProvider).exploreSettings;
    if (settings.mode == algorithm.storageValue) return;
    ref
        .read(appSettingsProvider.notifier)
        .setExploreSettings(settings.copyWith(mode: algorithm.storageValue));
  }

  Future<void> _showTaxonomy(ExploreTaxonomyTab initialTab) async {
    await showExploreTaxonomyDialog(
      context,
      initialTab: initialTab,
      followedCategoryIds: _followedCategoryIds,
      enabledCommonTags: _enabledCommonTags,
      enabledSecondaryTags: _enabledSecondaryTags,
      enabledTopicTags: _enabledTopicTags,
      customCommonTags: _customCommonTags,
      onToggleFollow: _toggleFollowCategory,
      onTogglePreference: _togglePreference,
      onAddCustomCommon: _addCustomCommonTag,
    );
  }

  Future<void> _showFilterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExploreFilterSheet(
        initialCategoryIds: {..._selectedCategoryIds},
        followedCategoryIds: {..._followedCategoryIds},
        enabledCommonTags: {..._enabledCommonTags},
        enabledSecondaryTags: {..._enabledSecondaryTags},
        enabledTopicTags: {..._enabledTopicTags},
        customCommonTags: {..._customCommonTags},
        initialTags: {..._selectedTags},
        onToggleCategory: _toggleCategory,
        onToggleTag: _toggleTag,
        onClear: _clearFilters,
        onOpenTaxonomy: () {
          Navigator.of(context).pop();
          _showTaxonomy(ExploreTaxonomyTab.categories);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWideScreen(context);
    final feedAsync = ref.watch(exploreFeedProvider);
    final state = feedAsync.value;
    final items = state?.items ?? const <LkmContentItem>[];
    final signedIn = ref.watch(lkmApiSessionProvider).isSignedIn;
    final boardsAsync = ref.watch(contentBoardsProvider);
    final boards = boardsAsync.value ?? const <LkmBoard>[];
    final boardTitles = <String, String>{
      for (final board in boards) board.id: board.title,
    };
    final followedIds = signedIn
        ? (ref.watch(exploreFollowedBoardsProvider).value ??
                  const <LkmFollowBoard>[])
              .map((b) => b.boardId)
              .toSet()
        : const <String>{};
    final friendIds = signedIn && _section == 'friends'
        ? (ref.watch(friendsOverviewExpandedProvider).value ?? const [])
              .map((f) => f.account.id)
              .toSet()
        : const <String>{};
    final algorithm = ExploreAlgorithm.fromStorage(
      ref.watch(
        appSettingsProvider.select((settings) => settings.exploreSettings.mode),
      ),
    );
    final preferences = ref.watch(sharedPreferencesProvider);

    final hasQuickFilters =
        _selectedCategoryIds.isNotEmpty || _selectedTags.isNotEmpty;
    final hasAnyFilter = hasQuickFilters || (_section != null && signedIn);

    final categoriesByItem = <String, Set<String>>{
      for (final item in items)
        item.id: exploreTaxonomy.categoryIdsForItem(
          item,
          boardTitles: boardTitles,
        ),
    };
    var visible = items;
    if (signedIn && _section == 'subscriptions') {
      visible = visible
          .where((it) => it.boardId != null && followedIds.contains(it.boardId))
          .toList(growable: false);
    } else if (signedIn && _section == 'friends') {
      visible = visible
          .where((it) => it.authorId != null && friendIds.contains(it.authorId))
          .toList(growable: false);
    }
    if (_selectedCategoryIds.isNotEmpty) {
      visible = visible
          .where(
            (it) => (categoriesByItem[it.id] ?? const <String>{}).any(
              _selectedCategoryIds.contains,
            ),
          )
          .toList(growable: false);
    }
    if (_selectedTags.isNotEmpty) {
      visible = visible
          .where((it) => it.tags.any(_selectedTags.contains))
          .toList(growable: false);
    }
    visible = rankExploreItems(
      visible,
      algorithm: algorithm,
      followedBoardIds: followedIds,
    );

    final activeCount = _selectedCategoryIds.length + _selectedTags.length;

    if (!wide) {
      return AppScaffold(
        isNoBackground: true,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bottomClearance = MediaQuery.paddingOf(context).bottom;
            final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
            final fabHeight = (constraints.maxHeight - bottomClearance).clamp(
              0.0,
              double.infinity,
            );
            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: ExplorePalette.bg,
                    child: _buildFeedScroll(
                      context,
                      mobile: true,
                      signedIn: signedIn,
                      state: state,
                      feedAsync: feedAsync,
                      items: items,
                      visible: visible,
                      boards: boards,
                      boardTitles: boardTitles,
                      activeCount: activeCount,
                      hasQuickFilters: hasQuickFilters,
                      hasAnyFilter: hasAnyFilter,
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: bottomNavCollapsed,
                  builder: (context, reading, _) => ExploreCreateFab(
                    bounds: Size(constraints.maxWidth, fabHeight.toDouble()),
                    reading: reading,
                    readingBounds: Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    ),
                    readingBottomInset: safeBottom + 12,
                    preferences: preferences,
                    onPick: _openCreateContent,
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    return AppScaffold(
      isNoBackground: true,
      body: ColoredBox(
        color: ExplorePalette.bg,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showRail = constraints.maxWidth >= 1040;
            final railCollapsed = ref.watch(exploreRailCollapsedProvider);
            final row = Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 850),
                      child: _buildFeedScroll(
                        context,
                        mobile: false,
                        signedIn: signedIn,
                        state: state,
                        feedAsync: feedAsync,
                        items: items,
                        visible: visible,
                        boards: boards,
                        boardTitles: boardTitles,
                        activeCount: activeCount,
                        hasQuickFilters: hasQuickFilters,
                        hasAnyFilter: hasAnyFilter,
                      ),
                    ),
                  ),
                ),
                if (showRail)
                  SizedBox(
                    width: railCollapsed ? 56 : 322,
                    child: railCollapsed
                        ? _ExploreRailMini(
                            onExpand: () => ref
                                .read(exploreRailCollapsedProvider.notifier)
                                .set(false),
                          )
                        : ExploreRail(
                            items: items,
                            boardTitles: boardTitles,
                            selectedCategoryIds: _selectedCategoryIds,
                            followedCategoryIds: _followedCategoryIds,
                            selectedTags: _selectedTags,
                            enabledCommonTags: _enabledCommonTags,
                            enabledSecondaryTags: _enabledSecondaryTags,
                            enabledTopicTags: _enabledTopicTags,
                            customCommonTags: _customCommonTags,
                            onToggleCategory: _toggleCategory,
                            onToggleTag: _toggleTag,
                            onFollowCategory: _toggleFollowCategory,
                            onClearFilters: _clearFilters,
                            onOpenItem: _openItem,
                            onOpenTaxonomy: _showTaxonomy,
                            onCollapse: () => ref
                                .read(exploreRailCollapsedProvider.notifier)
                                .set(true),
                          ),
                  ),
              ],
            );
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: row,
              ),
            );
          },
        ),
      ),
    );
  }

  LkmContentItem? _pickHero(List<LkmContentItem> items) {
    if (items.isEmpty) return null;
    for (final item in items) {
      if (item.isFeatured) return item;
    }
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekly = items
        .where((it) => (it.publishedAt ?? it.createdAt).isAfter(weekAgo))
        .toList();
    final pool = weekly.isEmpty ? items : weekly;
    pool.sort(
      (a, b) => (b.likeCount * 2 + b.commentCount * 3).compareTo(
        a.likeCount * 2 + a.commentCount * 3,
      ),
    );
    return pool.first;
  }

  Widget _buildFeedScroll(
    BuildContext context, {
    required bool mobile,
    required bool signedIn,
    required ExploreFeedState? state,
    required AsyncValue<ExploreFeedState> feedAsync,
    required List<LkmContentItem> items,
    required List<LkmContentItem> visible,
    required List<LkmBoard> boards,
    required Map<String, String> boardTitles,
    required int activeCount,
    required bool hasQuickFilters,
    required bool hasAnyFilter,
  }) {
    final horizontal = mobile ? 20.0 : 32.0;
    final algorithm = ExploreAlgorithm.fromStorage(
      ref.watch(
        appSettingsProvider.select((settings) => settings.exploreSettings.mode),
      ),
    );
    final hero = (!hasAnyFilter && (_section == null || !signedIn))
        ? _pickHero(items)
        : null;
    final firstLoading = feedAsync.isLoading && items.isEmpty;
    final firstError = feedAsync.hasError && items.isEmpty;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mobile)
          _MobileAppBar(
            topInset: MediaQuery.paddingOf(context).top,
            onSearch: () => openUniversalSearch(context, tab: SearchTab.posts),
            onNotifications: () => showAttentionModal(
              id: 'notifications',
              replaceIfExists: true,
              barrierDismissible: true,
              builder: (context, dismiss) =>
                  NotificationModal(onDismiss: dismiss),
            ),
          )
        else
          _DesktopPageHead(itemCount: items.length),
        SizedBox(height: mobile ? 12 : 19),
        _TabsRow(
          mobile: mobile,
          signedIn: signedIn,
          section: _section,
          activeCount: activeCount,
          algorithm: algorithm,
          onAlgorithmSelected: _setAlgorithm,
          onSection: (value) => setState(() => _section = value),
          onFilter: _showFilterSheet,
          onClear: _clearFilters,
        ),
        if (hasQuickFilters) ...[
          const SizedBox(height: 12),
          _ActiveFilters(
            categoryIds: _selectedCategoryIds,
            tags: _selectedTags,
            onRemoveCategory: _toggleCategory,
            onRemoveTag: _toggleTag,
            onClear: _clearFilters,
          ),
        ],
        if (!signedIn && !_guestDismissed) ...[
          SizedBox(height: mobile ? 12 : 16),
          ExploreGuestStrip(
            compact: mobile,
            onLogin: () => context.router.push(LoginRoute()),
            onDismiss: () => setState(() => _guestDismissed = true),
          ),
        ],
        if (hero != null) ...[
          SizedBox(height: mobile ? 0 : 0),
          ExploreEditorialHero(
            item: hero,
            compact: mobile,
            onTap: () => _openItem(hero),
          ),
        ] else if (firstLoading && !hasAnyFilter) ...[
          SizedBox(height: mobile ? 0 : 0),
          _HeroSkeleton(compact: mobile),
        ],
        SizedBox(height: mobile ? 14 : 17),
        _FeedHeading(
          mobile: mobile,
          title: switch (algorithm) {
            ExploreAlgorithm.personalized => '为你推荐',
            ExploreAlgorithm.top => '热门讨论',
            ExploreAlgorithm.latest => '最新讨论',
          },
          countLabel: hasAnyFilter
              ? '· ${visible.length} 条结果'
              : (state != null ? '· ${state.total} 条' : ''),
          onRefresh: () => ref.invalidate(exploreFeedProvider),
        ),
        const SizedBox(height: 4),
      ],
    );

    final children = <Widget>[];
    if (firstError) {
      children.add(
        _FeedError(
          error: feedAsync.error,
          onRetry: () => ref.invalidate(exploreFeedProvider),
        ),
      );
    } else if (firstLoading) {
      children.add(const _PostSkeletonList());
    } else if (visible.isEmpty) {
      children.add(
        _FeedEmpty(
          filtered: hasAnyFilter,
          onClear: _clearFilters,
          onRefresh: () => ref.invalidate(exploreFeedProvider),
        ),
      );
    } else {
      for (var i = 0; i < visible.length; i++) {
        final item = visible[i];
        children.add(
          ExplorePostTile(
            key: ValueKey(item.id),
            item: item,
            boardTitle: item.boardId == null ? null : boardTitles[item.boardId],
            compact: mobile,
            showDivider: i < visible.length - 1 || (state?.hasMore ?? false),
            onTap: () => _openItem(item),
          ),
        );
      }
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return CustomScrollView(
      controller: _feedScroll,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            mobile ? 0 : 24,
            horizontal,
            0,
          ),
          sliver: SliverToBoxAdapter(child: header),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          sliver: SliverList(delegate: SliverChildListDelegate(children)),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              14,
              horizontal,
              bottomInset + (mobile ? 108 : 46),
            ),
            child: _FeedFooter(
              state: state,
              hasVisible: visible.isNotEmpty,
              onLoadMore: () =>
                  ref.read(exploreFeedProvider.notifier).loadMore(),
              onRefresh: () => ref.invalidate(exploreFeedProvider),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCreateContent(CreateContentKind kind) async {
    if (!ref.read(lkmApiSessionProvider).isSignedIn) {
      await _showGuestAuthDialog();
      return;
    }
    switch (kind) {
      case CreateContentKind.post:
        await context.router.push(PostComposeRoute());
        break;
      case CreateContentKind.article:
        await context.router.push(ArticleComposeRoute());
        break;
      case CreateContentKind.blog:
        await context.router.push(BlogComposeRoute());
        break;
    }
  }

  Future<void> _showGuestAuthDialog() async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('登录后使用完整功能'),
        content: const Text('注册或登录后，就可以发帖、发文章和发布博客。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('暂不'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('register'),
            child: const Text('注册'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop('login'),
            child: const Text('登录'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'register') {
      await context.router.push(const RegisterRoute());
    } else {
      await context.router.push(LoginRoute());
    }
  }
}

// ---------------------------------------------------------------------------
// Header pieces
// ---------------------------------------------------------------------------

/// Opens the explore entrances sheet (categories/tags, shuffle, footprints,
/// and draft box). Both the desktop and mobile headers expose the same entry.
void _showExploreEntrancesSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: false,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Text(
                'explore'.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Symbols.category),
              title: Text('categoriesAndTags'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.router.push(PostCategoriesListRoute());
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Symbols.shuffle),
              title: Text('postShuffle'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.router.push(const PostShuffleRoute());
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Symbols.footprint),
              title: Text('browseFootprints'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.router.push(const BookmarksRoute());
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Symbols.drafts),
              title: Text('draftBox'.tr()),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.router.push(const DraftBoxRoute());
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _exploreEntrancesButton(BuildContext context) => IconButton(
  icon: const Icon(Symbols.more_vert),
  tooltip: 'more'.tr(),
  onPressed: () => _showExploreEntrancesSheet(context),
);

class _DesktopPageHead extends StatelessWidget {
  const _DesktopPageHead({required this.itemCount});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    '探索',
                    style: TextStyle(
                      color: ExplorePalette.ink,
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -1.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 25,
                    height: 25,
                    decoration: BoxDecoration(
                      color: ExplorePalette.limeSoft.withValues(alpha: .8),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Symbols.auto_awesome,
                      size: 15,
                      color: ExplorePalette.brand600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                '连接不同学科的想法与发现',
                style: TextStyle(color: ExplorePalette.muted, fontSize: 13.5),
              ),
            ],
          ),
        ),
        if (itemCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0x1214231C)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: ExplorePalette.brand500,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '已载入 $itemCount 条新讨论',
                  style: const TextStyle(
                    color: ExplorePalette.muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        _exploreEntrancesButton(context),
      ],
    );
  }
}

class _MobileAppBar extends StatelessWidget {
  const _MobileAppBar({
    required this.topInset,
    required this.onSearch,
    required this.onNotifications,
  });

  final double topInset;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topInset + 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (SolDrawerButton.isShownIn(context)) const SolDrawerButton(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '探索',
                      style: TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.95,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F3CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Symbols.auto_awesome,
                        size: 13,
                        color: ExplorePalette.brand600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  '连接不同学科的想法与发现',
                  style: TextStyle(color: ExplorePalette.muted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          _RoundIcon(
            icon: Symbols.search,
            onTap: onSearch,
            tooltip: 'search'.tr(),
          ),
          const SizedBox(width: 7),
          _RoundIcon(
            icon: Symbols.notifications,
            onTap: onNotifications,
            tooltip: 'notifications'.tr(),
            showDot: true,
          ),
          const SizedBox(width: 4),
          _exploreEntrancesButton(context),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: .8),
            border: Border.all(color: const Color(0x1214231C)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 19, color: ExplorePalette.ink2),
              if (showDot)
                Positioned(
                  top: 8,
                  right: 9,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFD9774F),
                      border: Border.all(
                        color: const Color(0xFFF7F9F3),
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabsRow extends StatelessWidget {
  const _TabsRow({
    required this.mobile,
    required this.signedIn,
    required this.section,
    required this.activeCount,
    required this.algorithm,
    required this.onAlgorithmSelected,
    required this.onSection,
    required this.onFilter,
    required this.onClear,
  });

  final bool mobile;
  final bool signedIn;
  final String? section;
  final int activeCount;
  final ExploreAlgorithm algorithm;
  final ValueChanged<ExploreAlgorithm> onAlgorithmSelected;
  final ValueChanged<String?> onSection;
  final VoidCallback onFilter;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tabs = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECE4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Tab(
            label: '全部',
            active: section == null,
            locked: false,
            onTap: () => onSection(null),
            compact: mobile,
          ),
          _Tab(
            label: '已订阅',
            active: signedIn && section == 'subscriptions',
            locked: !signedIn,
            onTap: () => onSection('subscriptions'),
            compact: mobile,
          ),
          _Tab(
            label: '好友圈',
            active: signedIn && section == 'friends',
            locked: !signedIn,
            onTap: () => onSection('friends'),
            compact: mobile,
          ),
        ],
      ),
    );
    final filterButton = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onFilter,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x1714231C)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Symbols.tune,
                size: 16,
                color: ExplorePalette.brand600,
              ),
              const SizedBox(width: 5),
              const Text(
                '筛选',
                style: TextStyle(
                  color: ExplorePalette.ink2,
                  fontSize: 12.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (activeCount > 0) ...[
                const SizedBox(width: 5),
                Container(
                  constraints: const BoxConstraints(minWidth: 17),
                  height: 17,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ExplorePalette.brand,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$activeCount',
                    style: const TextStyle(
                      color: Color(0xFFF6FFE9),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final filter = mobile
        ? filterButton
        : ExploreAlgorithmMenuButton(
            selected: algorithm,
            onSelected: onAlgorithmSelected,
          );

    return Row(
      children: [
        tabs,
        const Spacer(),
        if (activeCount > 0)
          InkWell(
            onTap: onClear,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Symbols.close, size: 13, color: ExplorePalette.muted),
                  SizedBox(width: 3),
                  Text(
                    '清除筛选',
                    style: TextStyle(
                      color: ExplorePalette.muted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        filter,
      ],
    );
  }
}

/// 收纳态的右侧栏：一条窄栏，仅保留展开入口与常用区块的快捷图标。
class _ExploreRailMini extends StatelessWidget {
  const _ExploreRailMini({required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: ExplorePalette.line, width: 1)),
      ),
      child: Column(
        children: [
          Tooltip(
            message: '展开侧栏',
            child: IconButton(
              onPressed: onExpand,
              icon: const Icon(Symbols.right_panel_open, size: 18),
              color: ExplorePalette.ink2,
              visualDensity: VisualDensity.compact,
            ),
          ),
          Container(height: 1, color: ExplorePalette.line),
          for (final entry in const [
            (Symbols.category, '板块与标签'),
            (Symbols.trending_up, '本周热议'),
            (Symbols.local_fire_department, '活跃用户'),
          ]) ...[
            Tooltip(
              message: entry.$2,
              child: IconButton(
                onPressed: onExpand,
                icon: Icon(entry.$1, size: 19),
                color: ExplorePalette.muted,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.active,
    required this.locked,
    required this.onTap,
    required this.compact,
  });

  final String label;
  final bool active;
  final bool locked;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      elevation: 0,
      shadowColor: Colors.transparent,
      child: InkWell(
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 11 : 15,
            vertical: compact ? 7 : 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (active) ...[
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF3A9D74),
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: active
                      ? ExplorePalette.brand
                      : (locked
                            ? const Color(0xFF84918A)
                            : const Color(0xFF5F7067)),
                  fontSize: compact ? 12.3 : 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (locked) ...[
                const SizedBox(width: 4),
                const Icon(Symbols.lock, size: 11.5, color: Color(0xFF84918A)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.categoryIds,
    required this.tags,
    required this.onRemoveCategory,
    required this.onRemoveTag,
    required this.onClear,
  });

  final Set<String> categoryIds;
  final Set<String> tags;
  final ValueChanged<String> onRemoveCategory;
  final ValueChanged<String> onRemoveTag;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          '当前筛选',
          style: TextStyle(color: ExplorePalette.muted, fontSize: 11.3),
        ),
        for (final id in categoryIds)
          _FilterPill(
            label: '分类 · ${exploreTaxonomy.titleFor(id)}',
            color: ExplorePalette.brand600,
            background: ExplorePalette.brand50,
            border: const Color(0xFFD9E9DC),
            onRemove: () => onRemoveCategory(id),
          ),
        for (final tag in tags)
          _FilterPill(
            label: '标签 · #$tag',
            color: ExplorePalette.violet,
            background: ExplorePalette.violetSoft,
            border: ExplorePalette.violetLine,
            onRemove: () => onRemoveTag(tag),
          ),
        InkWell(
          onTap: onClear,
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Symbols.close, size: 11, color: ExplorePalette.muted),
                SizedBox(width: 2),
                Text(
                  '清除',
                  style: TextStyle(color: ExplorePalette.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.color,
    required this.background,
    required this.border,
    required this.onRemove,
  });

  final String label;
  final Color color;
  final Color background;
  final Color border;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 29,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 3),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Icon(Symbols.close, size: 12, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedHeading extends StatelessWidget {
  const _FeedHeading({
    required this.mobile,
    required this.title,
    required this.countLabel,
    required this.onRefresh,
  });

  final bool mobile;
  final String title;
  final String countLabel;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: ExplorePalette.ink,
            fontSize: mobile ? 16.5 : 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          countLabel,
          style: const TextStyle(
            color: ExplorePalette.faint,
            fontSize: 11.3,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Tooltip(
          message: 'refresh'.tr(),
          child: InkWell(
            onTap: onRefresh,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Symbols.refresh, size: 14, color: ExplorePalette.muted),
                  SizedBox(width: 4),
                  Text(
                    '刷新',
                    style: TextStyle(
                      color: ExplorePalette.ink2,
                      fontSize: 11.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(0, compact ? 15 : 22, 0, compact ? 17 : 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x52E8F3DC), Color(0x00F3F5EF)],
        ),
        border: Border(
          bottom: BorderSide(color: ExplorePalette.line, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Bone(width: 108, height: compact ? 23 : 25, radius: 99),
          SizedBox(height: compact ? 15 : 17),
          _Bone(
            width: compact ? 280 : 420,
            height: compact ? 18 : 22,
            radius: 7,
          ),
          const SizedBox(height: 10),
          _Bone(
            width: compact ? 210 : 310,
            height: compact ? 18 : 22,
            radius: 7,
          ),
          SizedBox(height: compact ? 16 : 15),
          Row(
            children: [
              _Bone(
                width: compact ? 22 : 24,
                height: compact ? 22 : 24,
                radius: 99,
              ),
              const SizedBox(width: 7),
              _Bone(width: 140, height: 9, radius: 5),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({required this.width, required this.height, this.radius = 6});
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFE0E9DD),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _PostSkeletonList extends StatelessWidget {
  const _PostSkeletonList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 17),
            decoration: BoxDecoration(
              border: i == 3
                  ? null
                  : const Border(
                      bottom: BorderSide(color: ExplorePalette.line, width: 1),
                    ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    _Bone(width: 36, height: 36, radius: 99),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Bone(width: 72, height: 10, radius: 5),
                        SizedBox(height: 7),
                        _Bone(width: 110, height: 8, radius: 4),
                      ],
                    ),
                    Spacer(),
                    _Bone(width: 34, height: 10, radius: 5),
                  ],
                ),
                const SizedBox(height: 15),
                const _Bone(width: 88 * 4, height: 15, radius: 7),
                const SizedBox(height: 12),
                const _Bone(width: 88 * 5, height: 10, radius: 5),
                const SizedBox(height: 8),
                const _Bone(width: 88 * 3.4, height: 10, radius: 5),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const _Bone(width: 84, height: 24, radius: 8),
                    const SizedBox(width: 10),
                    const _Bone(width: 46, height: 9, radius: 4),
                    const SizedBox(width: 10),
                    const _Bone(width: 46, height: 9, radius: 4),
                    const Spacer(),
                    const _Bone(width: 32, height: 10, radius: 5),
                    const SizedBox(width: 10),
                    const _Bone(width: 32, height: 10, radius: 5),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FeedError extends StatelessWidget {
  const _FeedError({required this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: ExplorePalette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ExplorePalette.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Symbols.cloud_off, size: 36, color: ExplorePalette.muted),
          const SizedBox(height: 12),
          const Text(
            '暂时没能加载讨论',
            style: TextStyle(
              color: ExplorePalette.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '请检查网络后重试。$error',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ExplorePalette.muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Symbols.refresh, size: 16),
            label: const Text('重新加载'),
          ),
        ],
      ),
    );
  }
}

class _FeedEmpty extends StatelessWidget {
  const _FeedEmpty({
    required this.filtered,
    required this.onClear,
    required this.onRefresh,
  });

  final bool filtered;
  final VoidCallback onClear;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: ExplorePalette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ExplorePalette.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: ExplorePalette.brand50,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Symbols.search,
              size: 26,
              color: ExplorePalette.brand500,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            filtered ? '没有同时符合这些条件的讨论' : '这里还没有讨论',
            style: const TextStyle(
              color: ExplorePalette.ink,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            filtered ? '可以少勾一个板块或标签，或者清除筛选，回到全部讨论。' : '稍后再来看看，或者成为第一个发起讨论的人。',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ExplorePalette.muted,
              fontSize: 12.5,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 16),
          if (filtered)
            FilledButton.icon(
              onPressed: onClear,
              icon: const Icon(Symbols.refresh, size: 16),
              label: const Text('清除筛选，查看全部'),
            )
          else
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Symbols.refresh, size: 16),
              label: const Text('刷新'),
            ),
        ],
      ),
    );
  }
}

class _FeedFooter extends StatelessWidget {
  const _FeedFooter({
    required this.state,
    required this.hasVisible,
    required this.onLoadMore,
    required this.onRefresh,
  });

  final ExploreFeedState? state;
  final bool hasVisible;
  final VoidCallback onLoadMore;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final current = state;
    if (current == null) return const SizedBox.shrink();
    if (current.loadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ExplorePalette.brand500,
            ),
          ),
        ),
      );
    }
    if (current.loadMoreError != null) {
      return Center(
        child: TextButton.icon(
          onPressed: onLoadMore,
          icon: const Icon(Symbols.refresh, size: 15),
          label: const Text('加载失败，点击重试'),
        ),
      );
    }
    if (current.hasMore) {
      return Center(
        child: TextButton(
          onPressed: onLoadMore,
          style: TextButton.styleFrom(foregroundColor: ExplorePalette.brand600),
          child: const Text('加载更多讨论'),
        ),
      );
    }
    if (!hasVisible) return const SizedBox.shrink();
    return Center(
      child: Text(
        '已经看完全部讨论',
        style: const TextStyle(color: ExplorePalette.faint, fontSize: 11.5),
      ),
    );
  }
}
