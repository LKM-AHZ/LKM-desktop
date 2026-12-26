import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/creators/models/pub_quota_info.dart';
import 'package:island/creators/screens/publishers_form.dart';
import 'package:island/creators/signer.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/theme.dart';
import 'package:island/discovery/widgets/pill_app_bar.dart';
import 'package:island/core/services/responsive.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/confuse_spinner.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/shared/widgets/pagination_list.dart';
import 'package:island/shared/widgets/response.dart';
import 'package:island/shared/widgets/segmented_list.dart';
import 'package:island/posts/widgets/activity_heatmap.dart';
import 'package:island/posts/widgets/publisher_leaderboard_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

part 'hub.g.dart';

const publisherFeatureFlags = {'followRequiresApproval', 'postsRequireFollow'};

@riverpod
Future<SnPublisherStats?> publisherStats(Ref ref, String? uname) async {
  if (uname == null) return null;
  final client = ref.watch(lkmApiSessionProvider).client;
  return SnPublisherStats.fromJson(
    await client.getObject('/sphere/organizations/$uname/stats'),
  );
}

@riverpod
Future<SnHeatmap?> publisherHeatmap(Ref ref, String? uname) async {
  if (uname == null) return null;
  final client = ref.watch(lkmApiSessionProvider).client;
  return SnHeatmap.fromJson(
    await client.getObject('/sphere/organizations/$uname/heatmap'),
  );
}

@riverpod
Future<SnPublisherRatingOverview?> publisherRatingOverview(
  Ref ref,
  String? uname,
) async {
  if (uname == null) return null;
  final client = ref.watch(lkmApiSessionProvider).client;
  try {
    return SnPublisherRatingOverview.fromJson(
      await client.getObject('/sphere/organizations/$uname/rating/overview'),
    );
  } on ApiException catch (err) {
    if (err.isNotFound) return null;
    rethrow;
  }
}

@riverpod
Future<SnPublisherMember?> publisherIdentity(Ref ref, String uname) async {
  try {
    final client = ref.watch(lkmApiSessionProvider).client;
    return SnPublisherMember.fromJson(
      await client.getObject('/sphere/organizations/$uname/members/me'),
    );
  } on ApiException catch (err) {
    if (err.isNotFound) return null; // 用户不是该发布者成员
    rethrow;
  }
}

@riverpod
Future<Map<String, bool>> publisherFeatures(Ref ref, String? uname) async {
  if (uname == null) return {};
  final client = ref.watch(lkmApiSessionProvider).client;
  final data = await client.getObject('/sphere/organizations/$uname/features');
  return Map<String, bool>.from(data);
}

Future<void> enablePublisherFeature(
  WidgetRef ref,
  String publisherName,
  String flag,
) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .post('/sphere/organizations/$publisherName/features', body: {'flag': flag});
  ref.invalidate(publisherFeaturesProvider(publisherName));
}

Future<void> disablePublisherFeature(
  WidgetRef ref,
  String publisherName,
  String flag,
) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .delete(
        '/sphere/organizations/$publisherName/features',
        query: {'flag': flag},
      );
  ref.invalidate(publisherFeaturesProvider(publisherName));
}

@riverpod
Future<PublisherQuotaInfo> publisherQuotaInfo(Ref ref) async {
  final client = ref.watch(lkmApiSessionProvider).client;
  return PublisherQuotaInfo.fromJson(
    await client.getObject('/sphere/organizations/quota'),
  );
}

@riverpod
Future<List<SnPublisherMember>> publisherInvites(Ref ref) async {
  final client = ref.watch(lkmApiSessionProvider).client;
  return client.getList(
    '/sphere/organizations/invites',
    parseItem: SnPublisherMember.fromJson,
  );
}

@riverpod
Future<SnPublisherSubscriptionStatus> publisherFollow(
  Ref ref,
  String publisherName,
) async {
  final client = ref.watch(lkmApiSessionProvider).client;
  return SnPublisherSubscriptionStatus.fromJson(
    Map<String, dynamic>.from(
      await client.post('/sphere/organizations/$publisherName/subscribe') as Map,
    ),
  );
}

@riverpod
Future<SnPublisherSubscriptionStatus> publisherUnfollow(
  Ref ref,
  String publisherName,
) async {
  final client = ref.watch(lkmApiSessionProvider).client;
  return SnPublisherSubscriptionStatus.fromJson(
    Map<String, dynamic>.from(
      await client.post('/sphere/organizations/$publisherName/unsubscribe') as Map,
    ),
  );
}

@riverpod
Future<SnPublisherSubscriptionStatus?> publisherFollowRequest(
  Ref ref,
  String publisherName,
) async {
  try {
    final client = ref.watch(lkmApiSessionProvider).client;
    return SnPublisherSubscriptionStatus.fromJson(
      await client.getObject('/sphere/organizations/$publisherName/subscription'),
    );
  } on ApiException catch (err) {
    if (err.isNotFound) return null;
    rethrow;
  }
}

@riverpod
Future<List<SnPublisherSubscription>> publisherFollowRequests(
  Ref ref,
  String publisherName,
) async {
  final client = ref.watch(lkmApiSessionProvider).client;
  return client.getList(
    '/sphere/organizations/$publisherName/subscription/requests',
    parseItem: SnPublisherSubscription.fromJson,
  );
}

@riverpod
Future<void> publisherApproveFollow(
  Ref ref,
  String publisherName,
  String requestId,
) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .post(
        '/sphere/organizations/$publisherName/subscription/requests/$requestId/approve',
      );
}

