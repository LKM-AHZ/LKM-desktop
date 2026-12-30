import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/network.dart';
import 'package:island/core/services/responsive.dart';
import 'package:island/core/theme.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/posts/pods/post_categories.dart';
import 'package:island/posts/pods/post_collections.dart';
import 'package:island/posts/screens/post_detail.dart'
    show contentBoardsProvider;
import 'package:island/posts/widgets/compose/compose_settings_sheet.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:island/posts/widgets/compose/compose_anchored_panel.dart';
import 'package:island/posts/widgets/compose/editor_v9_palette.dart';
import 'package:island/posts/widgets/compose/publishers_modal.dart';
import 'package:island/shared/widgets/typeahead_enter_handler.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

typedef _VisibilityOption = ({
  int value,
  IconData icon,
  String title,
  String description,
  bool requiresIndividual,
});

const List<_VisibilityOption> _visibilityOptions = [
  (
    value: 0,
    icon: Symbols.public,
    title: 'postVisibilityPublic',
    description: 'postVisibilityPublicDescription',
    requiresIndividual: false,
  ),
  (
    value: 1,
    icon: Symbols.group,
    title: 'postVisibilityFriends',
    description: 'postVisibilityFriendsDescription',
    requiresIndividual: true,
  ),
  (
    value: 2,
    icon: Symbols.link_off,
    title: 'postVisibilityUnlisted',
    description: 'postVisibilityUnlistedDescription',
    requiresIndividual: false,
  ),
  (
    value: 3,
    icon: Symbols.lock,
    title: 'postVisibilityPrivate',
    description: 'postVisibilityPrivateDescription',
    requiresIndividual: false,
  ),
  (
    value: 4,
    icon: Symbols.favorite,
    title: 'postVisibilityCloseFriends',
    description: 'postVisibilityCloseFriendsDescription',
    requiresIndividual: true,
  ),
  (
    value: 5,
    icon: Symbols.public,
    title: 'postVisibilityQuitePublic',
    description: 'postVisibilityQuitePublicDescription',
    requiresIndividual: false,
  ),
];

/// Top bar inside the compose form that lifts publisher, visibility, realm and
/// schedule out of the nested settings modal so they are one tap away.
class ComposeAudienceBar extends HookConsumerWidget {
  final ComposeState state;

  const ComposeAudienceBar({super.key, required this.state});

