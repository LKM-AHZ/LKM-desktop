import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/chat/backend/chat_api.dart';
import 'package:island/chat/backend/chat_support_api.dart';
import 'package:island/chat/pods/chat_room.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One public room found by [ChatRoomSearchScreen].
typedef ChatRoomSearchHit = Map<String, dynamic>;

/// Find a public room by its group number (exact) or by name (fuzzy), then
/// join it.
///
/// Only public rooms are searchable: a private room never shows up even when
/// its number is known, so the number cannot be used to probe for rooms.
class ChatRoomSearchScreen extends HookConsumerWidget {
  const ChatRoomSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    final results = useState<List<ChatRoomSearchHit>>([]);
    final hasSearched = useState(false);
    final isLoading = useState(false);
    final joining = useState<String?>(null);
    final debounce = useRef<Timer?>(null);

    useEffect(
      () =>
          () => debounce.value?.cancel(),
      const [],
    );

    Future<void> runSearch(String query) async {
      if (query.trim().isEmpty) {
        results.value = const [];
        hasSearched.value = false;
        return;
      }
      isLoading.value = true;
      hasSearched.value = true;
      try {
        final page = await ref
            .read(chatSupportApiProvider)
            .searchRooms(query: query);
        results.value = page.items;
      } catch (err) {
        if (context.mounted) showErrorAlert(err);
      } finally {
        isLoading.value = false;
      }
    }

    void onChanged(String value) {
      debounce.value?.cancel();
      debounce.value = Timer(
        const Duration(milliseconds: 300),
        () => runSearch(value),
      );
    }

    Future<void> join(ChatRoomSearchHit room) async {
      final topic = '${room['topic'] ?? ''}';
      if (topic.isEmpty) return;
      joining.value = topic;
      try {
        // `members/me` is the joined affordance used everywhere else: the
        // backend turns it into a subscribe, which joins and then syncs.
        await ref
            .read(chatApiProvider)
            .post('/messager/chat/$topic/members/me');
        ref.invalidate(chatRoomJoinedProvider);
        ref.invalidate(chatRoomProvider(topic));
        ref.invalidate(chatRoomIdentityProvider(topic));
        if (context.mounted) {
          showSnackBar('chatJoinSuccess'.tr());
          Navigator.of(context).maybePop();
        }
      } catch (err) {
        if (context.mounted) showErrorAlert(err);
      } finally {
        joining.value = null;
      }
    }

    return AppScaffold(
      appBar: AppBar(title: Text('chatJoinByNumber'.tr())),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SolSpace.page,
              SolSpace.md,
              SolSpace.page,
              SolSpace.sm,
            ),
            child: TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: runSearch,
              decoration: InputDecoration(
                hintText: 'chatJoinByNumberHint'.tr(),
                prefixIcon: const Icon(Symbols.search, size: 20),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'clear'.tr(),
                        icon: const Icon(Symbols.close, size: 18),
                        onPressed: () {
                          controller.clear();
                          runSearch('');
                        },
                      ),
                isDense: true,
              ),
            ),
          ),
          if (isLoading.value)
            const Padding(
              padding: EdgeInsets.all(SolSpace.lg),
              child: Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (!hasSearched.value)
            const _SearchHint(
              icon: Symbols.group_search,
              message: 'chatJoinByNumberEmpty',
            )
          else if (results.value.isEmpty)
            const _SearchHint(
              icon: Symbols.search_off,
              message: 'chatJoinByNumberNoResult',
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: SolSpace.page,
                  vertical: SolSpace.sm,
                ),
                itemCount: results.value.length,
                separatorBuilder: (_, _) => const Gap(SolSpace.sm),
                itemBuilder: (context, index) {
                  final room = results.value[index];
                  final topic = '${room['topic'] ?? ''}';
                  final isMember = room['is_member'] == true;
                  return _RoomSearchTile(
                    room: room,
                    isJoining: joining.value == topic,
                    onJoin: isMember ? null : () => join(room),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RoomSearchTile extends StatelessWidget {
  final ChatRoomSearchHit room;
  final bool isJoining;
  final VoidCallback? onJoin;

  const _RoomSearchTile({
    required this.room,
    required this.isJoining,
    this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final public = room['public'] is Map
        ? Map<String, dynamic>.from(room['public'] as Map)
        : const <String, dynamic>{};
    final name = '${public['fn'] ?? ''}';
    final number = room['room_number'];
    final memberCount = room['member_count'] is num
        ? (room['member_count'] as num).toInt()
        : null;
    final maxMembers = room['max_members'] is num
        ? (room['max_members'] as num).toInt()
        : null;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(SolRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SolSpace.md,
          vertical: SolSpace.sm,
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.secondaryContainer,
              child: Icon(
                Symbols.group,
                size: 20,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const Gap(SolSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name.isEmpty ? 'chat'.tr() : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const Gap(SolSpace.xxs),
                  Text(
                    [
                      if (number != null) '${'chatRoomNumber'.tr()} $number',
                      if (memberCount != null)
                        maxMembers == null
                            ? '$memberCount'
                            : '$memberCount/$maxMembers',
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(SolSpace.sm),
            if (onJoin == null)
              Text(
                'chatJoinAlready'.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              FilledButton.tonalIcon(
                onPressed: isJoining ? null : onJoin,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                icon: isJoining
                    ? const SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Symbols.add, size: 18),
                label: Text('chatJoin'.tr()),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  final IconData icon;
  final String message;

  const _SearchHint({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
            const Gap(SolSpace.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ).tr(),
          ],
        ),
      ),
    );
  }
}