@riverpod
Future<void> publisherRejectFollow(
  Ref ref,
  String publisherName,
  String requestId, {
  String? reason,
}) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .post(
        '/sphere/organizations/$publisherName/subscription/requests/$requestId/reject',
        body: reason != null ? {'reason': reason} : null,
      );
}

final publisherSubscriberListNotifierProvider = AsyncNotifierProvider.family
    .autoDispose(PublisherSubscriberListNotifier.new);

class PublisherSubscriberListNotifier
    extends AsyncNotifier<PaginationState<SnPublisherSubscriber>>
    with AsyncPaginationController<SnPublisherSubscriber> {
  static const int pageSize = 20;

  final String arg;
  PublisherSubscriberListNotifier(this.arg);

  @override
  FutureOr<PaginationState<SnPublisherSubscriber>> build() async {
    final items = await fetch();
    return PaginationState(
      items: items,
      isLoading: false,
      isReloading: false,
      totalCount: totalCount,
      hasMore: hasMore,
      cursor: cursor,
    );
  }

  @override
  Future<List<SnPublisherSubscriber>> fetch() async {
    final client = ref.read(lkmApiSessionProvider).client;
    final page = await client.getPage(
      '/sphere/organizations/$arg/subscribers',
      query: {'offset': fetchedCount, 'take': pageSize},
      parseItem: SnPublisherSubscriber.fromJson,
    );
    totalCount = page.total;
    return page.items;
  }
}

@riverpod
Future<void> publisherAddSubscriber(
  Ref ref,
  String publisherName,
  String accountId,
) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .post('/sphere/organizations/$publisherName/subscribers/$accountId');
}

@riverpod
Future<void> publisherRemoveSubscriber(
  Ref ref,
  String publisherName,
  String accountId,
) async {
  await ref
      .read(lkmApiSessionProvider)
      .client
      .delete('/sphere/organizations/$publisherName/subscribers/$accountId');
}

@RoutePage()
class CreatorHubListScreen extends StatelessWidget {
  const CreatorHubListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (isWideScreen(context)) return const SizedBox.shrink();
    return const CreatorHubContentWidget();
  }
}

final publisherMemberListNotifierProvider = AsyncNotifierProvider.family
    .autoDispose(PublisherMemberListNotifier.new);

class PublisherMemberListNotifier
    extends AsyncNotifier<PaginationState<SnPublisherMember>>
    with AsyncPaginationController<SnPublisherMember> {
  static const int pageSize = 20;

  final String arg;
  PublisherMemberListNotifier(this.arg);

  @override
  FutureOr<PaginationState<SnPublisherMember>> build() async {
    final items = await fetch();
    return PaginationState(
      items: items,
      isLoading: false,
      isReloading: false,
      totalCount: totalCount,
      hasMore: hasMore,
      cursor: cursor,
    );
  }

  @override
  Future<List<SnPublisherMember>> fetch() async {
    final client = ref.read(lkmApiSessionProvider).client;
    final page = await client.getPage(
      '/sphere/organizations/$arg/members',
      query: {'offset': fetchedCount, 'take': pageSize},
      parseItem: SnPublisherMember.fromJson,
    );
    totalCount = page.total;
    return page.items;
  }
}

class PublisherSelector extends StatelessWidget {
  final SnPublisher? currentPublisher;
  final List<DropdownItem<SnPublisher?>> publishersMenu;
  final ValueChanged<SnPublisher?>? onChanged;
  final bool isReadOnly;

