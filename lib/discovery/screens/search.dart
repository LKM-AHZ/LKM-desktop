import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/chat/screens/chat_search_screen.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/columns_api.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/api/search_api.dart';
import 'package:island/core/theme.dart';
import 'package:island/discovery/pods/explore_content_pods.dart';
import 'package:island/discovery/pods/search_pods.dart';
import 'package:island/discovery/utils/search_navigation.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:island/posts/screens/publisher_profile.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:network_sdk/network_sdk.dart';

const double _kResultGap = 10;

/// Existing `/search` endpoint, narrowed by the scopes it can express.
final searchContentResultsProvider = FutureProvider.autoDispose
    .family<ApiPage<SearchHit>, ({String query, SearchScope scope})>((
      ref,
      key,
    ) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => SearchApi(
          session.client,
        ).search(key.query, contentType: key.scope.contentType, limit: 30),
      );
    });

/// Accounts already have a dedicated search endpoint; publishers use the
/// organization search endpoint. Both are merged into one account tab.
final searchAccountResultsProvider = FutureProvider.autoDispose
    .family<({List<SnAccount> accounts, List<SnPublisher> publishers}), String>(
      (ref, query) async {
        final session = ref.watch(lkmApiSessionProvider);
        final results = await Future.wait<dynamic>([
          ref.watch(searchAccountsProvider(query: query).future),
          session.run(
            () => session.client.getList(
              '/sphere/organizations/search',
              query: {'query': query},
              parseItem: SnPublisher.fromJson,
            ),
          ),
        ]);
        return (
          accounts: results[0] as List<SnAccount>,
          publishers: results[1] as List<SnPublisher>,
        );
      },
    );

@RoutePage()
class UniversalSearchScreen extends ConsumerStatefulWidget {
  const UniversalSearchScreen({super.key});

  @override
  ConsumerState<UniversalSearchScreen> createState() =>
      _UniversalSearchScreenState();
}

