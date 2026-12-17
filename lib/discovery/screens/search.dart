import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:island/shared/widgets/api_page_list.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:island/accounts/widgets/account/account_name.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/chat/screens/chat_search_screen.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/search_api.dart';
import 'package:island/core/theme.dart';
import 'package:island/discovery/utils/search_navigation.dart';
import 'package:island/discovery/widgets/explore_card.dart';
import 'package:island/discovery/widgets/pill_app_bar.dart';
import 'package:island/posts/widgets/compose/post_shared.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/empty_state.dart';
import 'package:island/shared/widgets/extended_refresh_indicator.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

const kSearchPostListId = 'search';

/// Service-side content/file search. One family entry keeps the page's page
/// number and debounced query together.
final contentSearchProvider = FutureProvider.autoDispose
    .family<ApiPage<SearchHit>, ({String query, int page})>((ref, query) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => SearchApi(session.client).search(query.query, page: query.page),
      );
    });

/// Step between two floating result cards, matching the explore feed.
const _kResultGap = kExploreCardGap;

/// The band this page's pill actually occupies, measured from the top of the
/// viewport.
///
/// [kPillAppBarHeight] is only the capsule and its top gutter; the bar also
/// carries the status-bar inset, and the scaffold here draws it over the body
/// (`extendBodyBehindAppBar`). A section that reserved only the constant would
/// start its first result that many pixels *under* the capsule.
double _pillBand(BuildContext context) => MediaQuery.paddingOf(context).top;

enum SearchScope { local, remote }

@RoutePage()
class UniversalSearchScreen extends HookConsumerWidget {
  const UniversalSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(searchTabProvider);
    final searchQuery = useState<String>('');
    final debouncedSearchQuery = useState<String>('');
    final searchController = useTextEditingController();
    final searchFocusNode = useFocusNode();
    final debounceTimer = useRef<Timer?>(null);
    // Filter panel visibility, driven solely by the app bar action so it can
    // stay in sync across the sections that expose filters.
    final filtersVisible = useState(false);
    // Which section the results below the bar are drawn from. The sections
    // show the same kinds of rows, so they swap in place instead of sliding
    // in a new page.
    final activeTab = useState(selectedTab);
    const debounce = Duration(milliseconds: 450);
    final fade = useValueNotifier(0.0);
    final statusTop = MediaQuery.paddingOf(context).top;