  const PublisherSelector({
    super.key,
    required this.currentPublisher,
    required this.publishersMenu,
    this.onChanged,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isReadOnly) {
      return ProfilePictureWidget(
        radius: 16,
        file: currentPublisher?.picture,
        fallbackName: currentPublisher?.nick,
        borderRadius: currentPublisher?.type == 0 ? null : 12,
      ).center().padding(right: 8);
    }

    // Ensure the selected value is valid
    final currentValue = currentPublisher;
    final isValueValid =
        currentValue != null &&
        publishersMenu.any((item) => item.value?.id == currentValue.id);

    return DropdownButtonHideUnderline(
      child: DropdownButton2<SnPublisher?>(
        underline: const SizedBox.shrink(),
        // Keep the dropdown interactive even when nothing is selected.
        // The first menu entry clears the current selection.
        valueListenable: ValueNotifier<SnPublisher?>(
          isValueValid ? currentValue : null,
        ),
        customButton: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              ProfilePictureWidget(
                radius: 10,
                file: isValueValid ? currentValue.picture : null,
                fallbackName: isValueValid ? currentValue.nick : null,
                borderRadius: isValueValid && currentValue.type != 0
                    ? 12
                    : null,
              ),
              Flexible(
                child: Text(
                  isValueValid ? currentValue.nick : 'selectPublisher'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Symbols.keyboard_arrow_down,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
        items: publishersMenu,
        onChanged: onChanged,
        isDense: true,
        buttonStyleData: const ButtonStyleData(
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 300,
          width: 240,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).colorScheme.surfaceContainer,
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }
}

class _PublisherUnselectedWidget extends HookConsumerWidget {
  final ValueChanged<SnPublisher> onPublisherSelected;

  const _PublisherUnselectedWidget({required this.onPublisherSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publishers = ref.watch(publishersManagedProvider);
    final publisherInvites = ref.watch(publisherInvitesProvider);
    final publisherQuota = ref.watch(publisherQuotaInfoProvider);

    final hasPublishers = publishers.value?.isNotEmpty ?? false;

    return Column(
      children: [
        ?publisherQuota.whenOrNull(
          data: (data) => Card(
            margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: HookBuilder(
              builder: (context) {
                final isCollapsed = useState(true);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.used} / ${data.total}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ).padding(horizontal: 4),
                    Row(
                      children: [
                        Text('publisherQuotaSlotUsed').tr(),
                        const Spacer(),
                        InkWell(
                          onTap: () => isCollapsed.value = !isCollapsed.value,
                          child: const Icon(Symbols.info, size: 16),
                        ),
                      ],
                    ).padding(horizontal: 4),
                    if (!isCollapsed.value)
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'publisherQuotaInfoHint',
                        ).tr().fontSize(13).opacity(0.75),
                      ),
                    const Gap(8),
                    LinearProgressIndicator(value: data.used / data.total),
                  ],
                ).padding(horizontal: 16, vertical: 12);
              },
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              if (!hasPublishers) ...[
                if (publishers.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: const ConfuseSpinner(),
                  )
                else
                  ...([
                    const Icon(
                      Symbols.info,
                      fill: 1,
                      size: 32,
                    ).padding(bottom: 6, top: 24),
                    Text(
                      'creatorHubUnselectedHint',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ).tr(),
                  ]),
                const Gap(24),
              ],
              if (hasPublishers)
                ...(publishers.value?.map(
                      (publisher) => ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        leading: ProfilePictureWidget(
                          file: publisher.picture,
                          fallbackName: publisher.nick,
                          borderRadius: publisher.type == 0 ? null : 12,
                        ),
                        title: Text(publisher.nick),
                        subtitle: Text('@${publisher.name}'),
                        onTap: () => onPublisherSelected(publisher),
                      ),
                    ) ??
                    []),
              const Divider(height: 1),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                leading: const CircleAvatar(child: Icon(Symbols.mail)),
                title: Text('publisherCollabInvitation').tr(),
                subtitle: Text(
                  'publisherCollabInvitationCount',
                ).plural(publisherInvites.value?.length ?? 0),
                trailing: const Icon(Symbols.chevron_right),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const _PublisherInviteSheet(),
                  );
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                leading: const CircleAvatar(child: Icon(Symbols.add)),
                title: Text('createPublisher').tr(),
                subtitle: Text('createPublisherHint').tr(),
                trailing: const Icon(Symbols.chevron_right),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => const NewPublisherScreen(),
                  ).then((value) {
                    if (value != null) {
                      ref.invalidate(publishersManagedProvider);
          ref.invalidate(signersManagedProvider);
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Extracted widget for the Creator Hub content
class CreatorHubContentWidget extends HookConsumerWidget {
  const CreatorHubContentWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publishers = ref.watch(publishersManagedProvider);
    final currentPublisher = useState<SnPublisher?>(null);

    void updatePublisher() {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) =>
            EditPublisherScreen(name: currentPublisher.value!.name),
      ).then((value) async {
        if (value == null) return;
        final data = await ref.refresh(publishersManagedProvider.future);
        ref.invalidate(signersManagedProvider);
        currentPublisher.value = data
            .where((e) => e.id == currentPublisher.value!.id)
            .firstOrNull;
      });
    }

    void deletePublisher() {
      showConfirmAlert(
        'deletePublisherHint'.tr(),
        'deletePublisher'.tr(),
        isDanger: true,
      ).then((confirm) {
        if (confirm) {
          ref
              .read(lkmApiSessionProvider)
              .client
              .delete('/sphere/organizations/${currentPublisher.value!.name}');
          ref.invalidate(publishersManagedProvider);
          ref.invalidate(signersManagedProvider);
          currentPublisher.value = null;
        }
      });
    }

    void leavePublisher() {
      final name = currentPublisher.value?.name;
      if (name == null) return;
      showConfirmAlert(
        'leavePublisherHint'.tr(),
        'leavePublisher'.tr(),
        isDanger: true,
      ).then((confirm) async {
        if (confirm != true) return;
        try {
          await ref
              .read(lkmApiSessionProvider)
              .client
              .delete('/sphere/organizations/$name/members/me');
          ref.invalidate(publishersManagedProvider);
          ref.invalidate(signersManagedProvider);
          ref.invalidate(publisherIdentityProvider(name));
          currentPublisher.value = null;
        } catch (err) {
          showErrorAlert(err);
        }
      });
    }

    final List<DropdownItem<SnPublisher?>> publishersMenu = publishers.when(
      data: (data) =>
          data
              .map(
                (item) => DropdownItem<SnPublisher?>(
                  height: 64,
                  value: item,
                  child: ListTile(
                    minTileHeight: 48,
                    dense: true,
                    leading: ProfilePictureWidget(
                      radius: 16,
                      file: item.picture,
                      fallbackName: item.nick,
                      borderRadius: item.type == 0 ? null : 12,
                    ),
                    title: Text(item.nick),
                    subtitle: Text('@${item.name}'),
                    trailing: currentPublisher.value?.id == item.id
                        ? const Icon(Icons.check)
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              )
              .toList()
            ..insert(
              0,
              DropdownItem<SnPublisher?>(
                height: 64,
                value: null,
                child: ListTile(
                  dense: true,
                  minTileHeight: 48,
                  leading: Icon(Symbols.close),
                  title: Text('clearSelection').tr(),
                ),
              ),
            ),
      loading: () => [],
      error: (_, _) => [],
    );

    final publisherStats = ref.watch(
      publisherStatsProvider(currentPublisher.value?.name),
    );

    final publisherHeatmap = ref.watch(
      publisherHeatmapProvider(currentPublisher.value?.name),
    );

    final publisherRatingOverview = ref.watch(
      publisherRatingOverviewProvider(currentPublisher.value?.name),
    );

    final publisherFeatures = ref.watch(
      publisherFeaturesProvider(currentPublisher.value?.name),
    );

    final publisherIdentity = currentPublisher.value != null
        ? ref.watch(publisherIdentityProvider(currentPublisher.value!.name))
        : null;
    // Only treat as owner once membership is loaded; avoid flashing Leave for owners.
    final membershipRole = publisherIdentity?.asData?.value?.role;
    final isOwner = membershipRole != null && membershipRole >= 100;
    final canLeave = membershipRole != null && membershipRole < 100;

    Widget buildNavigationWidget() {
      final leftItems = [
        ListTile(
          title: Text('stickers').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.ar_stickers, size: 22),
          onTap: () {
            context.router.push(
              CreatorStickerListRoute(pubName: currentPublisher.value!.name),
            );
          },
        ),
        ListTile(
          title: Text('posts').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.sticky_note_2, size: 22),
          onTap: () {
            context.router.push(
              CreatorPostListRoute(pubName: currentPublisher.value!.name),
            );
          },
        ),
        ListTile(
          title: Text('collections').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.collections, size: 22),
          onTap: () {
            context.router.push(
              CreatorPostCollectionsRoute(
                pubName: currentPublisher.value!.name,
              ),
            );
          },
        ),
        ListTile(
          title: Text('surveys').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.poll, size: 22),
          onTap: () {
            context.router.push(
              CreatorSurveyListRoute(pubName: currentPublisher.value!.name),
            );
          },
        ),
        ListTile(
          title: Text('publisherTags'.tr()),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.label, size: 22),
          onTap: () {
            context.router.push(
              CreatorTagManageRoute(pubName: currentPublisher.value!.name),
            );
          },
        ),
      ];

      final rightItems = [
        ListTile(
          title: Text('publisherMembers').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.group, size: 22),
          onTap: () {
            showModalBottomSheet(
              isScrollControlled: true,
              context: context,
              builder: (context) => _PublisherMemberListSheet(
                publisherUname: currentPublisher.value!.name,
              ),
            );
          },
        ),
        ListTile(
          title: Text('publisherSubscribers').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.person_add, size: 22),
          onTap: () {
            showModalBottomSheet(
              isScrollControlled: true,
              context: context,
              builder: (context) => _PublisherSubscriberSheet(
                publisherUname: currentPublisher.value!.name,
                followRequiresApproval:
                    publisherFeatures.value?['followRequiresApproval'] ?? false,
              ),
            );
          },
        ),
        ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text('publisherFeatures').tr(),
          leading: const Icon(Symbols.flag, size: 22),
          tilePadding: const EdgeInsets.only(
            left: SolSpace.lg,
            right: SolSpace.xxl,
          ),
          dense: true,
          visualDensity: VisualDensity.compact,
          minTileHeight: 42,
          children: [
            ...publisherFeatures.when(
              data: (data) {
                return publisherFeatureFlags.map((flag) {
                  final isEnabled = data[flag] ?? false;
                  final keyPrefix =
                      'publisherFeature${flag[0].toUpperCase()}${flag.substring(1)}';
                  return ListTile(
                    minTileHeight: 48,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(
                      Symbols.circle,
                      color: isEnabled ? Colors.green : Colors.red,
                      fill: 1,
                      size: 16,
                    ).padding(left: 2, top: 4),
                    title: Text(keyPrefix).tr(),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${keyPrefix}Description').tr(),
                        if (!isEnabled) Text('${keyPrefix}Hint').tr().bold(),
                      ],
                    ),
                    trailing: Switch(
                      value: isEnabled,
                      onChanged: (value) async {
                        try {
                          if (value) {
                            await enablePublisherFeature(
                              ref,
                              currentPublisher.value!.name,
                              flag,
                            );
                          } else {
                            await disablePublisherFeature(
                              ref,
                              currentPublisher.value!.name,
                              flag,
                            );
                          }
                        } catch (err) {
                          showErrorAlert(err);
                        }
                      },
                    ),
                    isThreeLine: true,
                  );
                }).toList();
              },
              error: (_, _) => [],
              loading: () => [],
            ),
          ],
        ),
        ListTile(
          title: Text('editPublisher').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.edit, size: 22),
          onTap: updatePublisher,
        ),
        ListTile(
          title: Text('verifiedDomains').tr(),
          trailing: const Icon(Symbols.chevron_right),
          leading: const Icon(Symbols.domain, size: 22),
          onTap: () {
            context.router.push(
              CreatorDomainManageRoute(pubName: currentPublisher.value!.name),
            );
          },
        ),
        if (isOwner)
          ListTile(
            title: Text('deletePublisher').tr(),
            trailing: const Icon(Symbols.chevron_right),
            leading: const Icon(Symbols.delete, size: 22),
            onTap: deletePublisher,
          )
        else if (canLeave)
          ListTile(
            title: Text('leavePublisher').tr(),
            trailing: const Icon(Symbols.chevron_right),
            leading: const Icon(Symbols.logout, size: 22),
            onTap: leavePublisher,
          ),
      ];

      return Column(
        spacing: 12,
        children: [
          SegmentedListSection(children: leftItems),
          SegmentedListSection(children: rightItems),
        ],
      ).padding(horizontal: 16);
    }

    // The pill's band, reserved by the body below so its first card starts
    // under the capsule. Read from this context, which sits outside the
    // scaffold: on the narrow tab shell it is the status-bar inset, and on the
    // wide layout the shell's `SafeArea` has already spent it, leaving 0.
    final statusTop = MediaQuery.paddingOf(context).top;
    // The list sliding under the pill is what drives its glass; at rest the
    // capsule is invisible and the page is just its content.
    final fade = useValueNotifier(0.0);

    return AppScaffold(
      isNoBackground: true,
      // The cards run the full height of the pane and the bar floats its glass
      // over the top of them, instead of a solid band eating into the page.
      appBarOverContent: true,
      appBar: PillAppBar(
        fade: fade,
        statusTop: statusTop,
        child: Row(
          children: [
            const SolDrawerButton(),
            const Gap(SolSpace.sm),
            // Same placement as the other root tabs: the title takes the brand
            // slot and the publisher picker stays flush right.
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'creatorHub',
                  style: Theme.of(context).appBarTheme.titleTextStyle,
                ).tr(),
              ),
            ),
            PublisherSelector(
              currentPublisher: currentPublisher.value,
              publishersMenu: publishersMenu,
              onChanged: (value) {
                // Close all nested routes when switching publishers
                context.router.navigate(const CreatorHubListRoute());
                currentPublisher.value = value;
              },
            ),
          ],
        ),
      ),
      body: publisherStats.when(
        data: (stats) => NotificationListener<ScrollNotification>(
          onNotification: (notification) => updatePillFade(notification, fade),
          child: SingleChildScrollView(
            // The pill floats over the page rather than occupying a row of its
            // own, so its band is reserved as leading padding: the first card
            // starts below the capsule and travels up underneath the glass.
            //
            // The tab shell floats the NavigationBar over the page
            // (`extendBody`), so reserve its height too or the last card ends
            // up underneath the bar.
            padding: EdgeInsets.only(
              top: statusTop + kPillAppBarHeight + 16,
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: currentPublisher.value == null
                ? ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 640),
                    child: _PublisherUnselectedWidget(
                      onPublisherSelected: (publisher) {
                        currentPublisher.value = publisher;
                      },
                    ),
                  ).center()
                : Column(
                    spacing: 12,
                    children: [
                      if (stats != null)
                        _PublisherStatsWidget(
                          stats: stats,
                          heatmap: publisherHeatmap.value,
                        ).padding(horizontal: 16),
                      if (publisherRatingOverview.value != null)
                        _buildRatingCardStatic(
                          context,
                          publisherRatingOverview.value!,
                        ).padding(horizontal: 16),
                      buildNavigationWidget(),
                    ],
                  ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

@RoutePage()
class CreatorHubScreen extends HookConsumerWidget {
  const CreatorHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = isWideScreen(context);

    return AppBackground(
      isRoot: true,
      child: isWide
          ? SafeArea(
              child: Row(
                children: [
                  Flexible(
                    flex: 2,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      child: const CreatorHubContentWidget(),
                    ).padding(left: 16),
                  ),
                  const Gap(8),
                  Flexible(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(SolRadius.card),
                        topRight: Radius.circular(SolRadius.card),
                      ),
                      child: AutoRouter(
                        builder: (context, child) {
                          return Card(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerLowest,
                            margin: .zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(SolRadius.card),
                                topRight: Radius.circular(SolRadius.card),
                              ),
                            ),
                            child: child,
                          );
                        },
                      ).padding(top: 16),
                    ),
                  ),
                ],
              ),
            )
          : const AutoRouter(),
    );
  }
}