class _UniversalSearchScreenState extends ConsumerState<UniversalSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<bool> _filtersVisible = ValueNotifier(false);
  Timer? _debounce;
  String _query = '';
  bool _tagMode = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _filtersVisible.dispose();
    super.dispose();
  }

  void _applyQuery(String raw, {bool addHistory = false}) {
    final trimmed = raw.trim();
    final isTag = trimmed.startsWith('#');
    var effective = trimmed;
    if (isTag) {
      effective = trimmed.replaceFirst(RegExp(r'^#+\s*'), '').trim();
      if (effective.isNotEmpty &&
          ref.read(searchScopeProvider) != SearchScope.all) {
        ref.read(searchScopeProvider.notifier).select(SearchScope.all);
      }
    }
    if (addHistory && trimmed.isNotEmpty) {
      ref.read(searchHistoryProvider.notifier).add(trimmed);
    }
    setState(() {
      _query = effective;
      _tagMode = isTag && effective.isNotEmpty;
    });
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      _applyQuery('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) _applyQuery(value);
    });
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.startsWith('#') &&
        trimmed.replaceFirst(RegExp(r'^#+\s*'), '').trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('在 # 后输入标签名称')));
      return;
    }
    _applyQuery(value, addHistory: trimmed.isNotEmpty);
    _focusNode.unfocus();
  }

  void _selectScope(SearchScope scope) {
    if (_tagMode) {
      final stripped = _controller.text.replaceFirst(RegExp(r'^#+\s*'), '');
      _controller.value = TextEditingValue(
        text: stripped,
        selection: TextSelection.collapsed(offset: stripped.length),
      );
      setState(() => _tagMode = false);
      _applyQuery(stripped);
    }
    ref.read(searchScopeProvider.notifier).select(scope);
  }

  void _submitFromLanding(String raw) {
    _controller.value = TextEditingValue(
      text: raw,
      selection: TextSelection.collapsed(offset: raw.length),
    );
    _applyQuery(raw, addHistory: true);
    _focusNode.unfocus();
  }

  void _returnToOrigin() {
    final origin = ref.read(searchReturnTabProvider);
    if (origin == null) return;
    ref.read(searchReturnTabProvider.notifier).clear();
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _tagMode = false;
    });
    final tabsRouter = TabsRouterScope.of(context, watch: false)?.controller;
    tabsRouter?.setActiveIndex(origin);
  }

  void _clearToLanding() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _tagMode = false;
    });
    _focusNode.unfocus();
  }

  void _handleHeaderBack() {
    if (ref.read(searchReturnTabProvider) != null) {
      _returnToOrigin();
      return;
    }
    _clearToLanding();
    final tabsRouter = TabsRouterScope.of(context, watch: false)?.controller;
    if (tabsRouter != null) {
      final exploreIndex = tabsRouter.stackData.indexWhere(
        (data) => data.name == ExploreRoute.name,
      );
      if (exploreIndex >= 0) tabsRouter.setActiveIndex(exploreIndex);
    }
  }

  Widget _buildResults(SearchScope scope) {
    return switch (scope) {
      SearchScope.all ||
      SearchScope.post ||
      SearchScope.article ||
      SearchScope.file => _ContentResults(query: _query, scope: scope),
      SearchScope.board ||
      SearchScope.project ||
      SearchScope.column => _DirectoryResults(query: _query, scope: scope),
      SearchScope.account => _AccountResults(query: _query),
      SearchScope.info => _InfoResults(
        query: _query,
        filtersVisible: _filtersVisible,
      ),
    };
  }

  String get _searchHint => switch (ref.read(searchScopeProvider)) {
    SearchScope.all => '搜索板块、帖子、文章、项目…',
    final scope => '搜索${scope.label}…',
  };

  Widget _buildSearchBar(BuildContext context, {required bool desktop}) {
    final compactScope = MediaQuery.sizeOf(context).width < 460;
    final scope = ref.read(searchScopeProvider);
    return Container(
      height: desktop ? 64 : 58,
      padding: EdgeInsets.all(desktop ? 8 : 7),
      decoration: BoxDecoration(
        color: ExplorePalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ExplorePalette.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F2B21),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _SearchScopeButton(
            scope: scope,
            compact: compactScope,
            onSelected: _selectScope,
          ),
          Container(width: 1, height: 22, color: ExplorePalette.line),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('universal-search-bar'),
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                color: ExplorePalette.ink,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                filled: false,
                hintText: _searchHint,
                hintStyle: const TextStyle(
                  color: ExplorePalette.faint,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              onTapOutside: (_) => _focusNode.unfocus(),
              onChanged: (value) {
                setState(() {});
                _onChanged(value);
              },
              onSubmitted: _onSubmitted,
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              key: const ValueKey('search-clear'),
              tooltip: '清空',
              onPressed: () {
                _debounce?.cancel();
                _controller.clear();
                _applyQuery('');
                _focusNode.requestFocus();
              },
              icon: const Icon(
                Symbols.close,
                size: 17,
                color: ExplorePalette.muted,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            ),
          const SizedBox(width: 6),
          if (desktop)
            FilledButton.icon(
              key: const ValueKey('universal-search-submit'),
              onPressed: () => _onSubmitted(_controller.text),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Symbols.arrow_forward, size: 16),
              label: const Text('搜索'),
              style: FilledButton.styleFrom(
                backgroundColor: ExplorePalette.brand,
                foregroundColor: const Color(0xFFF6FFF0),
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            IconButton(
              key: const ValueKey('universal-search-submit'),
              onPressed: () => _onSubmitted(_controller.text),
              tooltip: '搜索',
              icon: const Icon(Symbols.arrow_forward, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: ExplorePalette.brand,
                foregroundColor: const Color(0xFFD8F08F),
                minimumSize: const Size(44, 44),
                fixedSize: const Size(44, 44),
                shape: const CircleBorder(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(
    BuildContext context, {
    required bool desktop,
    required bool showFilter,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 32 : 16,
        desktop ? 16 : 8,
        desktop ? 32 : 16,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1198),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                key: const ValueKey('search-back-to-landing'),
                onTap: _clearToLanding,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.arrow_back,
                        size: 15,
                        color: ExplorePalette.ink2,
                      ),
                      SizedBox(width: 5),
                      Text(
                        '返回发现',
                        style: TextStyle(
                          color: ExplorePalette.ink2,
                          fontSize: 12.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFA8C65C),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'SEARCH RESULTS',
                    style: TextStyle(
                      color: ExplorePalette.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tagMode ? '标签 #$_query 的相关内容' : '“$_query”的搜索结果',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: desktop ? 28 : 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (showFilter)
                    ValueListenableBuilder<bool>(
                      valueListenable: _filtersVisible,
                      builder: (context, visible, _) => TextButton.icon(
                        onPressed: () => _filtersVisible.value = !visible,
                        icon: Icon(
                          visible
                              ? Symbols.filter_list_off
                              : Symbols.filter_list,
                          size: 16,
                        ),
                        label: Text(visible ? '隐藏筛选' : '筛选'),
                        style: TextButton.styleFrom(
                          foregroundColor: ExplorePalette.brand600,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _tagMode ? '按标签关键词匹配相关内容' : '按关键词匹配相关内容',
                style: const TextStyle(
                  color: ExplorePalette.muted,
                  fontSize: 12.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedScope = ref.watch(searchScopeProvider);
    final effectiveScope = _tagMode ? SearchScope.all : selectedScope;
    final desktop = MediaQuery.sizeOf(context).width >= 760;
    final statusTop = MediaQuery.paddingOf(context).top;

    ref.listen<String?>(searchQuerySeedProvider, (previous, next) {
      if (next == null || next.trim().isEmpty) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
        _applyQuery(next);
        ref.read(searchQuerySeedProvider.notifier).clear();
      });
    });

    ref.listen<int>(searchFocusRequestProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        var attempts = 0;
        void tryFocus() {
          if (!mounted || _focusNode.hasFocus) return;
          _focusNode.requestFocus();
          if (_focusNode.hasFocus) return;
          if (++attempts < 10 && _focusNode.context != null) {
            WidgetsBinding.instance.scheduleFrame();
            WidgetsBinding.instance.addPostFrameCallback((_) => tryFocus());
          }
        }

        tryFocus();
      });
    });

    final showFilter = _query.isNotEmpty && effectiveScope == SearchScope.info;
    final searchBar = _buildSearchBar(context, desktop: desktop);
    final header = _MobileSearchHeader(
      statusTop: statusTop,
      onBack: _handleHeaderBack,
    );
    final resultsHeader = _buildResultsHeader(
      context,
      desktop: desktop,
      showFilter: showFilter,
    );

    final Widget content;
    if (_query.isEmpty) {
      content = desktop
          ? _SearchLandingView(
              onSearch: _submitFromLanding,
              searchBar: searchBar,
              topPadding: 20,
            )
          : Column(
              children: [
                header,
                Expanded(
                  child: _SearchLandingView(
                    onSearch: _submitFromLanding,
                    searchBar: searchBar,
                    topPadding: 8,
                  ),
                ),
              ],
            );
    } else {
      content = Column(
        children: [
          if (desktop) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1198),
                  child: searchBar,
                ),
              ),
            ),
            resultsHeader,
            const SizedBox(height: 6),
          ] else ...[
            header,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: searchBar,
            ),
            resultsHeader,
            const SizedBox(height: 4),
          ],
          if (_tagMode)
            _TagSearchBanner(query: _query, onTag: _submitFromLanding)
          else ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: desktop ? 32 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1198),
                  child: _SearchScopeTabs(
                    scope: selectedScope,
                    onSelected: _selectScope,
                    query: _query,
                  ),
                ),
              ),
            ),
            _SuggestionRow(query: _query, onTag: _submitFromLanding),
          ],
          const SizedBox(height: 2),
          Expanded(
            child: _tagMode
                ? _TagResults(query: _query)
                : _buildResults(effectiveScope),
          ),
        ],
      );
    }

    return AppBackground(
      isRoot: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(top: false, child: content),
      ),
    );
  }
}

class _MobileSearchHeader extends StatelessWidget {
  const _MobileSearchHeader({required this.statusTop, required this.onBack});

