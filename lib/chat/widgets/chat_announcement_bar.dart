import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// The room announcement, shown above the timeline.
///
/// Collapsed to a single line by default so it never crowds the messages;
/// tapping expands the full text. Managers get an edit affordance that jumps
/// to the room settings, where the announcement is edited.
class ChatAnnouncementBar extends HookConsumerWidget {
  final SnChatRoom room;
  final String roomId;
  final VoidCallback? onEdit;

  const ChatAnnouncementBar({
    super.key,
    required this.room,
    required this.roomId,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcement = room.announcement;
    final isExpanded = useState(false);
    if (announcement == null || announcement.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final isMultiline = announcement.contains('\n') || announcement.length > 60;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: SolSpace.md,
        vertical: SolSpace.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: SolSpace.md,
        vertical: SolSpace.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(SolRadius.md),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(SolRadius.md),
        onTap: isMultiline ? () => isExpanded.value = !isExpanded.value : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Symbols.campaign,
              size: 18,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const Gap(SolSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'chatAnnouncement'.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(SolSpace.xxs),
                  Text(
                    announcement,
                    maxLines: isExpanded.value ? null : 1,
                    overflow: isExpanded.value
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (isMultiline)
              Icon(
                isExpanded.value ? Symbols.expand_less : Symbols.expand_more,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Symbols.edit, size: 16),
                visualDensity: VisualDensity.compact,
                tooltip: 'edit'.tr(),
                onPressed: onEdit,
              ),
          ],
        ),
      ),
    );
  }
}