    // The field borrows the body face rather than a bare `TextStyle`, so the
    // input keeps the app's letterforms, height and colour roles while only
    // tightening the size to sit inside the pill.
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fieldTextStyle = theme.textTheme.bodyMedium?.copyWith(fontSize: 14);
    final fieldHintStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
    );
    // Narrow bars drop the picker's caret instead of its label: the scope
    // stays readable, while the field keeps the width the caret would have
    // taken. Mirrors the way GroovyBox tightens its scope control on phones.
    final compactScope = MediaQuery.sizeOf(context).width < 460;

    // A query handed over by an outside entry point (the command palette) lands
    // in the field and runs straight away.
    final querySeed = ref.watch(searchQuerySeedProvider);
    useEffect(() {
      if (querySeed == null || querySeed.trim().isEmpty) return null;
      searchController.text = querySeed;
      searchQuery.value = querySeed;
      debouncedSearchQuery.value = querySeed;
      // Consuming the seed writes to a provider, which is not allowed while the
      // tree is building — the hook effect runs mid-build, so defer it.
      final seeds = ref.read(searchQuerySeedProvider.notifier);
      WidgetsBinding.instance.addPostFrameCallback((_) => seeds.clear());
      return null;
    }, [querySeed]);

    useEffect(() {
      if (searchQuery.value.isEmpty) {
        debounceTimer.value?.cancel();
        debouncedSearchQuery.value = '';
        return null;
      }

      debounceTimer.value?.cancel();
      debounceTimer.value = Timer(debounce, () {
        debouncedSearchQuery.value = searchQuery.value;
      });

      return () {
        debounceTimer.value?.cancel();
      };
    }, [searchQuery.value]);

    // Follow section requests from outside the page (chat list, posts...).
    useEffect(() {
      if (activeTab.value != selectedTab) activeTab.value = selectedTab;
      return null;
    }, [selectedTab]);

    // The workbench header's search box switches to this tab and asks for the
    // caret. auto_route only stops excluding the tab from focus a build after
    // the switch, so retry for a few frames until the field actually takes it.
    final focusRequest = ref.watch(searchFocusRequestProvider);
    useEffect(() {
      if (focusRequest == 0) return null;
      var attempts = 0;
      void tryFocus() {
        if (searchFocusNode.hasFocus) return;
        searchFocusNode.requestFocus();
        if (searchFocusNode.hasFocus) return;
        if (++attempts < 10 && searchFocusNode.context != null) {
          WidgetsBinding.instance.scheduleFrame();
          WidgetsBinding.instance.addPostFrameCallback((_) => tryFocus());
        }
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => tryFocus());
      return null;
    }, [focusRequest]);

    // The sections below the bar; each is handed the page's live notifiers, so
    // switching swaps which one the viewport shows without rebuilding the
    // bar or re-running the query.
    Widget buildResults(SearchTab tab) => switch (tab) {
      SearchTab.posts => _PostsSearchTab(
        searchQuery: debouncedSearchQuery,
        filtersVisible: filtersVisible,
      ),
      SearchTab.accounts => _AccountSearchTab(
        searchQuery: debouncedSearchQuery,
      ),
      SearchTab.messages => ChatMessageSearchView(
        searchQuery: debouncedSearchQuery,
        filtersVisible: filtersVisible,
      ),
    };

    // `extendBodyBehindAppBar` puts the results under the pill, which is what
    // lets them slide beneath it and fade its surface in; the background comes
    // from [AppBackground], the same one the old scaffold wrapper painted.
    //
    // The pill's band is *not* reserved here: a fixed gap above the sections
    // would stop their rows at the capsule instead of letting them run under
    // it, and the glass would have nothing to refract. Each section reserves
    // the band as its own first sliver/padding instead, so the first result
    // starts below the pill and everything after it slides underneath.
    return AppBackground(
      isRoot: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        // The results fade the bar's surface in as they slide under it, the same
        // way the explore feed drives its own header.
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) => updatePillFade(notification, fade),
          child: buildResults(activeTab.value),
        ),
        appBar: PillAppBar(
          fade: fade,
          statusTop: statusTop,
          child: Row(
            children: [
              // The same leading the explore bar uses, so both root tabs open
              // the drawer from the same spot.
              const SolDrawerButton(),
              const Gap(SolSpace.sm),
              Expanded(
                child: SearchBar(
                  backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                  overlayColor: WidgetStatePropertyAll(Colors.transparent),
                  // The bar floats on the pill's glass, so it must contribute
                  // no surface of its own — Material's default 6dp elevation
                  // would otherwise paint a shadow inside the capsule.
                  elevation: const WidgetStatePropertyAll(0.0),
                  shadowColor: const WidgetStatePropertyAll(Colors.transparent),
                  side: const WidgetStatePropertyAll(BorderSide.none),
                  shape: const WidgetStatePropertyAll(StadiumBorder()),
                  controller: searchController,
                  focusNode: searchFocusNode,
                  // The same control height the explore pill's row uses, so the
                  // two bars line up when switching pages.
                  constraints: const BoxConstraints(
                    minHeight: SolSpace.control,
                  ),
                  // Only the trailing edge is inset: the leading slot holds the
                  // section picker, which carries the explore picker's own
                  // inset so it lands on the same x as the bar it mirrors.
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.only(right: SolSpace.sm),
                  ),
                  hintText: 'search'.tr(),
                  hintStyle: WidgetStatePropertyAll(fieldHintStyle),
                  textStyle: WidgetStatePropertyAll(fieldTextStyle),
                  onTapOutside: (_) => searchFocusNode.unfocus(),
                  trailing: [
                    // The clear action grows out of the field instead of
                    // popping in on the first keystroke; the width animates
                    // with it so the text does not jump sideways.
                    AnimatedSize(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.centerRight,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: searchQuery.value.isEmpty
                            ? const SizedBox.shrink(
                                key: ValueKey('search-clear-hidden'),
                              )
                            : IconButton(
                                key: const ValueKey('search-clear-visible'),
                                tooltip: 'clear'.tr(),
                                onPressed: () {
                                  debounceTimer.value?.cancel();
                                  searchController.clear();
                                  searchQuery.value = '';
                                  debouncedSearchQuery.value = '';
                                  // Clearing is preparation for the next query,
                                  // not a dismissal: keep the caret and the
                                  // keyboard where they are.
                                  searchFocusNode.requestFocus();
                                },
                                icon: Icon(
                                  Symbols.close,
                                  size: 18,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 32,
                                  height: 32,
                                ),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    searchQuery.value = value;
                  },
                  onSubmitted: (value) {
                    debounceTimer.value?.cancel();
                    searchQuery.value = value;
                    debouncedSearchQuery.value = value;
                    searchFocusNode.unfocus();
                  },
                  // The section picker takes the search icon's slot, so the
                  // result kind is chosen at the field itself rather than from
                  // a second row of tabs under the bar.
                  leading: _SearchSectionButton(
                    tab: activeTab.value,
                    compact: compactScope,
                    onSelected: (tab) {
                      activeTab.value = tab;
                      ref.read(searchTabProvider.notifier).select(tab);
                    },
                  ),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: filtersVisible,
                builder: (context, visible, _) {
                  final supported = activeTab.value == SearchTab.messages;
                  return IconButton(
                    onPressed: supported
                        ? () => filtersVisible.value = !filtersVisible.value
                        : null,
                    icon: Icon(
                      visible ? Symbols.filter_list_off : Symbols.filter_list,
                    ),
                    tooltip: visible ? 'hideFilters'.tr() : 'showFilters'.tr(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section picker for the search bar's leading slot.
///
/// Shows the active section's icon and label where the search icon used to
/// sit, so the result kind is chosen at the field itself: the trigger paints
/// no surface of its own and floats directly on the bar's pill. It reads the
/// same `null`-free [SearchTab] vocabulary the rest of the page uses.
///
/// [compact] drops the caret on narrow bars, where the field needs the width
/// for the query itself; the label stays, so the scope is still readable and
/// the menu still opens under it.
class _SearchSectionButton extends StatelessWidget {
  final SearchTab tab;
  final ValueChanged<SearchTab> onSelected;
  final bool compact;

  const _SearchSectionButton({
    required this.tab,
    required this.onSelected,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = _searchSections.firstWhere(
      (section) => section.tab == tab,
      orElse: () => _searchSections.first,
    );
    final label = selected.label.tr();
    // Set at the field's own size and weight: the scope belongs beside the
    // query, not above it in hierarchy. A caret marks the trigger as a menu.
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      color: colorScheme.onSurface,
    );
    final icon = Icon(selected.icon, size: 20, color: colorScheme.onSurface);

    return MenuAnchor(
      animated: true,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerHigh,
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: SolRadius.menuRadius),
        ),
      ),
      builder: (context, controller, child) {
        return InkWell(
          borderRadius: SolRadius.pillRadius,
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SolSpace.sm,
              vertical: SolSpace.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: SolSpace.sm,
              children: [
                icon,
                Text(label, style: labelStyle),
                if (!compact)
                  Icon(
                    Symbols.expand_more,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        );
      },
      menuChildren: [
        for (final section in _searchSections)
          MenuItemButton(
            leadingIcon: Icon(section.icon, size: 20),
            trailingIcon: tab == section.tab
                ? const Icon(Symbols.check, size: 18)
                : null,
            onPressed: () => onSelected(section.tab),
            child: Text(section.label.tr()),
          ),
      ],
    );
  }
}

class _SearchSection {
  final SearchTab tab;
  final String label;
  final IconData icon;

  const _SearchSection({
    required this.tab,
    required this.label,
    required this.icon,
  });
}

const _searchSections = <_SearchSection>[
  _SearchSection(tab: SearchTab.posts, label: 'posts', icon: Symbols.article),
  _SearchSection(
    tab: SearchTab.accounts,
    label: 'accounts',
    icon: Symbols.person,
  ),
  _SearchSection(
    tab: SearchTab.messages,
    label: 'messages',
    icon: Symbols.chat,
  ),
];

class _PostsSearchTab extends HookConsumerWidget {
  final ValueNotifier<String> searchQuery;
  final ValueNotifier<bool> filtersVisible;

  const _PostsSearchTab({
    required this.searchQuery,
    required this.filtersVisible,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = searchQuery.value.trim();
    final band = _pillBand(context) + _kResultGap;
    if (query.isEmpty) {
      return CustomScrollView(
        slivers: [
          SliverGap(band),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Symbols.search,
              title: 'feedSearchHint'.tr(),
              description: 'feedSearchEmpty'.tr(),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: band),
      child: ApiPageList<SearchHit>(
        provider: (page) => contentSearchProvider((query: query, page: page)),
        itemBuilder: (context, hit) {
          final isFile = hit.contentType == 'library_file';
          final meta = [
            hit.contentType,
            if (hit.authorName.isNotEmpty) hit.authorName,
            if (hit.excerpt.isNotEmpty) hit.excerpt,
          ].join(' · ');
          return SearchResultCard(
            child: ListTile(
              leading: Icon(
                isFile ? Symbols.folder_open : Symbols.article,
                size: 22,
              ),
              title: Text(
                hit.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                meta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Symbols.chevron_right),
              onTap: () => context.router.push(
                isFile
                    ? FileDetailRoute(id: hit.id)
                    : ContentDetailRoute(id: hit.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AccountSearchTab extends HookConsumerWidget {
  final ValueNotifier<String> searchQuery;

  const _AccountSearchTab({required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountResults = useState<List<SnAccount>>([]);
    final publisherResults = useState<List<SnPublisher>>([]);
    final isSearching = useState(false);
    final requestToken = useRef(0);

    Future<void> performSearch(String query) async {
      final normalizedQuery = query.trim();
      final token = ++requestToken.value;

      if (normalizedQuery.isEmpty) {
        accountResults.value = [];
        publisherResults.value = [];
        isSearching.value = false;
        return;
      }

      isSearching.value = true;
      try {
        final session = ref.read(lkmApiSessionProvider);
        final results = await Future.wait<dynamic>([
          ref.read(searchAccountsProvider(query: normalizedQuery).future),
          session.client.getList(
            '/sphere/publishers/search',
            query: {'query': normalizedQuery},
            parseItem: SnPublisher.fromJson,
          ),
        ]);

        if (token == requestToken.value) {
          accountResults.value = results[0] as List<SnAccount>;
          publisherResults.value = results[1] as List<SnPublisher>;
        }
      } catch (err) {
        if (token == requestToken.value) {
          showErrorAlert(err);
        }
      } finally {
        if (token == requestToken.value) {
          isSearching.value = false;
        }
      }
    }

    // Listen to debounced search query changes and update the list.
    useEffect(() {
      performSearch(searchQuery.value);
      return null;
    }, [searchQuery.value]);

    // Combine and display results - accounts first, then publishers.
    final allResults = [
      ...accountResults.value.map(
        (account) => {'type': 'account', 'data': account},
      ),
      ...publisherResults.value.map(
        (publisher) => {'type': 'publisher', 'data': publisher},
      ),
    ];

    return ExtendedRefreshIndicator(
      onRefresh: () => performSearch(searchQuery.value),
      child: CustomScrollView(
        slivers: [
          SliverGap(_pillBand(context) + _kResultGap),
          if (isSearching.value)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (allResults.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                key: const Key('accountSearchEmpty'),
                icon: searchQuery.value.isEmpty
                    ? Symbols.search
                    : Symbols.search_off,
                title: searchQuery.value.isEmpty
                    ? 'searchUsersEmpty'.tr()
                    : 'searchUsersNoResults'.tr(),
                description: searchQuery.value.isEmpty
                    ? 'searchAccountsHint'.tr()
                    : 'tryDifferentKeywords'.tr(),
              ),
            )
          else
            SliverPadding(
              // The feed's gutter, with the last card clear of the tab shell's
              // bottom bar.
              padding: EdgeInsets.only(
                left: SolSpace.md,
                right: SolSpace.md,
                bottom: MediaQuery.paddingOf(context).bottom + _kResultGap,
              ),
              sliver: SliverList.separated(
                itemCount: allResults.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: _kResultGap),
                itemBuilder: (context, index) {
                  final result = allResults[index];
                  if (result['type'] == 'publisher') {
                    final publisher = result['data'] as SnPublisher;
                    return SearchResultCard(
                      child: ListTile(
                        contentPadding: const EdgeInsets.only(
                          left: 16,
                          right: 12,
                        ),
                        onTap: () {
                          context.router.push(
                            PublisherProfileRoute(name: publisher.name),
                          );
                        },
                        leading: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ProfilePictureWidget(
                              file: publisher.picture,
                              fallbackName: publisher.nick,
                              borderRadius: publisher.type == 0 ? null : 6,
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    width: 1.5,
                                  ),
                                ),
                                child: publisher.account != null
                                    ? ProfilePictureWidget(
                                        file:
                                            publisher.account?.profile.picture,
                                        fallbackName: publisher.account?.nick,
                                      )
                                    : Icon(
                                        publisher.type == 0
                                            ? Symbols.person
                                            : Symbols.corporate_fare,
                                        size: 10,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer,
                                      ),
                              ),
                            ),
                          ],
                        ),
                        title: Text(
                          publisher.nick.isNotEmpty
                              ? publisher.nick
                              : publisher.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          publisher.bio,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: const Icon(
                          Symbols.chevron_right,
                        ).padding(right: 12),
                      ),
                    );
                  } else {
                    final account = result['data'] as SnAccount;
                    return SearchResultCard(
                      child: ListTile(
                        contentPadding: const EdgeInsets.only(
                          left: 16,
                          right: 12,
                        ),
                        onTap: () {
                          context.router.push(
                            AccountProfileRoute(name: account.name),
                          );
                        },
                        leading: Stack(
                          children: [
                            ProfilePictureWidget(
                              file: account.profile.picture,
                              fallbackName: account.nick,
                            ),
                          ],
                        ),
                        title: AccountName(
                          account: account,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          account.profile.bio,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: const Icon(
                          Symbols.chevron_right,
                        ).padding(right: 12),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// One account or publisher hit: its own floating card.
///
/// Both results draw the same row, so they share the explore feed's card
/// surface instead of sitting in a divider-separated list.
class SearchResultCard extends StatelessWidget {
  final Widget child;

  const SearchResultCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: PostRowSurface(child: child),
      ),
    );
  }
}
