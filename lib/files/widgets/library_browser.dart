import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../data/categories.dart';
import '../utils/file_presentation.dart';
import '../models/library_query.dart';

/// Library interaction surface, independent of routing and session bootstrap.
class LibraryBrowser extends HookWidget {
  const LibraryBrowser({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.files,
    required this.onOpen,
    required this.onRefresh,
    this.onUpload,
    this.uploading = false,
  });

  final LibraryQuery query;
  final ValueChanged<LibraryQuery> onQueryChanged;
  final AsyncValue<ApiPage<LkmFile>> files;
  final ValueChanged<LkmFile> onOpen;
  final Future<void> Function() onRefresh;
  final VoidCallback? onUpload;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final search = useTextEditingController(text: query.keyword);
    final draft = useState(query.keyword);
    final grid = useState(false);
    // A query reset also clears the text field and any pending debounce.
    useEffect(() {
      if (search.text.trim() != query.keyword) {
        search.text = query.keyword;
      }
      draft.value = query.keyword;
      return null;
    }, [query.keyword]);
    useEffect(() {
      if (draft.value.trim() == query.keyword) return null;
      final timer = Timer(const Duration(milliseconds: 400), () {
        onQueryChanged(query.copyWith(keyword: draft.value));
      });
      return timer.cancel;
    }, [draft.value, query]);

