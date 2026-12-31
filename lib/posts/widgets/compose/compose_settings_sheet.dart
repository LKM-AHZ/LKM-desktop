import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/material.dart' as legacy_material;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/posts/pods/post_collections.dart';
import 'package:island/posts/pods/post_categories.dart';
import 'package:island/posts/screens/post_detail.dart'
    show contentBoardsProvider;
import 'package:island/core/api/content_api.dart' show LkmBoard;
import 'package:island/core/api/columns_api.dart' show ColumnSummary;
import 'package:island/hub/pods/hub_pod.dart' show columnsProvider;
import 'package:island/posts/widgets/compose/compose_schedule.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:island/core/network.dart';
import 'package:island/shared/widgets/attention_modal.dart';
import 'package:island/shared/widgets/typeahead_enter_handler.dart';
import 'package:island/shared/widgets/layouts/attention_modal_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:network_sdk/network_sdk.dart';
import 'package:island/core/theme.dart';

/// The settings body of a composer: slug, tags, publish time, categories,
/// collections, language and visibility.
///
/// Only the content: [showComposeSettingsSheet] supplies the modal chrome, and
/// the article sidebar embeds the same body in its settings tab.
class ComposeSettingsSheet extends HookConsumerWidget {
  final ComposeState state;

  const ComposeSettingsSheet({super.key, required this.state});

