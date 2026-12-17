import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/notification_api.dart';
import 'package:island/notifications/pods/notification.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';

/// i18n labels for the service's notification preference types.
const Map<String, String> _typeLabels = {
  'content_liked': 'notificationTypeContentLiked',
  'content_commented': 'notificationTypeContentCommented',
  'comment_replied': 'notificationTypeCommentReplied',
  'qa_answer_accepted': 'notificationTypeQaAccepted',
  'subscription_new_post': 'notificationTypeSubscriptionNewPost',
  'post_watch_activity': 'notificationTypePostWatchActivity',
  'project_invited': 'notificationTypeProjectInvited',
  'project_join_approved': 'notificationTypeProjectJoinApproved',
  'project_join_rejected': 'notificationTypeProjectJoinRejected',
  'project_member_removed': 'notificationTypeProjectMemberRemoved',
  'call_invited': 'notificationTypeChatInvited',
  'review_digest': 'notificationTypeReviewDigest',
};

/// Per-type push switches backed by `/notification/me/preferences`.
class NotificationPreferencesSheet extends HookConsumerWidget {
  const NotificationPreferencesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = useState<List<LkmNotificationPreference>?>(null);
    final busy = useState(false);
    final error = useState<String?>(null);

    Future<void> load() async {
      busy.value = true;
      error.value = null;
      try {
        final items = await ref.read(notificationApiProvider).preferences();
        if (context.mounted) preferences.value = items;
      } catch (failure) {
        if (context.mounted) error.value = '$failure';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    Future<void> save() async {
      final current = preferences.value;
      if (current == null || busy.value) return;
      busy.value = true;
      error.value = null;
      try {
        final updated = await ref.read(notificationApiProvider).setPreferences({
          for (final item in current) item.type: item.enabled,
        });
        if (!context.mounted) return;
        preferences.value = updated;
        showSnackBar('settingsSaved'.tr());
      } catch (failure) {
        if (context.mounted) error.value = '$failure';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    void toggle(LkmNotificationPreference item, bool enabled) {
      final current = preferences.value;
      if (current == null) return;
      preferences.value = [
        for (final entry in current)
          entry.type == item.type ? entry.copyWith(enabled: enabled) : entry,
      ];
    }

    final items = preferences.value ?? const <LkmNotificationPreference>[];

    return SheetScaffold(
      titleText: 'notificationPreferences'.tr(),
      heightFactor: 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (busy.value && preferences.value == null)
            const LinearProgressIndicator(),
          if (error.value != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      error.value!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(onPressed: load, child: Text('retry'.tr())),
                ],
              ),
            ),
          Expanded(
            child: preferences.value == null
                ? Center(
                    child: busy.value
                        ? const CircularProgressIndicator()
                        : Text('failedToLoad'.tr()),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(
                          'notificationPreferencesDescription'.tr(),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                      for (final item in items)
                        SwitchListTile(
                          secondary: const Icon(Symbols.notifications),
                          title: Text(
                            _typeLabels[item.type] != null
                                ? _typeLabels[item.type]!.tr()
                                : item.type,
                          ),
                          value: item.enabled,
                          onChanged: busy.value
                              ? null
                              : (enabled) => toggle(item, enabled),
                        ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton(
                onPressed:
                    preferences.value == null || busy.value ? null : save,
                child: Text('save'.tr()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
