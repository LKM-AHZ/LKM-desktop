import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/accounts/widgets/badge.dart';
import 'package:island/accounts/widgets/account/badge.dart';
import 'package:island/core/network.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/empty_state.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/shared/widgets/response.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// The badges the current account has earned (milestone badges are derived
/// server-side from level; `activated_at` marks the one in use).
final myBadgesProvider = FutureProvider.autoDispose<List<SnAccountBadge>>((
  ref,
) async {
  return ref.watch(accountNetworkClientProvider).accounts.getMyBadges();
});

class BadgeSelectionSheet extends ConsumerWidget {
  const BadgeSelectionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges = ref.watch(myBadgesProvider);
    final theme = Theme.of(context);

    return SheetScaffold(
      titleText: 'badges'.tr(),
      child: badges.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Symbols.military_tech,
              title: 'dataEmpty'.tr(),
              compact: true,
            );
          }
          final manifest = ref.watch(badgeManifestMapProvider);
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  'badgeInfoDescription'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final badge in items)
                _BadgeRow(badge: badge, manifest: manifest),
            ],
          );
        },
        error: (err, _) => ResponseErrorWidget(
          error: err,
          onRetry: () => ref.invalidate(myBadgesProvider),
        ),
        loading: () => const ResponseLoadingWidget(),
      ),
    );
  }
}

class _BadgeRow extends ConsumerStatefulWidget {
  final SnAccountBadge badge;
  final Map<String, BadgeManifestEntry> manifest;

  const _BadgeRow({required this.badge, required this.manifest});

  @override
  ConsumerState<_BadgeRow> createState() => _BadgeRowState();
}

class _BadgeRowState extends ConsumerState<_BadgeRow> {
  bool _busy = false;

  bool get _active => widget.badge.activatedAt != null;

  Future<void> _activate() async {
    if (_active || _busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(accountNetworkClientProvider)
          .accounts
          .activateBadge(widget.badge.id);
      ref.invalidate(myBadgesProvider);
      // 名字旁的展示徽章来自账户快照，重新拉一遍才会换掉。
      ref.invalidate(userInfoProvider);
      if (mounted) showSnackBar('badgeInUse'.tr());
    } catch (err) {
      if (mounted) showErrorAlert(err);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = getBadgeName(widget.badge, manifest: widget.manifest);
    final description = getBadgeDescription(
      widget.badge,
      manifest: widget.manifest,
    );
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: BadgeItem(badge: widget.badge, manifest: widget.manifest),
      title: Text(name),
      subtitle: description == null || description.isEmpty
          ? null
          : Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : _active
          ? Chip(
              label: Text('badgeInUse'.tr()),
              visualDensity: VisualDensity.compact,
            )
          : const Icon(Symbols.chevron_right),
      onTap: _active ? null : _activate,
    );
  }
}