  final double statusTop;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8, statusTop + 8, 16, 8),
      child: Row(
        children: [
          InkWell(
            key: const ValueKey('search-header-back'),
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Symbols.arrow_back,
                size: 21,
                color: ExplorePalette.ink,
              ),
            ),
          ),
          const SizedBox(width: 2),
          const Text(
            '搜索',
            style: TextStyle(
              color: ExplorePalette.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchScopeButton extends StatelessWidget {
  const _SearchScopeButton({
    required this.scope,
    required this.onSelected,
    this.compact = false,
  });

  final SearchScope scope;
  final ValueChanged<SearchScope> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 13.5,
      fontWeight: FontWeight.w700,
      color: ExplorePalette.ink,
    );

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
      builder: (context, controller, child) => InkWell(
        key: const ValueKey('universal-search-scope'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F4EC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Icon(scope.icon, size: 17, color: ExplorePalette.ink),
              Text(scope.label, style: labelStyle),
              const Icon(
                Symbols.expand_more,
                size: 16,
                color: ExplorePalette.muted,
              ),
            ],
          ),
        ),
      ),
      menuChildren: [
        for (final option in SearchScope.values)
          MenuItemButton(
            leadingIcon: Icon(option.icon, size: 20),
            trailingIcon: scope == option
                ? const Icon(Symbols.check, size: 18)
                : null,
            onPressed: () => onSelected(option),
            child: Text(option.label),
          ),
      ],
    );
  }
}

class _SearchScopeTabs extends ConsumerWidget {
  const _SearchScopeTabs({
    required this.scope,
    required this.onSelected,
    required this.query,
  });

  final SearchScope scope;
  final ValueChanged<SearchScope> onSelected;

  /// Non-empty query enables the per-scope hit counts from `/search/counts`.
  final String query;

  /// Server-countable hit count per scope; null scopes (account/info) keep
  /// plain labels — counts live behind dedicated endpoints.
  int? _countFor(SearchScope option, SearchCounts counts) => switch (option) {
    SearchScope.all => counts.all,
    SearchScope.board => counts.board,
    SearchScope.post => counts.byType('discussion'),
    SearchScope.article => counts.byType('article'),
    SearchScope.project => counts.project,
    SearchScope.column => counts.column,
    SearchScope.file => counts.libraryFile,
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = query.isEmpty
        ? null
        : ref.watch(searchCountsProvider(query)).value;
    return Container(
      height: 44,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ExplorePalette.line, width: 1),
        ),
      ),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            children: [
              for (final option in SearchScope.values)
                Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: InkWell(
                    key: ValueKey('search-scope-tab-${option.id}'),
                    onTap: () => onSelected(option),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: option == scope
                                ? ExplorePalette.brand600
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            option.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: option == scope
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: option == scope
                                  ? ExplorePalette.brand600
                                  : ExplorePalette.muted,
                            ),
                          ),
                          if (counts != null)
                            ...switch (_countFor(option, counts)) {
                              null => const <Widget>[],
                              final int value => <Widget>[
                                const SizedBox(width: 4),
                                Text(
                                  value > 999 ? '999+' : '$value',
                                  style: TextStyle(
                                    fontSize: 10.2,
                                    fontWeight: FontWeight.w700,
                                    color: option == scope
                                        ? ExplorePalette.brand600
                                        : ExplorePalette.faint,
                                  ),
                                ),
                              ],
                            },
                        ],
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

class _TagSearchBanner extends ConsumerWidget {
  const _TagSearchBanner({required this.query, required this.onTag});

  final String query;

  /// Tapping a related tag switches to that tag's search.
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(searchTagStatsProvider(query)).value;
    final related = stats?.relatedTags ?? const <SearchTagCount>[];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: ExplorePalette.limeSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x2286A340)),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ExplorePalette.brand600,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              '#',
              style: TextStyle(
                color: ExplorePalette.lime,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stats == null
                      ? '已按井号识别为标签搜索：#$query'
                      : '标签 #${stats.tag} · ${stats.contentCount} 条相关内容',
                  style: const TextStyle(
                    color: Color(0xFF526C29),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final item in related.take(6))
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => onTag('#${item.tag}'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1486A340),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '#${item.tag} ${item.count}',
                              style: const TextStyle(
                                color: Color(0xFF405527),
                                fontSize: 10.6,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Strict tag search results for `#tag` queries.
class _TagResults extends ConsumerWidget {
  const _TagResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tagSearchResultsProvider(query));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _ErrorState(
        message: '标签检索失败，请稍后重试',
        onRetry: () => ref.invalidate(tagSearchResultsProvider(query)),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return _EmptyResults(
            title: '没有带 #$query 标签的内容',
            description: '试试去掉井号用关键词搜索，或浏览相关标签。',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          itemCount: page.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: _kResultGap),
          itemBuilder: (context, index) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _ContentResultCard(hit: page.items[index]),
            ),
          ),
        );
      },
    );
  }
}

/// Type-ahead suggestions (content titles + tag candidates) shown under the
/// scope tabs while typing. Tapping a tag suggestion switches to tag search;
/// tapping a content suggestion opens the detail page.
class _SuggestionRow extends ConsumerWidget {
  const _SuggestionRow({required this.query, required this.onTag});