class _PublisherStatsWidget extends StatelessWidget {
  final SnPublisherStats stats;
  final SnHeatmap? heatmap;
  const _PublisherStatsWidget({required this.stats, this.heatmap});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _buildStatsCard(
                  context,
                  stats.postsCreated.toString(),
                  'postsCreatedCount',
                ),
              ),
              Expanded(
                child: _buildStatsCard(
                  context,
                  stats.stickerPacksCreated.toString(),
                  'stickerPacksCreatedCount',
                ),
              ),
              Expanded(
                child: _buildStatsCard(
                  context,
                  stats.stickersCreated.toString(),
                  'stickersCreatedCount',
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _buildStatsCard(
                  context,
                  stats.upvoteReceived.toString(),
                  'upvoteReceived',
                ),
              ),
              Expanded(
                child: _buildStatsCard(
                  context,
                  stats.downvoteReceived.toString(),
                  'downvoteReceived',
                ),
              ),
            ],
          ),
          if (heatmap != null)
            ActivityHeatmapWidget(heatmap: heatmap!, forceDense: true),
        ],
      ),
    );
  }

  Widget _buildStatsCard(
    BuildContext context,
    String statValue,
    String statLabel,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: SizedBox(
        height: 100,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Tooltip(
            richMessage: TextSpan(
              text: statLabel.tr(),
              style: TextStyle(fontWeight: FontWeight.bold),
              children: [
                TextSpan(text: ' '),
                TextSpan(
                  text: statValue,
                  style: TextStyle(fontWeight: FontWeight.normal),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  statValue,
                  style: Theme.of(context).textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(4),
                Text(
                  statLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ).tr(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildRatingCardStatic(
  BuildContext context,
  SnPublisherRatingOverview overview,
) {
  final theme = Theme.of(context);
  final textColor = switch (overview.grade) {
    'S++' => theme.colorScheme.tertiary,
    'S+' => theme.colorScheme.tertiary,
    'S' => theme.colorScheme.primary,
    'A++' => theme.colorScheme.primary,
    'A+' => theme.colorScheme.primary,
    'A' => theme.colorScheme.primary,
    'A-' => theme.colorScheme.primary,
    'B+' => theme.colorScheme.secondary,
    'B' => theme.colorScheme.secondary,
    'C' => theme.colorScheme.onSurfaceVariant,
    'D' => theme.colorScheme.error,
    _ => theme.colorScheme.onSurfaceVariant,
  };
  final bgColor = switch (overview.grade) {
    'S++' => theme.colorScheme.tertiaryContainer,
    'S+' => theme.colorScheme.tertiaryContainer,
    'S' => theme.colorScheme.primaryContainer,
    'A++' => theme.colorScheme.primaryContainer,
    'A+' => theme.colorScheme.primaryContainer,
    'A' => theme.colorScheme.primaryContainer,
    'A-' => theme.colorScheme.primaryContainer,
    'B+' => theme.colorScheme.secondaryContainer,
    'B' => theme.colorScheme.secondaryContainer,
    'C' => theme.colorScheme.surfaceContainerHighest,
    'D' => theme.colorScheme.errorContainer,
    _ => theme.colorScheme.surfaceContainerHighest,
  };

  return InkWell(
    onTap: () {
      showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        builder: (context) => const PublisherLeaderboardSheet(),
      );
    },
    borderRadius: BorderRadius.circular(12),
    child: Card(
      margin: EdgeInsets.zero,
      color: bgColor,
      child: SizedBox(
        height: 140,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Icon(
                          switch (overview.grade) {
                            'S++' => Symbols.emoji_events,
                            'S+' => Symbols.emoji_events,
                            'S' => Symbols.star,
                            'A++' => Symbols.trending_up,
                            'A+' => Symbols.trending_up,
                            'A' => Symbols.trending_up,
                            'A-' => Symbols.trending_up,
                            'B+' => Symbols.thumb_up,
                            'B' => Symbols.thumb_up,
                            'C' => Symbols.remove,
                            'D' => Symbols.trending_down,
                            _ => Symbols.remove,
                          },
                          color: textColor,
                          size: 24,
                        ),
                        const Gap(8),
                        Text(
                          overview.grade,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Text(
                      'ratingTooltip'.tr(
                        args: [overview.rating.toStringAsFixed(1)],
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: textColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _formatRatingStatic(overview.rating),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'ratingRank'.tr(args: ['${overview.rank}']),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor.withOpacity(0.8),
                    ),
                  ),
                  Text(
                    'ratingPercentile'.tr(
                      args: [overview.percentile.toStringAsFixed(1)],
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

String _formatRatingStatic(double rating) {
  if (rating >= 1000000) {
    return '${(rating / 1000000).toStringAsFixed(1)}M';
  } else if (rating >= 1000) {
    return '${(rating / 1000).toStringAsFixed(1)}K';
  }
  return rating.toStringAsFixed(0);
}

class PublisherMemberState {
  final List<SnPublisherMember> members;
  final bool isLoading;
  final int total;
  final String? error;

  const PublisherMemberState({
    required this.members,
    required this.isLoading,
    required this.total,
    this.error,
  });

  PublisherMemberState copyWith({
    List<SnPublisherMember>? members,
    bool? isLoading,
    int? total,
    String? error,
  }) {
    return PublisherMemberState(
      members: members ?? this.members,
      isLoading: isLoading ?? this.isLoading,
      total: total ?? this.total,
      error: error ?? this.error,
    );
  }
}

class _PublisherMemberListSheet extends HookConsumerWidget {
  final String publisherUname;
  const _PublisherMemberListSheet({required this.publisherUname});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publisherIdentity = ref.watch(
      publisherIdentityProvider(publisherUname),
    );
    final memberListProvider = publisherMemberListNotifierProvider(
      publisherUname,
    );
    final memberListState = ref.watch(memberListProvider);
    final memberNotifier = ref.read(memberListProvider.notifier);

    Future<void> invitePerson() async {
      final result = await showModalBottomSheet(
        useRootNavigator: true,
        isScrollControlled: true,
        context: context,
        builder: (context) => const AccountPickerSheet(),
      );
      if (result == null) return;
      try {
        await ref
            .read(lkmApiSessionProvider)
            .client
            .post(
              '/sphere/organizations/invites/$publisherUname',
              body: {'related_user_id': result.id, 'role': 0},
            );
        memberNotifier.refresh();
      } catch (err) {
        showErrorAlert(err);
      }
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 16, left: 20, right: 16, bottom: 12),
            child: Row(
              children: [
                Text(
                  'members'.plural(memberListState.value?.totalCount ?? 0),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Symbols.person_add),
                  onPressed: invitePerson,
                  style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
                ),
                IconButton(
                  icon: const Icon(Symbols.refresh),
                  onPressed: () {
                    memberNotifier.refresh();
                  },
                ),
                IconButton(
                  icon: const Icon(Symbols.close),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: PaginationList(
              provider: memberListProvider,
              notifier: memberListProvider.notifier,
              itemBuilder: (context, index, member) {
                return ListTile(
                  contentPadding: EdgeInsets.only(left: 16, right: 12),
                  leading: ProfilePictureWidget(
                    file: member.account!.profile.picture,
                    fallbackName: member.account!.nick,
                  ),
                  title: Row(
                    spacing: 6,
                    children: [
                      Flexible(child: Text(member.account!.nick)),
                      if (member.joinedAt == null)
                        const Icon(Symbols.pending_actions, size: 20),
                    ],
                  ),
                  subtitle: Row(
                    children: [
                      Text(
                        member.role >= 100
                            ? 'permissionOwner'
                            : member.role >= 50
                            ? 'permissionModerator'
                            : 'permissionMember',
                      ).tr(),
                      Text('·').bold().padding(horizontal: 6),
                      Expanded(child: Text("@${member.account!.name}")),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if ((publisherIdentity.value?.role ?? 0) >= 50)
                        IconButton(
                          icon: const Icon(Symbols.edit),
                          onPressed: () {
                            showModalBottomSheet(
                              isScrollControlled: true,
                              context: context,
                              builder: (context) => _PublisherMemberRoleSheet(
                                publisherUname: publisherUname,
                                member: member,
                              ),
                            ).then((value) {
                              if (value != null) {
                                memberNotifier.refresh();
                              }
                            });
                          },
                        ),
                      if ((publisherIdentity.value?.role ?? 0) >= 50)
                        IconButton(
                          icon: const Icon(Symbols.delete),
                          onPressed: () {
                            showConfirmAlert(
                              'removePublisherMemberHint'.tr(),
                              'removePublisherMember'.tr(),
                            ).then((confirm) async {
                              if (confirm != true) return;
                              try {
                                await ref
                                    .read(lkmApiSessionProvider)
                                    .client
                                    .delete(
                                      '/sphere/organizations/$publisherUname/members/${member.accountId}',
                                    );
                                memberNotifier.refresh();
                              } catch (err) {
                                showErrorAlert(err);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PublisherMemberRoleSheet extends HookConsumerWidget {
  final String publisherUname;
  final SnPublisherMember member;

  const _PublisherMemberRoleSheet({
    required this.publisherUname,
    required this.member,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleController = useTextEditingController(
      text: member.role.toString(),
    );

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: 16,
                left: 20,
                right: 16,
                bottom: 12,
              ),
              child: Row(
                children: [
                  Text(
                    'memberRoleEdit'.tr(args: [member.account!.name]),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Symbols.close),
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Autocomplete<int>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return const [100, 50, 0];
                    }
                    final int? value = int.tryParse(textEditingValue.text);
                    if (value == null) return const [100, 50, 0];
                    return [100, 50, 0].where(
                      (option) =>
                          option.toString().contains(textEditingValue.text),
                    );
                  },
                  onSelected: (int selection) {
                    roleController.text = selection.toString();
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onFieldSubmitted) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'memberRole'.tr(),
                            helperText: 'memberRoleHint'.tr(),
                          ),
                          onTapOutside: (event) => focusNode.unfocus(),
                        );
                      },
                ),
                const Gap(16),
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      final newRole = int.parse(roleController.text);
                      if (newRole < 0 || newRole > 100) {
                        throw 'Role must be between 0 and 100';
                      }

                      await ref
                          .read(lkmApiSessionProvider)
                          .client
                          .patch(
                            '/sphere/organizations/$publisherUname/members/${member.accountId}/role',
                            body: newRole,
                          );

                      if (context.mounted) Navigator.pop(context, true);
                    } catch (err) {
                      showErrorAlert(err);
                    }
                  },
                  icon: const Icon(Symbols.save),
                  label: const Text('saveChanges').tr(),
                ),
              ],
            ).padding(vertical: 16, horizontal: 24),
          ],
        ),
      ),
    );
  }
}

class _PublisherInviteSheet extends HookConsumerWidget {
  const _PublisherInviteSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invites = ref.watch(publisherInvitesProvider);

    Future<void> acceptInvite(SnPublisherMember invite) async {
      try {
        final client = ref.read(lkmApiSessionProvider).client;
        await client.post(
          '/sphere/organizations/invites/${invite.publisher!.name}/accept',
        );
        ref.invalidate(publisherInvitesProvider);
        ref.invalidate(publishersManagedProvider);
          ref.invalidate(signersManagedProvider);
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> declineInvite(SnPublisherMember invite) async {
      try {
        final client = ref.read(lkmApiSessionProvider).client;
        await client.post(
          '/sphere/organizations/invites/${invite.publisher!.name}/decline',
        );
        ref.invalidate(publisherInvitesProvider);
      } catch (err) {
        showErrorAlert(err);
      }
    }

    return SheetScaffold(
      titleText: 'invites'.tr(),
      actions: [
        IconButton(
          icon: const Icon(Symbols.refresh),
          style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
          onPressed: () {
            ref.invalidate(publisherInvitesProvider);
          },
        ),
      ],
      child: invites.when(
        data: (items) => items.isEmpty
            ? Center(
                child: Text('invitesEmpty', textAlign: TextAlign.center).tr(),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final invite = items[index];
                  return ListTile(
                    leading: ProfilePictureWidget(
                      file: invite.publisher!.picture,
                      fallbackName: invite.publisher!.nick,
                      borderRadius: invite.publisher!.type == 0 ? null : 12,
                      fallbackIcon: Symbols.group,
                    ),
                    title: Text(invite.publisher!.nick),
                    subtitle: Text(
                      invite.role >= 100
                          ? 'permissionOwner'
                          : invite.role >= 50
                          ? 'permissionModerator'
                          : 'permissionMember',
                    ).tr(),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Symbols.check),
                          onPressed: () => acceptInvite(invite),
                        ),
                        IconButton(
                          icon: const Icon(Symbols.close),
                          onPressed: () => declineInvite(invite),
                        ),
                      ],
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ResponseErrorWidget(
          error: error,
          onRetry: () => ref.invalidate(publisherInvitesProvider),
        ),
      ),
    );
  }
}

class _PublisherSubscriberSheet extends HookConsumerWidget {
  final String publisherUname;
  final bool followRequiresApproval;

  const _PublisherSubscriberSheet({
    required this.publisherUname,
    required this.followRequiresApproval,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followRequests = ref.watch(
      publisherFollowRequestsProvider(publisherUname),
    );
    final requiresApproval = followRequiresApproval;
    final subscriberListProvider = publisherSubscriberListNotifierProvider(
      publisherUname,
    );
    final subscriberListState = ref.watch(subscriberListProvider);
    final subscriberNotifier = ref.read(subscriberListProvider.notifier);
    final publisherIdentity = ref.watch(
      publisherIdentityProvider(publisherUname),
    );
    final client = ref.read(lkmApiSessionProvider).client;

    Future<void> approveFollow(String requestId) async {
      try {
        await client.post(
          '/sphere/organizations/$publisherUname/subscription/requests/$requestId/approve',
        );
        ref.invalidate(publisherFollowRequestsProvider(publisherUname));
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> rejectFollow(String requestId) async {
      final reasonController = useTextEditingController();
      final result = await showModalBottomSheet<String?>(
        context: context,
        isScrollControlled: true,
        builder: (context) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: 16,
                    left: 20,
                    right: 16,
                    bottom: 12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'publisherRejectFollowRequest'.tr(),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Symbols.close),
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(36, 36),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: reasonController,
                      decoration: InputDecoration(
                        labelText: 'publisherRejectReason'.tr(),
                        helperText: 'publisherRejectReasonHint'.tr(),
                      ),
                      maxLines: 3,
                    ),
                    const Gap(16),
                    FilledButton.icon(
                      onPressed: () =>
                          Navigator.pop(context, reasonController.text),
                      icon: const Icon(Symbols.close),
                      label: const Text('publisherReject').tr(),
                    ),
                  ],
                ).padding(vertical: 16, horizontal: 24),
              ],
            ),
          ),
        ),
      );

      if (result == null) return;

      try {
        await client.post(
          '/sphere/organizations/$publisherUname/subscription/requests/$requestId/reject',
          body: {'reason': result},
        );
        ref.invalidate(publisherFollowRequestsProvider(publisherUname));
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> addSubscriber() async {
      final result = await showModalBottomSheet(
        useRootNavigator: true,
        isScrollControlled: true,
        context: context,
        builder: (context) => const AccountPickerSheet(),
      );
      if (result == null) return;
      try {
        await client.post(
          '/sphere/organizations/$publisherUname/subscribers/${result.id}',
        );
        subscriberNotifier.refresh();
      } catch (err) {
        showErrorAlert(err);
      }
    }

    Future<void> removeSubscriber(String accountId) async {
      final confirm = await showConfirmAlert(
        'publisherRemoveSubscriberHint'.tr(),
        'publisherRemoveSubscriber'.tr(),
        isDanger: true,
      );
      if (confirm != true) return;
      try {
        await client.delete(
          '/sphere/organizations/$publisherUname/subscribers/$accountId',
        );
        subscriberNotifier.refresh();
      } catch (err) {
        showErrorAlert(err);
      }
    }

    final isManager = (publisherIdentity.value?.role ?? 0) >= 50;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 16, left: 20, right: 16, bottom: 12),
            child: Row(
              children: [
                Text(
                  'members'.plural(subscriberListState.value?.totalCount ?? 0),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                if (isManager)
                  IconButton(
                    icon: const Icon(Symbols.person_add),
                    onPressed: addSubscriber,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Symbols.refresh),
                  onPressed: () {
                    ref.invalidate(
                      publisherFollowRequestsProvider(publisherUname),
                    );
                    subscriberNotifier.refresh();
                  },
                  style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
                ),
                IconButton(
                  icon: const Icon(Symbols.close),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: CustomScrollView(
              slivers: [
                if (requiresApproval) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        children: [
                          const Icon(Symbols.person_add, size: 16),
                          const Gap(8),
                          Text(
                            'publisherSubscribeRequests'.tr(),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  followRequests.when(
                    data: (requests) {
                      final pending = requests
                          .where((r) => r.isPendingRequest)
                          .toList();
                      if (pending.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Text(
                                  'publisherSubscribeRequestsEmpty'.tr(),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.6),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final followReq = pending[index];
                          return Card(
                            margin: EdgeInsets.only(
                              left: 16,
                              right: 16,
                              bottom: index == pending.length - 1 ? 0 : 1,
                            ),
                            child: ListTile(
                              leading: followReq.account != null
                                  ? ProfilePictureWidget(
                                      file: followReq.account?.profile.picture,
                                      fallbackName: followReq.account?.nick,
                                    )
                                  : null,
                              title: Text(followReq.account?.nick ?? 'Unknown'),
                              subtitle: Text(
                                "@${followReq.account?.name ?? ''}",
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Symbols.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () =>
                                        approveFollow(followReq.id),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Symbols.close,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => rejectFollow(followReq.id),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }, childCount: pending.length),
                      );
                    },
                    error: (_, _) =>
                        const SliverToBoxAdapter(child: SizedBox()),
                    loading: () => const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Divider(height: 1),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        const Icon(Symbols.group, size: 16),
                        const Gap(8),
                        Text(
                          'publisherSubscribersAll'.tr(),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                PaginationList(
                  isRefreshable: false,
                  isSliver: true,
                  provider: subscriberListProvider,
                  notifier: subscriberListProvider.notifier,
                  itemBuilder: (context, index, subscriber) {
                    final accountId = subscriber.subscription.accountId;
                    final notify = subscriber.subscription.notify;
                    return ListTile(
                      leading: ProfilePictureWidget(
                        file: subscriber.account?.profile.picture,
                        fallbackName: subscriber.account?.nick,
                      ),
                      title: Text(subscriber.account?.nick ?? 'Unknown'),
                      subtitle: Row(
                        children: [
                          Flexible(
                            child: Text(
                              "@${subscriber.account?.name ?? ''}",
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!notify) ...[
                            const Gap(4),
                            Icon(
                              Symbols.notifications_off,
                              size: 14,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ],
                        ],
                      ),
                      trailing: isManager
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Symbols.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: accountId == null
                                      ? null
                                      : () => removeSubscriber(accountId),
                                ),
                              ],
                            )
                          : null,
                    );
                  },
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).padding.bottom + 16,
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