    final result = files.asData?.value;
    final ready = result != null && !files.isLoading;
    final ancestors = <String>[];
    var current = query.category;
    while (current.isNotEmpty) {
      ancestors.insert(0, current);
      final matches = fileCategories.where((c) => c.id == current);
      current = matches.isEmpty ? '' : matches.first.parent ?? '';
    }
    final children = fileCategories.where(
      (c) => (c.parent ?? '') == query.category,
    );
    final scroll = useScrollController();
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(0);
      });
      return null;
    }, [query]);

    void resetFilters() {
      search.clear();
      draft.value = '';
      onQueryChanged(LibraryQuery(sort: query.sort));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final gutter = wide ? SolSpace.pageWide : SolSpace.lg;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  SolSpace.xl,
                  gutter,
                  SolSpace.lg,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(SolSpace.md),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: SolRadius.cardRadius,
                            ),
                            child: Icon(
                              Symbols.folder_open,
                              color: colors.onPrimaryContainer,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: SolSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'library.title'.tr(),
                                  style: theme.textTheme.headlineSmall,
                                ),
                                Text(
                                  'libraryUi.subtitle'.tr(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (wide) ...[
                            const SizedBox(width: SolSpace.lg),
                            FilledButton.icon(
                              onPressed: uploading ? null : onUpload,
                              icon: const Icon(Symbols.upload_file),
                              label: Text('libraryMore.upload'.tr()),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: SolSpace.xl),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(SolSpace.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: search,
                                maxLength: 200,
                                decoration: InputDecoration(
                                  hintText: 'libraryUi.searchHint'.tr(),
                                  counterText: '',
                                  prefixIcon: const Icon(Symbols.search),
                                  suffixIcon: draft.value.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'libraryUpload.clearSearch'
                                              .tr(),
                                          icon: const Icon(Symbols.close),
                                          onPressed: () {
                                            search.clear();
                                            draft.value = '';
                                            onQueryChanged(
                                              query.copyWith(keyword: ''),
                                            );
                                          },
                                        ),
                                ),
                                onChanged: (value) => draft.value = value,
                                onSubmitted: (value) => onQueryChanged(
                                  query.copyWith(keyword: value),
                                ),
                              ),
                              const SizedBox(height: SolSpace.md),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final (status, label) in [
                                      ('', 'library.filterAll'),
                                      ('approved', 'library.filterApproved'),
                                      ('pending', 'library.filterPending'),
                                      (
                                        'rejected',
                                        'libraryUpload.status.rejected',
                                      ),
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: SolSpace.sm,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(label.tr()),
                                          selected: query.status == status,
                                          onSelected: (_) => onQueryChanged(
                                            query.copyWith(status: status),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: SolSpace.md),
                              Wrap(
                                spacing: SolSpace.md,
                                runSpacing: SolSpace.md,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  SizedBox(
                                    width: wide ? 180 : 145,
                                    child: DropdownButtonFormField<String>(
                                      key: ValueKey('mime-${query.mime}'),
                                      initialValue: query.mime,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        labelText: 'libraryUi.type'.tr(),
                                      ),
                                      items: [
                                        for (final (value, label) in [
                                          ('', 'allTypes'),
                                          ('image/', 'images'),
                                          ('application/pdf', 'pdf'),
                                          ('text/', 'text'),
                                          ('audio/', 'audio'),
                                          ('video/', 'video'),
                                        ])
                                          DropdownMenuItem(
                                            value: value,
                                            child: Text(
                                              'libraryMore.$label'.tr(),
                                            ),
                                          ),
                                      ],
                                      onChanged: (value) => onQueryChanged(
                                        query.copyWith(mime: value),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: wide ? 180 : 145,
                                    child: DropdownButtonFormField<String>(
                                      key: ValueKey('sort-${query.sort}'),
                                      initialValue: query.sort,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        labelText: 'libraryUi.sort'.tr(),
                                      ),
                                      items: [
                                        for (final (value, label) in [
                                          ('newest', 'library.sortNewest'),
                                          (
                                            'downloads',
                                            'library.sortDownloads',
                                          ),
                                        ])
                                          DropdownMenuItem(
                                            value: value,
                                            child: Text(label.tr()),
                                          ),
                                      ],
                                      onChanged: (value) => onQueryChanged(
                                        query.copyWith(sort: value),
                                      ),
                                    ),
                                  ),
                                  if (query.isFiltered)
                                    TextButton.icon(
                                      onPressed: resetFilters,
                                      icon: const Icon(Symbols.filter_alt_off),
                                      label: Text('libraryUi.reset'.tr()),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: SolSpace.lg),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: SolSpace.xs,
                        runSpacing: SolSpace.xs,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                onQueryChanged(query.copyWith(category: '')),
                            icon: const Icon(Symbols.home, size: 18),
                            label: Text('libraryUi.allCategories'.tr()),
                          ),
                          for (final id in ancestors) ...[
                            Icon(
                              Symbols.chevron_right,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                            TextButton(
                              onPressed: () =>
                                  onQueryChanged(query.copyWith(category: id)),
                              child: Text(libraryCategoryLabel(id)),
                            ),
                          ],
                        ],
                      ),
                      if (children.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: SolSpace.sm),
                          child: Wrap(
                            spacing: SolSpace.sm,
                            runSpacing: SolSpace.sm,
                            children: [
                              for (final child in children)
                                ActionChip(
                                  avatar: const Icon(Symbols.folder, size: 18),
                                  label: Text(libraryCategoryLabel(child.id)),
                                  onPressed: () => onQueryChanged(
                                    query.copyWith(category: child.id),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: SolSpace.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ready
                                  ? 'libraryUi.results'.tr(
                                      args: ['${result.total}'],
                                    )
                                  : 'libraryUi.files'.tr(),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'libraryUi.refresh'.tr(),
                            onPressed: files.isLoading ? null : onRefresh,
                            icon: const Icon(Symbols.refresh),
                          ),
                          SegmentedButton<bool>(
                            segments: [
                              ButtonSegment(
                                value: false,
                                icon: const Icon(Symbols.view_list),
                                tooltip: 'libraryUi.list'.tr(),
                              ),
                              ButtonSegment(
                                value: true,
                                icon: const Icon(Symbols.grid_view),
                                tooltip: 'libraryUi.grid'.tr(),
                              ),
                            ],
                            selected: {grid.value},
                            showSelectedIcon: false,
                            onSelectionChanged: (value) =>
                                grid.value = value.first,
                          ),
                        ],
                      ),
                      if (onUpload == null)
                        Padding(
                          padding: const EdgeInsets.only(top: SolSpace.sm),
                          child: Text(
                            'libraryUi.signInHint'.tr(),
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      if (!wide) ...[
                        const SizedBox(height: SolSpace.md),
                        FilledButton.icon(
                          onPressed: uploading ? null : onUpload,
                          icon: const Icon(Symbols.upload_file),
                          label: Text('libraryMore.upload'.tr()),
                        ),
                      ],
                      if (uploading)
                        const Padding(
                          padding: EdgeInsets.only(top: SolSpace.md),
                          child: LinearProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
              if (files.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (files.hasError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _LibraryMessage(
                    icon: Symbols.cloud_off,
                    title: 'libraryUi.loadFailed'.tr(),
                    detail: '${files.error}',
                    action: TextButton(
                      onPressed: onRefresh,
                      child: Text('retry'.tr()),
                    ),
                  ),
                )
              else if (result == null || result.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _LibraryMessage(
                    icon: query.isFiltered
                        ? Symbols.search_off
                        : Symbols.folder_open,
                    title:
                        (query.isFiltered
                                ? 'libraryUi.noMatches'
                                : 'library.empty')
                            .tr(),
                    detail:
                        (query.isFiltered
                                ? 'libraryUi.noMatchesHint'
                                : 'libraryUi.emptyHint')
                            .tr(),
                    action: query.isFiltered
                        ? TextButton(
                            onPressed: resetFilters,
                            child: Text('libraryUi.reset'.tr()),
                          )
                        : null,
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  sliver: grid.value
                      ? SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    ((constraints.maxWidth - gutter * 2) / 300)
                                        .floor()
                                        .clamp(1, 5),
                                mainAxisExtent: 228,
                                crossAxisSpacing: SolSpace.md,
                                mainAxisSpacing: SolSpace.md,
                              ),
                          itemCount: result.items.length,
                          itemBuilder: (_, index) => _FileTile(
                            file: result.items[index],
                            grid: true,
                            onTap: () => onOpen(result.items[index]),
                          ),
                        )
                      : SliverList.separated(
                          itemCount: result.items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: SolSpace.sm),
                          itemBuilder: (_, index) => _FileTile(
                            file: result.items[index],
                            onTap: () => onOpen(result.items[index]),
                          ),
                        ),
                ),
              if (ready && (result.total > 0 || query.page > 1))
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(SolSpace.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'libraryMore.previous'.tr(),
                          onPressed: query.page > 1
                              ? () => onQueryChanged(
                                  query.copyWith(page: query.page - 1),
                                )
                              : null,
                          icon: const Icon(Symbols.chevron_left),
                        ),
                        Text(
                          'libraryUi.pagination'.tr(
                            args: [
                              '${query.page}',
                              '${result.pages < 1 ? 1 : result.pages}',
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'libraryMore.next'.tr(),
                          onPressed: result.hasMore
                              ? () => onQueryChanged(
                                  query.copyWith(page: query.page + 1),
                                )
                              : null,
                          icon: const Icon(Symbols.chevron_right),
                        ),
                      ],
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: SolSpace.lg)),
            ],
          ),
        );
      },
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.file, required this.onTap, this.grid = false});
  final LkmFile file;
  final VoidCallback onTap;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final icon = Container(
      padding: const EdgeInsets.all(SolSpace.md),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(SolRadius.chip),
      ),
      child: Icon(
        libraryFileIcon(file.mimeType),
        color: colors.primary,
        size: 26,
      ),
    );
    final name = Text(
      file.originalName,
      maxLines: grid ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall,
    );
    final meta = Text(
      [
        if (file.documentCode?.isNotEmpty == true) file.documentCode!,
        'v${file.version}',
        libraryFileSize(file.size),
      ].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );
    final category = Text(
      libraryCategoryLabel(file.categoryId, fallback: file.categoryName),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );
    final downloads = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.download, size: 16, color: colors.onSurfaceVariant),
        const SizedBox(width: SolSpace.xs),
        Text('${file.downloadCount}', style: theme.textTheme.bodySmall),
      ],
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SolSpace.lg),
          child: grid
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        icon,
                        const Spacer(),
                        LibraryStatusBadge(status: file.status),
                      ],
                    ),
                    const SizedBox(height: SolSpace.md),
                    name,
                    const SizedBox(height: SolSpace.xs),
                    meta,
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(child: category),
                        const SizedBox(width: SolSpace.sm),
                        downloads,
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    icon,
                    const SizedBox(width: SolSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          name,
                          const SizedBox(height: SolSpace.xs),
                          meta,
                          const SizedBox(height: SolSpace.xs),
                          category,
                        ],
                      ),
                    ),
                    const SizedBox(width: SolSpace.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        LibraryStatusBadge(status: file.status),
                        const SizedBox(height: SolSpace.sm),
                        downloads,
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.icon,
    required this.title,
    required this.detail,
    this.action,
  });
  final IconData icon;
  final String title;
  final String detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(SolSpace.xxl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: SolSpace.lg),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: SolSpace.sm),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (action != null)
          Padding(
            padding: const EdgeInsets.only(top: SolSpace.md),
            child: action,
          ),
      ],
    ),
  );
}