  Future<List<SnPostTag>> _fetchTagSuggestions(
    String query,
    WidgetRef ref,
  ) async {
    if (query.isEmpty) return [];

    try {
      final client = ref.read(sphereNetworkClientProvider);
      // Note: No typed API for tag search
      // We fall back to raw Dio call
      final response = await client.dio.get(
        '/sphere/posts/tags',
        queryParameters: {'query': query},
      );
      return response.data
          .map<SnPostTag>((json) => SnPostTag.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to visibility changes to trigger rebuilds
    final currentVisibility = useValueListenable(state.visibility);
    final currentLanguage = useValueListenable(state.language);
    final currentCategories = useValueListenable(state.categories);
    final currentTags = useValueListenable(state.tags);
    final currentCollectionIds = useValueListenable(state.collectionIds);
    final currentBoardId = useValueListenable(state.boardId);
    final currentColumnId = useValueListenable(state.columnId);
    final postCategories = ref.watch(postCategoriesProvider);
    final boards = ref.watch(contentBoardsProvider).value ?? const <LkmBoard>[];
    final columns =
        ref.watch(columnsProvider).value?.items ?? const <ColumnSummary>[];
    final publisherName = state.currentPublisher.value?.name;
    final isIndividualPublisher = state.currentPublisher.value?.type == 0;
    final publisherCollections =
        publisherName != null && publisherName.isNotEmpty
        ? ref.watch(
            publisherCollectionsProvider((
              name: publisherName,
              personal: isIndividualPublisher,
            )),
          )
        : null;

    final languages = [
      (code: null, name: 'languageAuto'.tr()),
      (code: 'en', name: 'languageEN'.tr()),
      (code: 'zh', name: 'languageCN'.tr()),
      (code: 'ja', name: 'languageJA'.tr()),
      (code: 'ko', name: 'languageKO'.tr()),
      (code: 'es', name: 'languageES'.tr()),
      (code: 'fr', name: 'languageFR'.tr()),
      (code: 'de', name: 'languageDE'.tr()),
      (code: 'ru', name: 'languageRU'.tr()),
      (code: 'pt', name: 'languagePT'.tr()),
    ];

    String getLanguageDisplayName(String? code) {
      if (code == null) return 'Auto'.tr();
      final lang = languages.firstWhere(
        (l) => l.code == code,
        orElse: () => (code: code, name: code),
      );
      return lang.name;
    }

    final tagInputController = useTextEditingController();
    final tagSuggestionsController = useMemoized(
      () => SuggestionsController<SnPostTag>(),
      [],
    );

    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          // Slug field
          TextField(
            controller: state.slugController,
            decoration: InputDecoration(
              labelText: 'postSlug'.tr(),
              hintText: 'postSlugHint'.tr(),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 9,
                horizontal: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),

          // Tags field
          InputDecorator(
            decoration: InputDecoration(
              labelText: 'tags'.tr(),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: SolSpace.lg,
                vertical: SolSpace.md,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                // Existing tags display
                if (currentTags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentTags.map((tag) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '#$tag',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontSize: 14,
                              ),
                            ),
                            const Gap(4),
                            InkWell(
                              onTap: () {
                                final newTags = List<String>.from(
                                  state.tags.value,
                                )..remove(tag);
                                state.tags.value = newTags;
                              },
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                // Tag input with autocomplete
                TypeAheadField<SnPostTag>(
                  controller: tagInputController,
                  suggestionsController: tagSuggestionsController,
                  builder: (context, controller, focusNode) {
                    return TypeAheadEnterHandler<SnPostTag>(
                      suggestionsController: tagSuggestionsController,
                      controller: controller,
                      onEnter: () {
                        final value = controller.text;
                        state.tags.value = [...state.tags.value, value];
                        controller.clear();
                      },
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          hintText: 'addTag'.tr(),
                          border: InputBorder.none,
                          filled: false,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: (value) {
                          state.tags.value = [...state.tags.value, value];
                          controller.clear();
                        },
                      ),
                    );
                  },
                  suggestionsCallback: (pattern) =>
                      _fetchTagSuggestions(pattern, ref),
                  itemBuilder: (context, suggestion) {
                    return ListTile(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      leading: suggestion.isProtected
                          ? const Icon(Symbols.lock, size: 20)
                          : const Icon(Symbols.label, size: 20),
                      title: Text('#${suggestion.slug}'),
                      subtitle: Text('${suggestion.usage} posts'),
                      dense: true,
                    );
                  },
                  onSelected: (suggestion) {
                    if (!state.tags.value.contains(suggestion.slug)) {
                      state.tags.value = [...state.tags.value, suggestion.slug];
                    }
                    tagInputController.clear();
                  },
                  direction: VerticalDirection.down,
                  hideOnEmpty: true,
                  hideOnLoading: true,
                  debounceDuration: const Duration(milliseconds: 300),
                ),
              ],
            ),
          ),

          // Publish time field
          ComposeScheduleField(state: state),

          // Categories field
          DropdownButtonFormField2<SnPostCategory>(
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            hint: Text('categories'.tr(), style: TextStyle(fontSize: 15)),
            items: (postCategories.value?.items ?? <SnPostCategory>[]).map((
              item,
            ) {
              return DropdownItem(
                value: item,
                enabled: false,
                child: StatefulBuilder(
                  builder: (context, menuSetState) {
                    final isSelected = state.categories.value.contains(item);
                    // dropdown_button2 prints its menu items on a legacy
                    // `Material`; the fork's InkWell cannot see it.
                    return legacy_material.InkWell(
                      onTap: () {
                        isSelected
                            ? state.categories.value = state.categories.value
                                  .where((e) => e != item)
                                  .toList()
                            : state.categories.value = [
                                ...state.categories.value,
                                item,
                              ];
                        menuSetState(() {});
                      },
                      child: Container(
                        height: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            if (isSelected)
                              const Icon(Icons.check_box_outlined)
                            else
                              const Icon(Icons.check_box_outline_blank),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                item.categoryTranslationKey.tr(),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
            valueListenable: ValueNotifier(
              currentCategories.isEmpty ? null : currentCategories.last,
            ),
            onChanged: (_) {},
            selectedItemBuilder: (context) {
              return (postCategories.value?.items ?? []).map((item) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in currentCategories)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          margin: const EdgeInsets.only(right: 4),
                          child: Text(
                            category.categoryTranslationKey.tr(),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList();
            },
            buttonStyleData: const FormFieldButtonStyleData(
              padding: EdgeInsets.only(left: 16, right: 8),
              height: 38,
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),

          // Linked board field（关联板块）
          DropdownButtonFormField2<String?>(
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            hint: Text('关联板块', style: const TextStyle(fontSize: 15)),
            items: [
              DropdownItem<String?>(
                value: null,
                child: const Text(
                  '不关联板块',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ).padding(left: 16, right: 8),
              ),
              for (final board in boards)
                DropdownItem<String?>(
                  value: board.id,
                  child: Text(
                    board.title,
                    style: const TextStyle(fontSize: 14),
                  ).padding(left: 16, right: 8),
                ),
            ],
            valueListenable: ValueNotifier(
              boards.any((b) => b.id == currentBoardId) ? currentBoardId : null,
            ),
            onChanged: (value) {
              state.boardId.value = value;
            },
            buttonStyleData: const FormFieldButtonStyleData(
              padding: EdgeInsets.only(left: 16, right: 8),
              height: 38,
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),

          // Co-created column field（共创专栏）
          DropdownButtonFormField2<String?>(
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            hint: Text('共创专栏', style: const TextStyle(fontSize: 15)),
            items: [
              DropdownItem<String?>(
                value: null,
                child: const Text(
                  '不挂专栏',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ).padding(left: 16, right: 8),
              ),
              for (final column in columns)
                DropdownItem<String?>(
                  value: column.id,
                  child: Text(
                    column.title,
                    style: const TextStyle(fontSize: 14),
                  ).padding(left: 16, right: 8),
                ),
            ],
            valueListenable: ValueNotifier(
              columns.any((c) => c.id == currentColumnId)
                  ? currentColumnId
                  : null,
            ),
            onChanged: (value) {
              state.columnId.value = value;
            },
            buttonStyleData: const FormFieldButtonStyleData(
              padding: EdgeInsets.only(left: 16, right: 8),
              height: 38,
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),

          // Collections field
          if (publisherCollections != null && publisherCollections.hasValue)
            DropdownButtonFormField2<SnPostCollection>(
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              hint: Text('collections'.tr(), style: TextStyle(fontSize: 15)),
              items: (publisherCollections.value ?? <SnPostCollection>[]).map((
                item,
              ) {
                return DropdownItem(
                  value: item,
                  enabled: false,
                  child: StatefulBuilder(
                    builder: (context, menuSetState) {
                      // Read the notifier, not the sheet's snapshot: the menu
                      // route captured these item widgets when it opened, so
                      // the snapshot stays frozen while the menu is up — the
                      // box never ticks and every tap adds the same
                      // collection again.
                      final isSelected = state.collectionIds.value.contains(
                        item.id,
                      );
                      return legacy_material.InkWell(
                        onTap: () {
                          final selected = state.collectionIds.value;
                          state.collectionIds.value = isSelected
                              ? selected.where((e) => e != item.id).toList()
                              : [...selected, item.id];
                          menuSetState(() {});
                        },
                        child: Container(
                          height: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            children: [
                              if (isSelected)
                                const Icon(Icons.check_box_outlined)
                              else
                                const Icon(Icons.check_box_outline_blank),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  item.name?.isNotEmpty == true
                                      ? item.name!
                                      : item.slug,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
              valueListenable: ValueNotifier(
                currentCollectionIds.isEmpty
                    ? null
                    : (publisherCollections.value ?? []).firstWhere(
                        (c) => c.id == currentCollectionIds.last,
                        orElse: () => (publisherCollections.value ?? []).first,
                      ),
              ),
              onChanged: (_) {},
              selectedItemBuilder: (context) {
                final collections = publisherCollections.value ?? [];
                return collections.map((item) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final id in currentCollectionIds)
                          Builder(
                            builder: (context) {
                              final collection = collections.firstWhere(
                                (c) => c.id == id,
                                orElse: () => item,
                              );
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                margin: const EdgeInsets.only(right: 4),
                                child: Text(
                                  collection.name?.isNotEmpty == true
                                      ? collection.name!
                                      : collection.slug,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  );
                }).toList();
              },
              buttonStyleData: const FormFieldButtonStyleData(
                padding: EdgeInsets.only(left: 16, right: 8),
                height: 38,
              ),
              menuItemStyleData: const MenuItemStyleData(
                padding: EdgeInsets.zero,
              ),
            ),

          // Language selection
          DropdownButtonFormField2<String?>(
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            hint: Text('language'.tr(), style: const TextStyle(fontSize: 15)),
            items: languages.map((lang) {
              return DropdownItem<String?>(
                value: lang.code,
                child: Text(lang.name).padding(left: 16, right: 8),
              );
            }).toList(),
            valueListenable: ValueNotifier(currentLanguage),
            onChanged: (value) {
              state.language.value = value;
            },
            selectedItemBuilder: (context) {
              return languages.map((lang) {
                return Text(getLanguageDisplayName(lang.code));
              }).toList();
            },
            buttonStyleData: const FormFieldButtonStyleData(
              padding: EdgeInsets.only(left: 16, right: 8),
              height: 40,
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),

          DropdownButtonFormField2<int>(
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'postVisibility'.tr(),
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items:
                [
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
                ].map((option) {
                  final enabled =
                      !option.requiresIndividual || isIndividualPublisher;
                  return DropdownItem<int>(
                    height: 66,
                    value: option.value,
                    enabled: enabled,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          option.icon,
                          color: enabled
                              ? null
                              : Theme.of(context).disabledColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                option.title.tr(),
                                style: TextStyle(
                                  color: enabled
                                      ? null
                                      : Theme.of(context).disabledColor,
                                ),
                              ),
                              Text(
                                option.description.tr(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: enabled
                                      ? Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color
                                      : Theme.of(context).disabledColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ).padding(horizontal: 16, vertical: 12),
                  );
                }).toList(),
            valueListenable: ValueNotifier(currentVisibility),
            onChanged: (value) {
              if (value != null) {
                state.visibility.value = value;
              }
            },
            selectedItemBuilder: (context) {
              return [
                (icon: Symbols.public, title: 'postVisibilityPublic'),
                (icon: Symbols.group, title: 'postVisibilityFriends'),
                (icon: Symbols.link_off, title: 'postVisibilityUnlisted'),
                (icon: Symbols.lock, title: 'postVisibilityPrivate'),
                (icon: Symbols.favorite, title: 'postVisibilityCloseFriends'),
                (icon: Symbols.public, title: 'postVisibilityQuitePublic'),
              ].map((option) {
                return Row(
                  children: [
                    Icon(option.icon),
                    const SizedBox(width: 12),
                    Flexible(child: Text(option.title.tr())),
                  ],
                );
              }).toList();
            },
            buttonStyleData: const FormFieldButtonStyleData(
              padding: EdgeInsets.only(left: 16, right: 8),
              height: 40,
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
    return body;
  }
}

/// Identifier of the settings attention modal, so a sheet opened by
/// [showComposeSettingsSheet] can dismiss itself.
const String kComposeSettingsModalId = 'compose-settings';

/// Shows the settings sheet as an attention modal, so it reads as the same
/// surface as the composer's other modals instead of a bottom sheet.
void showComposeSettingsSheet(BuildContext context, ComposeState state) {
  showAttentionModal(
    id: kComposeSettingsModalId,
    replaceIfExists: true,
    barrierDismissible: true,
    builder: (context, dismiss) => AttentionModalScaffold(
      titleText: 'postSettings'.tr(),
      onDismiss: dismiss,
      forceCard: true,
      child: ComposeSettingsSheet(state: state),
    ),
  );
}
