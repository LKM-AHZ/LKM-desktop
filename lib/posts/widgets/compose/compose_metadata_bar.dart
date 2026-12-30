import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/network.dart';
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
    BuildContext context,
    ComposeState state,
    List<SnPostCategory> categories,
    bool loading,
  ) async {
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
              _SelectionTile(
                icon: Symbols.remove,
                title: 'composeNoCategory'.tr(),
                selected: selected.isEmpty,
                onTap: () {
                  state.categories.value = const [];
                  Navigator.pop(sheetContext);
                },
              ),
              const Divider(height: 20),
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
    BuildContext context,
    ComposeState state,
    List<LkmBoard> boards,
    bool loading,
  ) async {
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
    BuildContext context,
    ComposeState state,
    List<SnPostCollection> collections,
    bool loading,
  ) async {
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
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.primary,
            ),
            label: coauthors.isEmpty
                ? 'coauthors'.tr()
                : '${'coauthors'.tr()} ${coauthors.length}',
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
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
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
              color: visibility == 0
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.primary,
            ),
            label: currentVisOption.title.tr(),
            active: visibility != 0,
            showChevron: true,
          ),
        ),

        // Optional co-created column participation (articles only)
        if (isArticle)
          InkWell(
            borderRadius: BorderRadius.circular(SolRadius.chip),
            onTap: () => _showColumnSheet(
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
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.primary,
              ),
              label: columnLabel,
              active: columnMode != ColumnParticipationMode.none,
              showChevron: true,
            ),
          ),

        // Optional single category
        if (!isBlog)
          InkWell(
            borderRadius: BorderRadius.circular(SolRadius.chip),
            onTap: () => _showCategorySheet(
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
                    ? colorScheme.onTertiaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              label: currentCategory == null
                  ? 'categories'.tr()
                  : '${'categories'.tr()} · ${currentCategory.categoryTranslationKey.tr()}',
              active: currentCategory != null,
              activeBackground: colorScheme.tertiaryContainer,
              activeForeground: colorScheme.onTertiaryContainer,
              showChevron: true,
            ),
          ),

        // Optional single linked board
        if (!isBlog)
          InkWell(
            borderRadius: BorderRadius.circular(SolRadius.chip),
            onTap: () => _showBoardSheet(context, state, boards, boardsLoading),
            child: _MetadataPill(
              icon: Icon(
                Symbols.grid_view,
                size: 15,
                color: boardId != null
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              label: selectedBoardTitle == null
                  ? 'composeBoard'.tr()
                  : '${'composeBoard'.tr()} · $selectedBoardTitle',
              active: boardId != null,
              showChevron: true,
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
                color: colorScheme.primary,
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
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(SolRadius.chip),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#$tag',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Gap(6),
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
                          size: 14,
                          color: colorScheme.onSecondaryContainer,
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
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected
            ? colorScheme.primaryContainer.withValues(alpha: 0.55)
            : Colors.transparent,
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
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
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
                            color: colorScheme.onSurfaceVariant,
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
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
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
    final colorScheme = theme.colorScheme;
    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          width: selected ? 1.4 : 1,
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
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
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
                  color: selected ? colorScheme.primary : colorScheme.onSurface,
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
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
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
    final colorScheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Symbols.info, size: 17, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                height: 1.45,
                color: colorScheme.onSurfaceVariant,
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
  final Color? activeBackground;
  final Color? activeForeground;
  final bool showChevron;
  final VoidCallback? onClear;

  const _MetadataPill({
    required this.icon,
    required this.label,
    required this.active,
    this.activeBackground,
    this.activeForeground,
    this.showChevron = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bg = active
        ? (activeBackground ??
              colorScheme.primaryContainer.withValues(alpha: 0.8))
        : colorScheme.surfaceContainerHigh;
    final fg = active
        ? (activeForeground ?? colorScheme.onPrimaryContainer)
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SolRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const Gap(6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 136),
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
