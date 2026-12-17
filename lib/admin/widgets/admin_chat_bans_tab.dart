import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/admin/widgets/admin_widgets.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/shared/widgets/alert.dart';

/// `/admin/chat/bans`: active chat bans with a 2FA-gated lift.
class AdminChatBansTab extends ConsumerWidget {
  const AdminChatBansTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminChatBansProvider);

    Future<void> lift(AdminChatBan ban) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            'adminPanel.chatBanLiftConfirm'.tr(args: [ban.username]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('adminPanel.chatBanLift'.tr()),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        await runAdminAction(
          context,
          ref,
          () => ref.read(adminApiProvider).liftChatBan(ban.userId),
        );
        ref.invalidate(adminChatBansProvider);
      } on ApiException catch (error) {
        if (context.mounted) showSnackBar(error.message);
      }
    }

    return items.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: AdminErrorText(
          error: error,
          onRetry: () => ref.invalidate(adminChatBansProvider),
        ),
      ),
      data: (rows) => rows.isEmpty
          ? Center(child: Text('adminPanel.chatBanEmpty'.tr()))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final ban = rows[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Symbols.block),
                    title: Text(
                      ban.nickname == null || ban.nickname!.isEmpty
                          ? ban.username
                          : '${ban.nickname} (${ban.username})',
                    ),
                    subtitle: Text(
                      [
                        if (ban.reason.isNotEmpty) ban.reason,
                        if (ban.bannedUntil != null)
                          'adminPanel.chatBanUntil'.tr(
                            args: [ban.bannedUntil!],
                          ),
                      ].join(' · '),
                    ),
                    trailing: ban.active
                        ? TextButton(
                            onPressed: () => lift(ban),
                            child: Text('adminPanel.chatBanLift'.tr()),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}
