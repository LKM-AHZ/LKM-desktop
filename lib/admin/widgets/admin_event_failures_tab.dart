import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/admin/widgets/admin_widgets.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/shared/widgets/alert.dart';

/// `/admin/event-failures`: archived events with a 2FA-gated replay.
class AdminEventFailuresTab extends ConsumerWidget {
  const AdminEventFailuresTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminEventFailuresProvider);

    Future<void> replay(AdminEventFailure item) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            'adminPanel.eventFailureReplayConfirm'.tr(args: [item.eventId]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('adminPanel.eventFailureReplay'.tr()),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        await runAdminAction(
          context,
          ref,
          () => ref.read(adminApiProvider).replayEventFailure(item.id),
        );
        ref.invalidate(adminEventFailuresProvider);
      } on ApiException catch (error) {
        if (context.mounted) showSnackBar(error.message);
      }
    }

    return items.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: AdminErrorText(
          error: error,
          onRetry: () => ref.invalidate(adminEventFailuresProvider),
        ),
      ),
      data: (rows) => rows.isEmpty
          ? Center(child: Text('adminPanel.eventFailureEmpty'.tr()))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = rows[index];
                return Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.routingKey,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text(
                                'adminPanel.eventFailureAttempts'.tr(
                                  args: ['${item.attemptCount}'],
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            if (!item.replayed)
                              TextButton(
                                onPressed: () => replay(item),
                                child: Text(
                                  'adminPanel.eventFailureReplay'.tr(),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  'adminPanel.eventFailureReplayed'.tr(),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelSmall,
                                ),
                              ),
                          ],
                        ),
                        Text(
                          item.reason,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