  final String query;
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (query.isEmpty) return const SizedBox.shrink();
    final async = ref.watch(searchSuggestionsProvider(query));
    final suggestions = async.value ?? const <SearchSuggestion>[];
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        MediaQuery.sizeOf(context).width >= 760 ? 32 : 16,
        6,
        MediaQuery.sizeOf(context).width >= 760 ? 32 : 16,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1198),
          child: Row(
            children: [
              const Icon(
                Symbols.tips_and_updates,
                size: 14,
                color: ExplorePalette.faint,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final suggestion in suggestions.take(8))
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            key: ValueKey('search-suggest-${suggestion.text}'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              if (suggestion.isTag) {
                                onTag('#${suggestion.text}');
                                return;
                              }
                              final id = suggestion.contentId;
                              if (id != null && id.isNotEmpty) {
                                context.router.push(ContentDetailRoute(id: id));
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: suggestion.isTag
                                    ? ExplorePalette.limeSoft
                                    : ExplorePalette.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: suggestion.isTag
                                      ? const Color(0x2286A340)
                                      : ExplorePalette.line,
                                ),
                              ),
                              child: Text(
                                suggestion.isTag
                                    ? '#${suggestion.text}'
                                    : '${suggestion.text} · ${_typeLabelForContent(suggestion.hint)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: suggestion.isTag
                                      ? const Color(0xFF405527)
                                      : ExplorePalette.ink2,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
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

// ---------------------------------------------------------------------------
// Landing view
// ---------------------------------------------------------------------------

class _RankingEntry {
  const _RankingEntry({
    required this.title,
    required this.subtitle,
    required this.query,
  });

  final String title;
  final String subtitle;
  final String query;
}

class _RankingBoardData {
  const _RankingBoardData({
    required this.title,
    required this.kicker,
    required this.summary,
    required this.footer,
    required this.updated,
    required this.entries,
    required this.colors,
    required this.accent,
  });

  final String title;
  final String kicker;
  final String summary;
  final String footer;
  final String updated;
  final List<_RankingEntry> entries;
  final List<Color> colors;
  final Color accent;
}

class _ActivePerson {
  const _ActivePerson({
    required this.name,
    required this.meta,
    required this.stat,
    required this.color,
  });

  final String name;
  final String meta;
  final String stat;
  final Color color;
}

class _SearchLandingView extends ConsumerStatefulWidget {
  const _SearchLandingView({
    required this.onSearch,
    required this.searchBar,
    required this.topPadding,
  });

  final ValueChanged<String> onSearch;
  final Widget searchBar;
  final double topPadding;

  @override
  ConsumerState<_SearchLandingView> createState() => _SearchLandingViewState();
}

class _SearchLandingViewState extends ConsumerState<_SearchLandingView> {
  static const _rankingBasePage = 3000;
  final PageController _rankingController = PageController(
    initialPage: _rankingBasePage,
  );
  int _rankingIndex = 0;

  @override
  void dispose() {
    _rankingController.dispose();
    super.dispose();
  }

  void _goToRanking(int index, {bool animate = true}) {
    final target = index.clamp(0, 2);
    final current = _rankingController.page?.round() ?? _rankingBasePage;
    var delta = (target - current % 3 + 3) % 3;
    if (delta == 2) delta = -1;
    final page = current + delta;
    if (animate) {
      _rankingController.animateToPage(
        page,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      _rankingController.jumpToPage(page);
    }
    setState(() => _rankingIndex = target);
  }

  @override
  Widget build(BuildContext context) {
    final hotAsync = ref.watch(searchHotTopicsProvider);
    final auxAsync = ref.watch(searchLandingAuxProvider);
    final featuredAsync = ref.watch(featuredColumnsProvider);
    final premiumAsync = ref.watch(premiumContentProvider);
    final peopleAsync = ref.watch(activePeopleProvider);
    final recsAsync = ref.watch(searchRecommendationsProvider);
    final history = ref.watch(searchHistoryProvider);
    final followedBoards =
        ref.watch(exploreFollowedBoardsProvider).value ??
        const <LkmFollowBoard>[];
    final hotItems = hotAsync.value ?? const <LkmContentItem>[];
    final aux = auxAsync.value;

    // 榜单一律服务端口径；端点失败（safeFetch 空列表）时回落本地推导，避免空窗。
    final featuredHits = featuredAsync.value ?? const <SearchHit>[];
    final premiumHits = premiumAsync.value ?? const <SearchHit>[];
    final recItems = recsAsync.value ?? const <SearchHit>[];
    final columns = featuredHits.isNotEmpty
        ? featuredHits
        : (aux?.columns ?? const <ColumnSummary>[])
              .map(_columnSummaryToHit)
              .toList();

    final rankings = <_RankingBoardData>[
      _RankingBoardData(
        title: '本周热议',
        kicker: 'TRENDING NOW',
        summary: '大家这一周都在聊什么',
        footer: '本周 10 条热榜 · 来自社区讨论',
        updated: '根据互动热度排序',
        entries: hotItems
            .take(10)
            .map(
              (item) => _RankingEntry(
                title: item.title,
                subtitle:
                    '${_typeLabelForContent(item.contentType)} · ${item.likeCount} 赞 · ${item.commentCount} 条讨论',
                query: item.title,
              ),
            )
            .toList(growable: false),
        colors: const [Color(0xFFFBF3E8), Color(0xFFF4E4D4)],
        accent: const Color(0xFFAD512F),
      ),
      _RankingBoardData(
        title: '优秀专栏',
        kicker: "EDITOR'S PICKS",
        summary: '被认真写下，也被认真阅读',
        footer: '${columns.length.clamp(0, 10)} 个精选专栏',
        updated: '按订阅与更新展示',
        entries: columns
            .take(10)
            .map(
              (column) => _RankingEntry(
                title: column.title,
                subtitle:
                    '${column.authorName.isEmpty ? '专栏作者' : column.authorName} · ${column.articleCount ?? 0} 篇 · ${column.followerCount ?? 0} 订阅',
                query: column.title,
              ),
            )
            .toList(growable: false),
        colors: const [Color(0xFFF2EEF9), Color(0xFFE9E1F4)],
        accent: const Color(0xFF5C448E),
      ),
      _RankingBoardData(
        title: '精品榜',
        kicker: 'BEST OF LKM',
        summary: '值得花时间慢慢读的好内容',
        footer: '编辑精选 · 优质长内容',
        updated: '按点赞与阅读综合排序',
        entries: premiumHits
            .map(
              (hit) => _RankingEntry(
                title: hit.title,
                subtitle:
                    '${_typeLabelForContent(hit.contentType)} · ${hit.likeCount} 赞 · ${hit.viewCount} 阅读',
                query: hit.title,
              ),
            )
            .toList(growable: false),
        colors: const [Color(0xFFEDF4E7), Color(0xFFE3EEDA)],
        accent: const Color(0xFF2C6A4C),
      ),
    ];

    final interest = _interestTerms(
      recItems.isNotEmpty
          ? recItems.map((hit) => (title: hit.title, tags: hit.tags))
          : hotItems.map((item) => (title: item.title, tags: item.tags)),
      followedBoards,
    );
    final serverPeople = peopleAsync.value ?? const <SearchActivePerson>[];
    final people = serverPeople.isEmpty
        ? _activePeople(hotItems)
        : _serverPeople(serverPeople);
    final isDesktop = MediaQuery.sizeOf(context).width >= 980;
    final horizontal = isDesktop ? 32.0 : 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            widget.topPadding,
            horizontal,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1198),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SearchHero(),
                  SizedBox(height: isDesktop ? 16 : 14),
                  widget.searchBar,
                  SizedBox(height: isDesktop ? 20 : 16),
                  _HistoryRow(
                    history: history,
                    onSearch: widget.onSearch,
                    onRemove: (value) =>
                        ref.read(searchHistoryProvider.notifier).remove(value),
                    onClear: () =>
                        ref.read(searchHistoryProvider.notifier).clear(),
                  ),
                  const SizedBox(height: 10),
                  _InterestRecommendations(
                    terms: interest,
                    desktop: isDesktop,
                    onSearch: widget.onSearch,
                  ),
                  SizedBox(height: isDesktop ? 22 : 22),
                  if (isDesktop)
                    SizedBox(
                      height: 500,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _RankingBoard(
                              rankings: rankings,
                              index: _rankingIndex,
                              controller: _rankingController,
                              desktop: true,
                              loading:
                                  hotAsync.isLoading ||
                                  featuredAsync.isLoading ||
                                  premiumAsync.isLoading,
                              onSelectRanking: (index) => _goToRanking(index),
                              onPageChanged: (page) =>
                                  setState(() => _rankingIndex = page % 3),
                              onSearch: widget.onSearch,
                            ),
                          ),
                          const SizedBox(width: 20),
                          SizedBox(
                            width: 322,
                            child: _ActivePeoplePanel(people: people),
                          ),
                        ],
                      ),
                    )
                  else
                    _RankingBoard(
                      rankings: rankings,
                      index: _rankingIndex,
                      controller: _rankingController,
                      desktop: false,
                      loading:
                          hotAsync.isLoading ||
                          featuredAsync.isLoading ||
                          premiumAsync.isLoading,
                      onSelectRanking: (index) => _goToRanking(index),
                      onPageChanged: (page) =>
                          setState(() => _rankingIndex = page % 3),
                      onSearch: widget.onSearch,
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

/// Maps a `ColumnSummary` (directory list fallback) into a directory `SearchHit`
/// so the 优秀专栏 ranking has one entry shape.
SearchHit _columnSummaryToHit(ColumnSummary column) => SearchHit(
  id: column.id,
  contentType: 'column',
  title: column.title,
  excerpt: column.description,
  authorName: column.authorName,
  likeCount: column.likeCount,
  commentCount: 0,
  viewCount: 0,
  createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  description: column.description,
  tags: column.tags,
  articleCount: column.articleCount,
  followerCount: column.followerCount,
);

/// Maps server-side active people into the panel row shape.
List<_ActivePerson> _serverPeople(List<SearchActivePerson> people) {
  const colors = [
    Color(0xFF2E7C60),
    Color(0xFFB9713D),
    Color(0xFF5A6FAE),
    Color(0xFF7861A8),
    Color(0xFF3A8F87),
  ];
  return [
    for (var i = 0; i < people.length && i < 5; i++)
      _ActivePerson(
        name: people[i].name,
        meta: '社区创作者',
        stat: '${people[i].contentCount} 条内容',
        color: colors[i % colors.length],
      ),
  ];
}

List<String> _interestTerms(
  Iterable<({String title, List<String> tags})> items,
  List<LkmFollowBoard> followedBoards,
) {
  final result = <String>[];
  void add(String value) {
    final cleaned = value.trim().replaceFirst(RegExp(r'^#+'), '').trim();
    if (cleaned.isEmpty || result.contains(cleaned)) return;
    result.add(cleaned);
  }

  for (final board in followedBoards) {
    add(board.title);
  }
  for (final item in items) {
    add(item.title);
    for (final tag in item.tags) {
      add(tag);
    }
    if (result.length >= 6) break;
  }
  for (final fallback in const [
    'AI 智能体',
    '线性代数 期末',
    '独立开发',
    '考研英语经验',
    '论文阅读方法',
    '大学通识课',
  ]) {
    add(fallback);
  }
  return result.take(6).toList(growable: false);
}

List<_ActivePerson> _activePeople(List<LkmContentItem> items) {
  final scores = <String, int>{};
  final counts = <String, int>{};
  final fields = <String, String>{};
  const colors = [
    Color(0xFF2E7C60),
    Color(0xFFB9713D),
    Color(0xFF5A6FAE),
    Color(0xFF7861A8),
    Color(0xFF3A8F87),
  ];
  for (final item in items) {
    final name = item.authorName.trim();
    if (name.isEmpty) continue;
    scores[name] =
        (scores[name] ?? 0) + item.likeCount * 2 + item.commentCount * 3;
    counts[name] = (counts[name] ?? 0) + 1;
    fields.putIfAbsent(name, () => _typeLabelForContent(item.contentType));
  }
  final sorted = scores.keys.toList()
    ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
  return [
    for (var i = 0; i < sorted.length && i < 5; i++)
      _ActivePerson(
        name: sorted[i],
        meta: '${fields[sorted[i]] ?? '内容'} · 社区创作者',
        stat: '${counts[sorted[i]]} 条内容',
        color: colors[i % colors.length],
      ),
  ];
}

class _SearchHero extends StatelessWidget {
  const _SearchHero();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Color(0xFFA8C65C),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'SEARCH · 发现',
              style: TextStyle(
                color: ExplorePalette.muted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: '搜索，也是一次'),
              TextSpan(
                text: '发现',
                style: const TextStyle(
                  backgroundColor: ExplorePalette.lime,
                  color: ExplorePalette.ink,
                ),
              ),
              const TextSpan(text: '。'),
            ],
          ),
          style: TextStyle(
            color: ExplorePalette.ink,
            fontSize: compact ? 28 : 38,
            fontWeight: FontWeight.w800,
            letterSpacing: compact ? -1 : -1.3,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          '一个关键词，搜遍板块、帖子、文章、项目、专栏与更多内容；还没想好，就从榜单开始。',
          style: TextStyle(
            color: ExplorePalette.text,
            fontSize: 13.5,
            height: 1.65,
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.history,
    required this.onSearch,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> history;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Symbols.history, size: 15, color: ExplorePalette.muted),
              SizedBox(width: 5),
              Text(
                '搜索历史',
                style: TextStyle(
                  color: ExplorePalette.ink2,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: history.isEmpty
              ? const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    '暂无搜索记录',
                    style: TextStyle(
                      color: ExplorePalette.faint,
                      fontSize: 11.5,
                    ),
                  ),
                )
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final item in history)
                      _HistoryChip(
                        label: item,
                        onTap: () => onSearch(item),
                        onRemove: () => onRemove(item),
                      ),
                  ],
                ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: history.isEmpty ? null : onClear,
          style: TextButton.styleFrom(
            foregroundColor: ExplorePalette.coral,
            disabledForegroundColor: ExplorePalette.faint,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Symbols.delete_outline, size: 14),
          label: const Text('清空', style: TextStyle(fontSize: 11)),
        ),
      ],
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: ExplorePalette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ExplorePalette.lineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 11, right: 2),
              child: Text(
                label,
                style: const TextStyle(
                  color: ExplorePalette.ink2,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onRemove,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Symbols.close, size: 12, color: ExplorePalette.faint),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestRecommendations extends StatelessWidget {
  const _InterestRecommendations({
    required this.terms,
    required this.desktop,
    required this.onSearch,
  });

  final List<String> terms;
  final bool desktop;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Symbols.auto_awesome, size: 15, color: Color(0xFF77932F)),
                SizedBox(width: 5),
                Text(
                  '兴趣推荐',
                  style: TextStyle(
                    color: ExplorePalette.ink2,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < terms.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onSearch(terms[i]),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 30),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: i == 0
                            ? ExplorePalette.limeSoft
                            : ExplorePalette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: i == 0
                              ? const Color(0x2E86A340)
                              : ExplorePalette.line,
                        ),
                      ),
                      child: Text(
                        terms[i],
                        style: TextStyle(
                          color: i == 0
                              ? const Color(0xFF405527)
                              : ExplorePalette.ink2,
                          fontSize: 11.8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '根据你的关注与阅读偏好生成',
              style: TextStyle(color: ExplorePalette.faint, fontSize: 10.3),
            ),
          ),
        ],
      );
    }

    // Phones use a plain two-column list with no chip surfaces.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Symbols.auto_awesome, size: 15, color: Color(0xFF77932F)),
            SizedBox(width: 5),
            Text(
              '兴趣推荐',
              style: TextStyle(
                color: ExplorePalette.ink2,
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < terms.length; i += 2)
          Row(
            children: [
              Expanded(
                child: _PlainInterestButton(
                  label: terms[i],
                  onTap: () => onSearch(terms[i]),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: i + 1 < terms.length
                    ? _PlainInterestButton(
                        label: terms[i + 1],
                        onTap: () => onSearch(terms[i + 1]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}

class _PlainInterestButton extends StatelessWidget {
  const _PlainInterestButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 36,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ExplorePalette.ink,
              fontSize: 12.8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _RankingBoard extends StatelessWidget {
  const _RankingBoard({
    required this.rankings,
    required this.index,
    required this.controller,
    required this.desktop,
    required this.loading,
    required this.onSelectRanking,
    required this.onPageChanged,
    required this.onSearch,
  });

  final List<_RankingBoardData> rankings;
  final int index;
  final PageController controller;
  final bool desktop;
  final bool loading;
  final ValueChanged<int> onSelectRanking;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final header = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CURATED FOR YOU',
                style: TextStyle(
                  color: ExplorePalette.muted,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '发现榜单',
                style: TextStyle(
                  color: ExplorePalette.ink,
                  fontSize: desktop ? 20 : 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${(index + 1).toString().padLeft(2, '0')} / 03',
          style: const TextStyle(
            color: ExplorePalette.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 7),
        _RoundArrowButton(
          icon: Symbols.chevron_left,
          onPressed: () => onSelectRanking((index - 1 + 3) % 3),
        ),
        const SizedBox(width: 7),
        _RoundArrowButton(
          icon: Symbols.chevron_right,
          onPressed: () => onSelectRanking((index + 1) % 3),
        ),
      ],
    );

    final tabs = desktop
        ? Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE7EBE2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < rankings.length; i++)
                    InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => onSelectRanking(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        height: 32,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: i == index
                              ? ExplorePalette.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: i == index
                              ? const [
                                  BoxShadow(
                                    color: Color(0x1414231C),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          switch (i) {
                            0 => '本周热议',
                            1 => '优秀专栏',
                            _ => '精品榜',
                          },
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: i == index
                                ? ExplorePalette.ink
                                : ExplorePalette.muted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
        : const SizedBox.shrink();

    final pages = SizedBox(
      height: desktop ? null : 706,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
        ),
        child: PageView.builder(
          controller: controller,
          physics: desktop
              ? const NeverScrollableScrollPhysics()
              : const PageScrollPhysics(),
          onPageChanged: onPageChanged,
          itemBuilder: (context, page) {
            final data = rankings[page % rankings.length];
            return Padding(
              padding: EdgeInsets.only(top: 10, bottom: desktop ? 0 : 4),
              child: _RankingCard(
                data: data,
                desktop: desktop,
                loading: loading && data.entries.isEmpty,
                onSearch: onSearch,
              ),
            );
          },
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        tabs,
        if (desktop) Expanded(child: pages) else pages,
        if (!desktop)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < rankings.length; i++)
                      GestureDetector(
                        onTap: () => onSelectRanking(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: i == index ? 20 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == index
                                ? ExplorePalette.brand600
                                : const Color(0xFFC7D0C8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Symbols.chevron_left,
                      size: 13,
                      color: ExplorePalette.faint,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '左右滑动，切换榜单',
                      style: TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 10.2,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Symbols.chevron_right,
                      size: 13,
                      color: ExplorePalette.faint,
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RoundArrowButton extends StatelessWidget {
  const _RoundArrowButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onPressed,
      child: Ink(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: ExplorePalette.surface,
          shape: BoxShape.circle,
          border: Border.all(color: ExplorePalette.line),
        ),
        child: Icon(icon, size: 17, color: ExplorePalette.ink2),
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({
    required this.data,
    required this.desktop,
    required this.loading,
    required this.onSearch,
  });

  final _RankingBoardData data;
  final bool desktop;
  final bool loading;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.take(10).toList(growable: false);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: data.colors,
        ),
        border: const Border.fromBorderSide(
          BorderSide(color: Color(0x0B14231C)),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: desktop ? 22 : 24,
            right: 14,
            child: Text(
              (data.kicker == 'TRENDING NOW'
                  ? '01'
                  : data.kicker == "EDITOR'S PICKS"
                  ? '02'
                  : '03'),
              style: TextStyle(
                color: data.accent.withValues(alpha: 0.11),
                fontSize: desktop ? 112 : 88,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
                letterSpacing: -8,
                height: 0.82,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? 22 : 18,
              desktop ? 20 : 18,
              desktop ? 22 : 18,
              desktop ? 15 : 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.kicker,
                  style: TextStyle(
                    color: data.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  data.title,
                  style: TextStyle(
                    color: ExplorePalette.ink,
                    fontSize: desktop ? 28 : 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.summary,
                  style: const TextStyle(
                    color: Color(0xB834453C),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Expanded(
                  child: loading
                      ? const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : entries.isEmpty
                      ? const Center(
                          child: Text(
                            '暂时没有可展示的内容',
                            style: TextStyle(
                              color: ExplorePalette.muted,
                              fontSize: 12,
                            ),
                          ),
                        )
                      : desktop
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var row = 0; row < 5; row++)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: row * 2 < entries.length
                                        ? _row(
                                            entries[row * 2],
                                            row * 2,
                                            data.accent,
                                            true,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: row * 2 + 1 < entries.length
                                        ? _row(
                                            entries[row * 2 + 1],
                                            row * 2 + 1,
                                            data.accent,
                                            true,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < entries.length; i++)
                              _row(entries[i], i, data.accent, false),
                          ],
                        ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Symbols.auto_awesome, size: 13, color: data.accent),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        data.footer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0x9934453C),
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    Text(
                      data.updated,
                      style: TextStyle(
                        color: data.accent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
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

  Widget _row(_RankingEntry entry, int index, Color accent, bool desktop) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => onSearch(entry.query),
      child: Container(
        height: desktop ? 44 : 53,
        padding: EdgeInsets.symmetric(horizontal: desktop ? 4 : 2),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: ExplorePalette.lineSoft.withValues(
                alpha: desktop && index < 2 ? 0 : 1,
              ),
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: desktop ? 30 : 32,
              child: Text(
                (index + 1).toString().padLeft(2, '0'),
                style: TextStyle(
                  color: accent,
                  fontSize: desktop ? 20 : 20,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ExplorePalette.ink,
                      fontSize: desktop ? 13 : 12.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    entry.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0x9934453C),
                      fontSize: 10.3,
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
}

class _ActivePeoplePanel extends StatelessWidget {
  const _ActivePeoplePanel({required this.people});

  final List<_ActivePerson> people;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        color: ExplorePalette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ExplorePalette.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D162E23),
            blurRadius: 44,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '活跃人员',
            style: TextStyle(
              color: ExplorePalette.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            '本周在社区里持续分享的人',
            style: TextStyle(color: ExplorePalette.muted, fontSize: 11.2),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: people.isEmpty
                ? const Center(
                    child: Text(
                      '暂无活跃成员数据',
                      style: TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 11.5,
                      ),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (var i = 0; i < people.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: i == people.length - 1
                                    ? Colors.transparent
                                    : ExplorePalette.lineSoft,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: people[i].color,
                                child: Text(
                                  people[i].name.characters.first,
                                  style: const TextStyle(
                                    color: Color(0xFFFFFDF5),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      people[i].name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ExplorePalette.ink,
                                        fontSize: 13.2,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      people[i].meta,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ExplorePalette.muted,
                                        fontSize: 10.7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                people[i].stat,
                                style: const TextStyle(
                                  color: ExplorePalette.faint,
                                  fontSize: 10.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          const Row(
            children: [
              Icon(
                Symbols.auto_awesome,
                size: 13,
                color: ExplorePalette.brand600,
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  '根据社区内容作者活跃情况展示',
                  style: TextStyle(color: ExplorePalette.faint, fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Results
// ---------------------------------------------------------------------------

class _ContentResults extends ConsumerWidget {
  const _ContentResults({required this.query, required this.scope});

  final String query;
  final SearchScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      searchContentResultsProvider((query: query, scope: scope)),
    );
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorState(
        message: '搜索失败，请稍后重试',
        onRetry: () => ref.invalidate(
          searchContentResultsProvider((query: query, scope: scope)),
        ),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return const _EmptyResults(
            title: '没有找到相关内容',
            description: '换一个关键词，或者调整搜索范围试试。',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          itemCount: page.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: _kResultGap),
          itemBuilder: (context, index) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _ContentResultCard(hit: page.items[index]),
            ),
          ),
        );
      },
    );
  }
}

class _ContentResultCard extends StatelessWidget {
  const _ContentResultCard({required this.hit});

  final SearchHit hit;

  @override
  Widget build(BuildContext context) {
    final isFile = hit.contentType == 'library_file';
    final label = _typeLabelForContent(hit.contentType);
    final accent = _colorForContentType(hit.contentType);
    final meta = [
      if (hit.authorName.isNotEmpty) hit.authorName,
      if (hit.excerpt.isNotEmpty) hit.excerpt,
    ].join(' · ');

    return Material(
      color: ExplorePalette.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => context.router.push(
          isFile ? FileDetailRoute(id: hit.id) : ContentDetailRoute(id: hit.id),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconForContentType(hit.contentType),
                          size: 12,
                          color: accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          label,
                          style: TextStyle(
                            color: accent,
                            fontSize: 10.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (hit.viewCount > 0) ...[
                    const Icon(
                      Symbols.visibility,
                      size: 13,
                      color: ExplorePalette.faint,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${hit.viewCount}',
                      style: const TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 10.6,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (hit.likeCount > 0) ...[
                    const Icon(
                      Symbols.favorite,
                      size: 13,
                      color: ExplorePalette.faint,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${hit.likeCount}',
                      style: const TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 10.6,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                hit.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ExplorePalette.ink,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExplorePalette.text,
                    fontSize: 12.4,
                    height: 1.65,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DirectoryResults extends ConsumerWidget {
  const _DirectoryResults({required this.query, required this.scope});

  final String query;
  final SearchScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 板块/项目/专栏走统一 /search 的服务端检索（全库范围），
    // 不再对列表第一页做本地字符串过滤。
    final async = ref.watch(
      searchContentResultsProvider((query: query, scope: scope)),
    );
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _ErrorState(
        message: '加载失败，请稍后重试',
        onRetry: () => ref.invalidate(
          searchContentResultsProvider((query: query, scope: scope)),
        ),
      ),
      data: (page) {
        final results = [
          for (final hit in page.items) _directoryResult(context, hit),
        ];
        if (results.isEmpty) {
          return _EmptyResults(
            title: '没有找到相关${scope.label}',
            description: '换个关键词，或到${scope.label}列表页浏览。',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: _kResultGap),
          itemBuilder: (context, index) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _DirectoryResultCard(result: results[index]),
            ),
          ),
        );
      },
    );
  }

  _DirectoryResult _directoryResult(BuildContext context, SearchHit hit) {
    switch (scope) {
      case SearchScope.board:
        return _DirectoryResult(
          title: hit.title,
          subtitle: hit.description.isNotEmpty ? hit.description : '进入板块查看讨论',
          icon: Symbols.grid_view,
          color: const Color(0xFF2C6B60),
          onTap: () => context.router.push(
            BoardDetailRoute(id: hit.id, title: hit.title),
          ),
        );
      case SearchScope.project:
        final subtitle = hit.excerpt.isNotEmpty ? hit.excerpt : hit.description;
        return _DirectoryResult(
          title: hit.title,
          subtitle: subtitle.isNotEmpty ? subtitle : '查看项目详情',
          icon: Symbols.rocket_launch,
          color: const Color(0xFFA35D30),
          trailing: hit.progress != null ? '${hit.progress}%' : null,
          onTap: () => context.router.push(ProjectDetailRoute(id: hit.id)),
        );
      default:
        final author = hit.authorName.isEmpty ? '专栏作者' : hit.authorName;
        return _DirectoryResult(
          title: hit.title,
          subtitle: hit.description.isNotEmpty
              ? '$author · ${hit.description}'
              : author,
          icon: Symbols.menu_book,
          color: const Color(0xFF5C448E),
          trailing: hit.followerCount != null
              ? '${hit.followerCount} 订阅'
              : null,
          onTap: () => context.router.push(
            ColumnDetailRoute(id: hit.id, title: hit.title),
          ),
        );
    }
  }
}

class _DirectoryResult {
  const _DirectoryResult({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? trailing;
}

class _DirectoryResultCard extends StatelessWidget {
  const _DirectoryResultCard({required this.result});

  final _DirectoryResult result;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ExplorePalette.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: result.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: result.color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(result.icon, size: 20, color: result.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      result.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.text,
                        fontSize: 12.2,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              if (result.trailing != null) ...[
                const SizedBox(width: 10),
                Text(
                  result.trailing!,
                  style: const TextStyle(
                    color: ExplorePalette.muted,
                    fontSize: 10.8,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountResults extends ConsumerWidget {
  const _AccountResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(searchAccountResultsProvider(query));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _ErrorState(
        message: '搜索账号失败，请稍后重试',
        onRetry: () => ref.invalidate(searchAccountResultsProvider(query)),
      ),
      data: (data) {
        final rows = <_AccountResult>[
          for (final account in data.accounts)
            _AccountResult(
              title: account.nick.isNotEmpty ? account.nick : account.name,
              subtitle: account.profile.bio,
              avatarText: _initial(
                account.nick.isNotEmpty ? account.nick : account.name,
              ),
              color: const Color(0xFF2E7C60),
              onTap: () =>
                  context.router.push(AccountProfileRoute(name: account.name)),
            ),
          for (final publisher in data.publishers)
            _AccountResult(
              title: publisher.nick.isNotEmpty
                  ? publisher.nick
                  : publisher.name,
              subtitle: publisher.bio,
              avatarText: _initial(
                publisher.nick.isNotEmpty ? publisher.nick : publisher.name,
              ),
              color: const Color(0xFF5A6FAE),
              onTap: () => openPublisherProfile(context, publisher),
            ),
        ];
        if (rows.isEmpty) {
          return const _EmptyResults(
            title: '没有找到相关账号',
            description: '换一个关键词，或者切换回其他搜索范围。',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: _kResultGap),
          itemBuilder: (context, index) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _AccountResultCard(result: rows[index]),
            ),
          ),
        );
      },
    );
  }
}

class _AccountResult {
  const _AccountResult({
    required this.title,
    required this.subtitle,
    required this.avatarText,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String avatarText;
  final Color color;
  final VoidCallback onTap;
}

class _AccountResultCard extends StatelessWidget {
  const _AccountResultCard({required this.result});

  final _AccountResult result;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ExplorePalette.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: result.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: result.color,
                child: Text(
                  result.avatarText,
                  style: const TextStyle(
                    color: Color(0xFFFFFDF5),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (result.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        result.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ExplorePalette.muted,
                          fontSize: 11.6,
                          height: 1.5,
                        ),
                      ),
                    ],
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

class _InfoResults extends StatefulWidget {
  const _InfoResults({required this.query, required this.filtersVisible});

  final String query;
  final ValueNotifier<bool> filtersVisible;

  @override
  State<_InfoResults> createState() => _InfoResultsState();
}

class _InfoResultsState extends State<_InfoResults> {
  late final ValueNotifier<String> _query;

  @override
  void initState() {
    super.initState();
    _query = ValueNotifier(widget.query);
  }

  @override
  void didUpdateWidget(covariant _InfoResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query) _query.value = widget.query;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ChatMessageSearchView(
        searchQuery: _query,
        filtersVisible: widget.filtersVisible,
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Symbols.search_off,
              size: 38,
              color: ExplorePalette.faint,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: ExplorePalette.ink2,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ExplorePalette.muted,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.cloud_off, size: 36, color: ExplorePalette.faint),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(color: ExplorePalette.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: onRetry, child: const Text('重新加载')),
        ],
      ),
    );
  }
}

String _initial(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed.characters.first;
}

String _typeLabelForContent(String contentType) => switch (contentType) {
  'discussion' => '帖子',
  'article' => '文章',
  'column_post' => '专栏',
  'blog_post' => '文章',
  'qa' => '问答',
  'library_file' => '文件',
  _ => '内容',
};

Color _colorForContentType(String contentType) => switch (contentType) {
  'discussion' => const Color(0xFF5E7928),
  'article' || 'blog_post' || 'qa' => const Color(0xFF256D5A),
  'column_post' => ExplorePalette.violet,
  'library_file' => const Color(0xFF4670A8),
  _ => ExplorePalette.brand600,
};

IconData _iconForContentType(String contentType) => switch (contentType) {
  'discussion' => Symbols.forum,
  'article' || 'qa' => Symbols.article,
  'column_post' => Symbols.menu_book,
  'library_file' => Symbols.folder_open,
  _ => Symbols.article,
};