  Future<void> _selectPublisher(BuildContext context, WidgetRef ref) async {
    final value = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => const PublisherModal(),
    );
    if (value is SnPublisher) {
      state.currentPublisher.value = value;
    }
  }

  Future<void> _showCoauthorsSheet(
    BuildContext context,
    WidgetRef ref,
    ComposeState state,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final list = state.coauthors.value;
          return SheetScaffold(
            titleText: 'coauthors'.tr(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final account in list)
                  ListTile(
                    leading: ProfilePictureWidget(
                      file: account.profile.picture,
                      fallbackName: account.nick,
                    ),
                    title: Text(account.nick),
                    subtitle: Text('@${account.name}'),
                    trailing: IconButton(
                      icon: const Icon(Symbols.close),
                      onPressed: () {
                        state.coauthors.value = list
                            .where((e) => e.id != account.id)
                            .toList();
                        setSheetState(() {});
                      },
                    ),
                  ),
                ListTile(
                  leading: const Icon(Symbols.add),
                  title: Text('addCoauthor'.tr()),
                  onTap: () async {
                    final picked = await showModalBottomSheet<SnAccount>(
                      context: sheetContext,
                      isScrollControlled: true,
                      builder: (_) => const AccountPickerSheet(),
                    );
                    if (picked == null) return;
                    final me = ref.read(userInfoProvider).value;
                    if (me != null && picked.id == me.id) return;
                    if (state.coauthors.value.any((e) => e.id == picked.id)) {
                      return;
                    }
                    state.coauthors.value = [...state.coauthors.value, picked];
                    setSheetState(() {});
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCategorySheet(
    BuildContext anchorContext,
    BuildContext context,
    ComposeState state,
    List<SnPostCategory> categories,
    bool loading,
  ) async {
    if (isWideScreen(context)) {
      await showComposeAnchoredPanel<void>(
        anchorContext: anchorContext,
        width: 390,
        height: 440,
        builder: (panelContext) => _CategoryPanelBody(
          state: state,
          categories: categories,
          loading: loading,
          onDone: () => Navigator.of(panelContext).pop(),
        ),
      );
      return;
    }
    final selected = state.categories.value;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;
        return SheetScaffold(
          titleText: 'composeSelectCategory'.tr(),
          heightFactor: 0.72,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                'composeCategoryHint'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'composeNoCategoryOptions'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final category in categories)
                  _SelectionTile(
                    icon: Symbols.sell,
                    title: category.categoryTranslationKey.tr(),
                    selected: selected.any(
                      (c) => c.id == category.id || c.slug == category.slug,
                    ),
                    onTap: () {
                      state.categories.value = [category];
                      Navigator.pop(sheetContext);
                    },
                  ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showBoardSheet(
    BuildContext anchorContext,
    BuildContext context,
    ComposeState state,
    List<LkmBoard> boards,
    bool loading,
  ) async {
    if (isWideScreen(context)) {
      await showComposeAnchoredPanel<void>(
        anchorContext: anchorContext,
        width: 394,
        height: 460,
        builder: (panelContext) => _BoardPanelBody(
          state: state,
          boards: boards,
          loading: loading,
          onDone: () => Navigator.of(panelContext).pop(),
        ),
      );
      return;
    }
    final selectedId = state.boardId.value;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;
        return SheetScaffold(
          titleText: 'composeSelectBoard'.tr(),
          heightFactor: 0.72,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                'composeBoardHint'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              _SelectionTile(
                icon: Symbols.remove,
                title: 'composeNoBoard'.tr(),
                selected: selectedId == null,
                onTap: () {
                  state.boardId.value = null;
                  Navigator.pop(sheetContext);
                },
              ),
              const Divider(height: 20),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (boards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'composeNoBoardOptions'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final board in boards)
                  _SelectionTile(
                    icon: Symbols.grid_view,
                    title: board.title,
                    subtitle: (board.description ?? '').trim().isEmpty
                        ? null
                        : board.description!.trim(),
                    selected: selectedId == board.id,
                    onTap: () {
                      state.boardId.value = board.id;
                      Navigator.pop(sheetContext);
                    },
                  ),
            ],
          ),
        );
      },
    );
  }

  static String _collectionName(SnPostCollection collection) {
    final name = collection.name?.trim() ?? '';
    return name.isEmpty ? collection.slug : name;
  }

  Future<void> _showColumnSheet(
    BuildContext anchorContext,
    BuildContext context,
    ComposeState state,
    List<SnPostCollection> collections,
    bool loading,
  ) async {
    if (isWideScreen(context)) {
      await showComposeAnchoredPanel<void>(
        anchorContext: anchorContext,
        width: 480,
        height: 620,
        builder: (panelContext) => _ColumnPanelBody(
          state: state,
          collections: collections,
          loading: loading,
          showHeader: true,
          onDone: () => Navigator.of(panelContext).pop(),
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final theme = Theme.of(sheetContext);
          final colorScheme = theme.colorScheme;
          final mode = state.columnMode.value;
          final selectedJoinId = state.collectionIds.value.isNotEmpty
              ? state.collectionIds.value.first
              : null;
          final selectedApplyId = state.columnApplyId.value;
          final labelStyle = theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          );

          void selectMode(ColumnParticipationMode next) {
            state.columnMode.value = next;
            if (next == ColumnParticipationMode.joinExisting) {
              state.columnApplyId.value = null;
            } else if (next == ColumnParticipationMode.apply) {
              state.collectionIds.value = const [];
            }
            setSheetState(() {});
          }

          final footerText = switch (mode) {
            ColumnParticipationMode.none => 'composeColumnNoneDesc'.tr(),
            ColumnParticipationMode.joinExisting =>
              selectedJoinId == null
                  ? 'composeColumnJoinListTitle'.tr()
                  : 'composeColumnJoinFooter'.tr(),
            ColumnParticipationMode.apply => 'composeColumnApplyFooter'.tr(),
          };

          return SheetScaffold(
            titleText: 'composeColumn'.tr(),
            heightFactor: 0.88,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Text(
                        'composeColumnOptionsHint'.tr(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 156,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ColumnModeCard(
                                icon: Symbols.remove,
                                title: 'composeColumnNone'.tr(),
                                description: 'composeColumnNoneDesc'.tr(),
                                selected: mode == ColumnParticipationMode.none,
                                onTap: () =>
                                    selectMode(ColumnParticipationMode.none),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ColumnModeCard(
                                icon: Symbols.layers,
                                title: 'composeColumnJoin'.tr(),
                                description: 'composeColumnJoinDesc'.tr(),
                                selected:
                                    mode ==
                                    ColumnParticipationMode.joinExisting,
                                onTap: () => selectMode(
                                  ColumnParticipationMode.joinExisting,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ColumnModeCard(
                                icon: Symbols.send,
                                title: 'composeColumnApply'.tr(),
                                description: 'composeColumnApplyDesc'.tr(),
                                selected: mode == ColumnParticipationMode.apply,
                                onTap: () =>
                                    selectMode(ColumnParticipationMode.apply),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (mode != ColumnParticipationMode.none) ...[
                        const SizedBox(height: 18),
                        Text(
                          mode == ColumnParticipationMode.joinExisting
                              ? 'composeColumnJoinListTitle'.tr()
                              : 'composeColumnApplyListTitle'.tr(),
                          style: labelStyle,
                        ),
                        const SizedBox(height: 8),
                        if (loading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (collections.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'composeColumnEmpty'.tr(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        else
                          for (final collection in collections)
                            _SelectionTile(
                              icon: Symbols.layers,
                              title: _collectionName(collection),
                              subtitle:
                                  (collection.description?.trim().isNotEmpty ??
                                      false)
                                  ? collection.description!.trim()
                                  : '@${collection.slug}',
                              selected:
                                  mode == ColumnParticipationMode.joinExisting
                                  ? selectedJoinId == collection.id
                                  : selectedApplyId == collection.id,
                              onTap: () {
                                if (mode ==
                                    ColumnParticipationMode.joinExisting) {
                                  state.collectionIds.value = [collection.id];
                                } else {
                                  state.columnApplyId.value = collection.id;
                                }
                                setSheetState(() {});
                              },
                            ),
                      ],
                      if (mode == ColumnParticipationMode.apply) ...[
                        const SizedBox(height: 12),
                        Text(
                          'composeColumnApplyNoteLabel'.tr(),
                          style: labelStyle,
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: state.columnApplyNoteController,
                          maxLines: 4,
                          minLines: 3,
                          decoration: InputDecoration(
                            hintText: 'composeColumnApplyNoteHint'.tr(),
                            filled: true,
                            fillColor: colorScheme.surfaceContainerLow,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Symbols.info,
                              size: 15,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'composeColumnApplyFootnote'.tr(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  height: 1.4,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      border: Border(
                        top: BorderSide(color: colorScheme.outlineVariant),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            footerText,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Symbols.check, size: 16),
                          label: Text('composeColumnDone'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final publisher = useValueListenable(state.currentPublisher);
    final visibility = useValueListenable(state.visibility);
    final scheduledAt = useValueListenable(state.scheduledAt);
    final coauthors = useValueListenable(state.coauthors);
    final boardId = useValueListenable(state.boardId);
    final columnMode = useValueListenable(state.columnMode);
    final columnApplyId = useValueListenable(state.columnApplyId);
    final currentCategories = useValueListenable(state.categories);
    final collectionIds = useValueListenable(state.collectionIds);

    final isIndividualPublisher = publisher?.type == 0;
    final isArticle = state.postType == 1;
    final isBlog = state.postType == 2;
    final currentVisOption = _visibilityOptions.firstWhere(
      (o) => o.value == visibility,
      orElse: () => _visibilityOptions.first,
    );

    final boardsAsync = ref.watch(contentBoardsProvider);
    final boards = (boardsAsync.value ?? const <LkmBoard>[])
        .where((b) => b.isActive && b.isPublic)
        .toList(growable: false);
    final boardsLoading = boardsAsync.isLoading && !boardsAsync.hasValue;

    final categoriesAsync = ref.watch(postCategoriesProvider);
    final categories = categoriesAsync.value?.items ?? const <SnPostCategory>[];
    final categoriesLoading =
        categoriesAsync.isLoading && !categoriesAsync.hasValue;

    final publisherName = publisher?.name;
    final collectionsAsync = publisherName != null && publisherName.isNotEmpty
        ? ref.watch(
            publisherCollectionsProvider((
              name: publisherName,
              personal: isIndividualPublisher,
            )),
          )
        : null;
    final collections = collectionsAsync?.value ?? const <SnPostCollection>[];
    final collectionsLoading =
        collectionsAsync != null &&
        collectionsAsync.isLoading &&
        !collectionsAsync.hasValue;
    final collectionsLoaded = !collectionsLoading;

    final currentCategory = currentCategories.isNotEmpty
        ? currentCategories.first
        : null;
    final selectedBoardTitle = boardId == null
        ? null
        : boards.where((b) => b.id == boardId).map((b) => b.title).firstOrNull;
    final joinId = collectionIds.isNotEmpty ? collectionIds.first : null;
    final joinName = joinId == null || !collectionsLoaded
        ? null
        : collections
              .where((c) => c.id == joinId)
              .map(_collectionName)
              .firstOrNull;
    final applyName = columnApplyId == null || !collectionsLoaded
        ? null
        : collections
              .where((c) => c.id == columnApplyId)
              .map(_collectionName)
              .firstOrNull;
    final columnLabel = switch (columnMode) {
      ColumnParticipationMode.none => 'composeColumn'.tr(),
      ColumnParticipationMode.joinExisting =>
        joinName == null
            ? 'composeColumnJoin'.tr()
            : '${'composeColumn'.tr()} · $joinName',
      ColumnParticipationMode.apply =>
        applyName == null
            ? 'composeColumnApply'.tr()
            : '${'composeColumnApply'.tr()} · $applyName',
    };

    final pills = Wrap(
      spacing: SolSpace.sm,
      runSpacing: SolSpace.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Publisher selector pill
        InkWell(
          borderRadius: BorderRadius.circular(SolRadius.chip),
          onTap: () => _selectPublisher(context, ref),
          child: _MetadataPill(
            icon: ProfilePictureWidget(
              file: publisher?.picture,
              fallbackName: publisher?.nick,
              radius: 8,
              borderRadius: publisher?.type == 0 ? null : 4,
              fallbackIcon: publisher == null ? Symbols.question_mark : null,
            ),
            label: publisher?.nick ?? 'publisher'.tr(),
            active: false,
            showChevron: true,
          ),
        ),

        // Co-authors selector
        InkWell(
          borderRadius: BorderRadius.circular(SolRadius.chip),
          onTap: () => _showCoauthorsSheet(context, ref, state),
          child: _MetadataPill(
            icon: Icon(
              Symbols.group,
              size: 15,
              color: coauthors.isEmpty
                  ? EditorV9Palette.muted
                  : EditorV9Palette.brand600,
            ),
            label: 'coauthors'.tr(),
            badge: coauthors.isEmpty ? null : coauthors.length,
            active: coauthors.isNotEmpty,
            showChevron: true,
          ),
        ),

        // Lifted Visibility selector
        PopupMenuButton<int>(
          tooltip: 'postVisibility'.tr(),
          initialValue: visibility,
          onSelected: (value) => state.visibility.value = value,
          itemBuilder: (context) => _visibilityOptions.map((option) {
            final enabled = !option.requiresIndividual || isIndividualPublisher;
            final isSelected = option.value == visibility;
            return PopupMenuItem<int>(
              value: option.value,
              enabled: enabled,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    option.icon,
                    size: 18,
                    color: !enabled
                        ? theme.disabledColor
                        : isSelected
                        ? EditorV9Palette.brand600
                        : EditorV9Palette.muted,
                  ),
                  const Gap(SolSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          option.title.tr(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.w600 : null,
                            color: !enabled
                                ? theme.disabledColor
                                : isSelected
                                ? colorScheme.primary
                                : null,
                          ),
                        ),
                        Text(
                          option.description.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: !enabled
                                ? theme.disabledColor
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected) ...[
                    const Gap(SolSpace.sm),
                    Icon(Symbols.check, size: 16, color: colorScheme.primary),
                  ],
                ],
              ),
            );
          }).toList(),
          child: _MetadataPill(
            icon: Icon(
              currentVisOption.icon,
              size: 15,
              color: EditorV9Palette.blue,
            ),
            label: currentVisOption.title.tr(),
            active: visibility != 0,
            showChevron: true,
          ),
        ),

        // Optional co-created column participation (articles only)
        if (isArticle)
          Builder(
            builder: (pillContext) => InkWell(
              borderRadius: BorderRadius.circular(SolRadius.chip),
              onTap: () => _showColumnSheet(
                pillContext,
                context,
                state,
                collections,
                collectionsLoading,
              ),
              child: _MetadataPill(
                icon: Icon(
                  Symbols.layers,
                  size: 15,
                  color: columnMode == ColumnParticipationMode.none
                      ? EditorV9Palette.muted
                      : EditorV9Palette.brand600,
                ),
                label: columnLabel,
                active: columnMode != ColumnParticipationMode.none,
                showChevron: true,
              ),
            ),
          ),

        // Optional single category
        if (!isBlog)
          Builder(
            builder: (pillContext) => InkWell(
              borderRadius: BorderRadius.circular(SolRadius.chip),
              onTap: () => _showCategorySheet(
                pillContext,
                context,
                state,
                categories,
                categoriesLoading,
              ),
              child: _MetadataPill(
                icon: Icon(
                  Symbols.sell,
                  size: 15,
                  color: currentCategory != null
                      ? EditorV9Palette.brand600
                      : EditorV9Palette.muted,
                ),
                label: currentCategory == null
                    ? '${'categories'.tr()} *'
                    : '${'categories'.tr()} · ${currentCategory.categoryTranslationKey.tr()}',
                active: currentCategory != null,
                showChevron: true,
              ),
            ),
          ),

        // Optional single linked board
        if (!isBlog)
          Builder(
            builder: (pillContext) => InkWell(
              borderRadius: BorderRadius.circular(SolRadius.chip),
              onTap: () => _showBoardSheet(
                pillContext,
                context,
                state,
                boards,
                boardsLoading,
              ),
              child: _MetadataPill(
                icon: Icon(
                  Symbols.grid_view,
                  size: 15,
                  color: boardId != null
                      ? EditorV9Palette.brand600
                      : EditorV9Palette.muted,
                ),
                label: selectedBoardTitle == null
                    ? 'composeBoard'.tr()
                    : '${'composeBoard'.tr()} · $selectedBoardTitle',
                active: boardId != null,
                showChevron: true,
              ),
            ),
          ),

        // Active schedule indicator (opens settings to edit)
        if (scheduledAt != null)
          InkWell(
            borderRadius: BorderRadius.circular(SolRadius.chip),
            onTap: () => showComposeSettingsSheet(context, state),
            child: _MetadataPill(
              icon: Icon(
                Symbols.schedule,
                size: 15,
                color: EditorV9Palette.brand600,
              ),
              label: DateFormat.MMMd().add_Hm().format(scheduledAt.toLocal()),
              active: true,
              onClear: () => state.scheduledAt.value = null,
            ),
          ),
      ],
    );

    if (isBlog) return pills;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pills,
        const SizedBox(height: SolSpace.sm),
        _ComposeAttributesHint(
          text:
              (isArticle
                      ? 'composeArticleAttributesHint'
                      : 'composePostAttributesHint')
                  .tr(),
        ),
      ],
    );
  }
}

/// Lifted inline tags section placed directly in the main compose form so
/// users can add tags without opening Settings.
class ComposeInlineMetadataFields extends HookConsumerWidget {
  final ComposeState state;
  final bool enabled;

  const ComposeInlineMetadataFields({
    super.key,
    required this.state,
    this.enabled = true,
  });

  Future<List<SnPostTag>> _fetchTagSuggestions(
    String query,
    WidgetRef ref,
  ) async {
    final cleaned = query.trim().replaceFirst(RegExp(r'^#+'), '');
    if (cleaned.isEmpty) return [];
    try {
      // LKM 的 `/sphere/posts/tags` 支持 `query` 过滤；必须走已认证的 LKM
      // 会话，否则标签联想会打到未部署的老 lkm 主机。
      final client = ref.read(accountDioProvider);
      final response = await client.get(
        '/sphere/posts/tags',
        queryParameters: {'query': cleaned},
      );
      return response.data
          .map<SnPostTag>((json) => SnPostTag.fromJson(json))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void _addTag(String raw, TextEditingController controller) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^#+'), '');
    if (cleaned.isEmpty) {
      controller.clear();
      return;
    }
    if (!state.tags.value.contains(cleaned)) {
      state.tags.value = [...state.tags.value, cleaned];
    }
    controller.clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentTags = useValueListenable(state.tags);

    final tagInputController = useTextEditingController();
    final tagSuggestionsController = useMemoized(
      () => SuggestionsController<SnPostTag>(),
      [],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Tags take the majority of the horizontal space.
        Expanded(
          child: Wrap(
            spacing: SolSpace.sm,
            runSpacing: SolSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final tag in currentTags)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 2, 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#$tag',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(3),
                      InkWell(
                        borderRadius: BorderRadius.circular(SolRadius.pill),
                        onTap: enabled
                            ? () {
                                state.tags.value = state.tags.value
                                    .where((t) => t != tag)
                                    .toList();
                              }
                            : null,
                        child: Icon(
                          Symbols.close,
                          size: 13,
                          color: colorScheme.primary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),

              // Inline tag input with autocomplete
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120, maxWidth: 220),
                child: TypeAheadField<SnPostTag>(
                  controller: tagInputController,
                  suggestionsController: tagSuggestionsController,
                  direction: VerticalDirection.up,
                  autoFlipDirection: true,
                  constrainWidth: false,
                  constraints: const BoxConstraints(
                    minWidth: 240,
                    maxWidth: 320,
                    maxHeight: 240,
                  ),
                  hideOnEmpty: true,
                  hideOnLoading: true,
                  debounceDuration: const Duration(milliseconds: 280),
                  decorationBuilder: (context, child) => Material(
                    color: colorScheme.surfaceContainerHigh,
                    elevation: 0,
                    borderRadius: SolRadius.menuRadius,
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                  builder: (context, controller, focusNode) {
                    return TypeAheadEnterHandler<SnPostTag>(
                      suggestionsController: tagSuggestionsController,
                      controller: controller,
                      onEnter: () => _addTag(controller.text, controller),
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        enabled: enabled,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: '# ${'addTag'.tr()}',
                          hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.7,
                            ),
                          ),
                          border: InputBorder.none,
                          filled: false,
                          isDense: true,
                          isCollapsed: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 6,
                          ),
                        ),
                        onChanged: (value) {
                          if (value.endsWith(',') || value.endsWith(' ')) {
                            final trimmed = value.substring(
                              0,
                              value.length - 1,
                            );
                            if (trimmed.trim().isNotEmpty) {
                              _addTag(trimmed, controller);
                            }
                          }
                        },
                        onSubmitted: (value) => _addTag(value, controller),
                      ),
                    );
                  },
                  suggestionsCallback: (pattern) =>
                      _fetchTagSuggestions(pattern, ref),
                  itemBuilder: (context, suggestion) {
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        suggestion.isProtected ? Symbols.lock : Symbols.label,
                        size: 18,
                      ),
                      title: Text('#${suggestion.slug}'),
                      subtitle: Text('${suggestion.usage} posts'),
                    );
                  },
                  onSelected: (suggestion) {
                    _addTag(suggestion.slug, tagInputController);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? EditorV9Palette.brand50 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? EditorV9Palette.brand600
                      : EditorV9Palette.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selected
                              ? EditorV9Palette.brand
                              : EditorV9Palette.ink2,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: EditorV9Palette.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Symbols.check_circle
                      : Symbols.radio_button_unchecked,
                  size: 20,
                  color: selected
                      ? EditorV9Palette.brand600
                      : const Color(0xFFC8D5CC),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColumnModeCard extends StatelessWidget {
  const _ColumnModeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? const Color(0xFFEEF6EF) : EditorV9Palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? EditorV9Palette.brand600.withValues(alpha: 0.55)
              : EditorV9Palette.line,
          width: selected ? 1.3 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? EditorV9Palette.brand600
                    : EditorV9Palette.muted,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 12.5,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: selected ? EditorV9Palette.brand : EditorV9Palette.ink,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10.5,
                    height: 1.3,
                    color: selected
                        ? const Color(0xFF405B4D)
                        : EditorV9Palette.muted,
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

class _ComposeAttributesHint extends StatelessWidget {
  const _ComposeAttributesHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: EditorV9Palette.infoBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Symbols.info, size: 15, color: EditorV9Palette.brand600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                height: 1.45,
                color: const Color(0xFF405B4D),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetadataPill extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool active;
  final int? badge;
  final bool showChevron;
  final VoidCallback? onClear;

  const _MetadataPill({
    required this.icon,
    required this.label,
    required this.active,
    this.badge,
    this.showChevron = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = active ? EditorV9Palette.brand50 : EditorV9Palette.surface;
    final fg = active ? EditorV9Palette.brand : EditorV9Palette.text;
    final borderColor = active
        ? EditorV9Palette.brand600.withValues(alpha: 0.38)
        : EditorV9Palette.line;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const Gap(6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 210),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          if (badge != null) ...[
            const Gap(5),
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? EditorV9Palette.brand600
                    : const Color(0xFF7E9287),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          if (onClear != null) ...[
            const Gap(6),
            GestureDetector(
              onTap: onClear,
              child: Icon(Symbols.close, size: 14, color: fg),
            ),
          ] else if (showChevron) ...[
            const Gap(2),
            Icon(Symbols.keyboard_arrow_down, size: 15, color: fg),
          ],
        ],
      ),
    );
  }
}

/// Shared inner body for the desktop anchored column panel (mobile keeps its
/// SheetScaffold wrapper around the legacy inline builder below).
class _ColumnPanelBody extends StatefulWidget {
  const _ColumnPanelBody({
    required this.state,
    required this.collections,
    required this.loading,
    required this.showHeader,
    required this.onDone,
  });

  final ComposeState state;
  final List<SnPostCollection> collections;
  final bool loading;
  final bool showHeader;
  final VoidCallback onDone;

  @override
  State<_ColumnPanelBody> createState() => _ColumnPanelBodyState();
}

class _ColumnPanelBodyState extends State<_ColumnPanelBody> {
  ComposeState get state => widget.state;

  void _selectMode(ColumnParticipationMode next) {
    setState(() {
      state.columnMode.value = next;
      if (next == ColumnParticipationMode.joinExisting) {
        state.columnApplyId.value = null;
      } else if (next == ColumnParticipationMode.apply) {
        state.collectionIds.value = const [];
      }
    });
  }

  void _selectCollection(SnPostCollection collection) {
    setState(() {
      if (state.columnMode.value == ColumnParticipationMode.joinExisting) {
        state.collectionIds.value = [collection.id];
      } else {
        state.columnApplyId.value = collection.id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mode = state.columnMode.value;
    final selectedJoinId = state.collectionIds.value.isNotEmpty
        ? state.collectionIds.value.first
        : null;
    final selectedApplyId = state.columnApplyId.value;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: EditorV9Palette.muted,
      fontWeight: FontWeight.w700,
    );
    final compact = MediaQuery.sizeOf(context).width < 520;

    final footerText = switch (mode) {
      ColumnParticipationMode.none => 'composeColumnNoneDesc'.tr(),
      ColumnParticipationMode.joinExisting =>
        selectedJoinId == null
            ? 'composeColumnJoinListTitle'.tr()
            : 'composeColumnJoinFooter'.tr(),
      ColumnParticipationMode.apply => 'composeColumnApplyFooter'.tr(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 10, 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'composeColumn'.tr(),
                        style: const TextStyle(
                          color: EditorV9Palette.ink,
                          fontSize: 14.4,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.05,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'composeColumnOptionsHint'.tr(),
                        style: const TextStyle(
                          color: EditorV9Palette.muted,
                          fontSize: 11.2,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: widget.onDone,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFF1F3ED),
                    ),
                    child: const Icon(
                      Symbols.close,
                      size: 15,
                      color: EditorV9Palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              widget.showHeader ? 16 : 0,
              widget.showHeader ? 10 : 0,
              widget.showHeader ? 16 : 0,
              14,
            ),
            children: [
              SizedBox(
                height: compact ? 156 : 112,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ColumnModeCard(
                        icon: Symbols.remove,
                        title: 'composeColumnNone'.tr(),
                        description: 'composeColumnNoneDesc'.tr(),
                        selected: mode == ColumnParticipationMode.none,
                        onTap: () => _selectMode(ColumnParticipationMode.none),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ColumnModeCard(
                        icon: Symbols.layers,
                        title: 'composeColumnJoin'.tr(),
                        description: 'composeColumnJoinDesc'.tr(),
                        selected: mode == ColumnParticipationMode.joinExisting,
                        onTap: () =>
                            _selectMode(ColumnParticipationMode.joinExisting),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ColumnModeCard(
                        icon: Symbols.send,
                        title: 'composeColumnApply'.tr(),
                        description: 'composeColumnApplyDesc'.tr(),
                        selected: mode == ColumnParticipationMode.apply,
                        onTap: () => _selectMode(ColumnParticipationMode.apply),
                      ),
                    ),
                  ],
                ),
              ),
              if (mode != ColumnParticipationMode.none) ...[
                const SizedBox(height: 16),
                Text(
                  mode == ColumnParticipationMode.joinExisting
                      ? 'composeColumnJoinListTitle'.tr()
                      : 'composeColumnApplyListTitle'.tr(),
                  style: labelStyle,
                ),
                const SizedBox(height: 6),
                if (widget.loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (widget.collections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'composeColumnEmpty'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: EditorV9Palette.muted,
                      ),
                    ),
                  )
                else
                  for (final collection in widget.collections)
                    _SelectionTile(
                      icon: Symbols.layers,
                      title: ComposeAudienceBar._collectionName(collection),
                      subtitle:
                          (collection.description?.trim().isNotEmpty ?? false)
                          ? collection.description!.trim()
                          : '@${collection.slug}',
                      selected: mode == ColumnParticipationMode.joinExisting
                          ? selectedJoinId == collection.id
                          : selectedApplyId == collection.id,
                      onTap: () => _selectCollection(collection),
                    ),
              ],
              if (mode == ColumnParticipationMode.apply) ...[
                const SizedBox(height: 10),
                Text('composeColumnApplyNoteLabel'.tr(), style: labelStyle),
                const SizedBox(height: 6),
                TextField(
                  controller: state.columnApplyNoteController,
                  maxLines: 4,
                  minLines: 3,
                  style: const TextStyle(
                    color: EditorV9Palette.ink2,
                    fontSize: 12.5,
                    height: 1.55,
                  ),
                  decoration: InputDecoration(
                    hintText: 'composeColumnApplyNoteHint'.tr(),
                    hintStyle: const TextStyle(
                      color: EditorV9Palette.faint,
                      fontSize: 12,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF7F9F3),
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: EditorV9Palette.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: EditorV9Palette.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: EditorV9Palette.brand600,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Symbols.info,
                      size: 14,
                      color: EditorV9Palette.brand600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'composeColumnApplyFootnote'.tr(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                          height: 1.5,
                          color: EditorV9Palette.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 14, 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: EditorV9Palette.lineSoft)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  footerText,
                  style: const TextStyle(
                    color: EditorV9Palette.muted,
                    fontSize: 10.5,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: widget.onDone,
                icon: const Icon(Symbols.check, size: 14),
                label: Text('composeColumnDone'.tr()),
                style: FilledButton.styleFrom(
                  backgroundColor: EditorV9Palette.brand,
                  foregroundColor: const Color(0xFFF7FAF5),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PanelHead extends StatelessWidget {
  const _PanelHead({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: EditorV9Palette.ink,
                    fontSize: 14.4,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.05,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EditorV9Palette.muted,
                    fontSize: 11.2,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onClose,
            customBorder: const CircleBorder(),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF1F3ED),
              ),
              child: const Icon(
                Symbols.close,
                size: 15,
                color: EditorV9Palette.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPanelBody extends StatelessWidget {
  const _CategoryPanelBody({
    required this.state,
    required this.categories,
    required this.loading,
    required this.onDone,
  });

  final ComposeState state;
  final List<SnPostCategory> categories;
  final bool loading;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final selected = state.categories.value;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHead(
          title: 'composeSelectCategory'.tr(),
          subtitle: 'composeCategoryHint'.tr(),
          onClose: onDone,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'composeNoCategoryOptions'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: EditorV9Palette.muted,
                    ),
                  ),
                )
              else
                for (final category in categories)
                  _SelectionTile(
                    icon: Symbols.sell,
                    title: category.categoryTranslationKey.tr(),
                    selected: selected.any(
                      (c) => c.id == category.id || c.slug == category.slug,
                    ),
                    onTap: () {
                      state.categories.value = [category];
                      onDone();
                    },
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BoardPanelBody extends StatelessWidget {
  const _BoardPanelBody({
    required this.state,
    required this.boards,
    required this.loading,
    required this.onDone,
  });

  final ComposeState state;
  final List<LkmBoard> boards;
  final bool loading;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final selectedId = state.boardId.value;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHead(
          title: 'composeSelectBoard'.tr(),
          subtitle: 'composeBoardHint'.tr(),
          onClose: onDone,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              _SelectionTile(
                icon: Symbols.remove,
                title: 'composeNoBoard'.tr(),
                selected: selectedId == null,
                onTap: () {
                  state.boardId.value = null;
                  onDone();
                },
              ),
              const Divider(height: 16, color: EditorV9Palette.lineSoft),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (boards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'composeNoBoardOptions'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: EditorV9Palette.muted,
                    ),
                  ),
                )
              else
                for (final board in boards)
                  _SelectionTile(
                    icon: Symbols.grid_view,
                    title: board.title,
                    subtitle: (board.description ?? '').trim().isEmpty
                        ? null
                        : board.description!.trim(),
                    selected: selectedId == board.id,
                    onTap: () {
                      state.boardId.value = board.id;
                      onDone();
                    },
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
