import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/admin/widgets/admin_widgets.dart';
import 'package:island/admin/widgets/admin_workspace.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/theme.dart';

class AdminUsersTab extends HookConsumerWidget {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final search = useTextEditingController();
    final keyword = useState('');
    final pii = useState(false);
    final page = useState(1);
    final query = (page: page.value, keyword: keyword.value, pii: pii.value);
    final result = ref.watch(adminUsersProvider(query));
    void submit() {
      page.value = 1;
      keyword.value = search.text.trim();
      ref.invalidate(adminUsersProvider);
    }

    return Padding(
      padding: const EdgeInsets.all(SolSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: SolSpace.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'adminMore.users'.tr(),
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: SolSpace.xs),
                      Text(
                        'adminUi.usersHint'.tr(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'refresh'.tr(),
                  onPressed: () => ref.invalidate(adminUsersProvider(query)),
                  icon: const Icon(Symbols.refresh),
                ),
              ],
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(SolSpace.lg),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final field = TextField(
                    controller: search,
                    onSubmitted: (_) => submit(),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'adminMore.searchUsers'.tr(),
                      prefixIcon: const Icon(Symbols.search, size: 20),
                      suffixIcon: IconButton(
                        tooltip: 'search'.tr(),
                        onPressed: submit,
                        icon: const Icon(Symbols.arrow_forward, size: 20),
                      ),
                    ),
                  );
                  final toggle = SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'adminMore.pii'.tr(),
                      style: theme.textTheme.bodySmall,
                    ),
                    value: pii.value,
                    onChanged: (value) {
                      page.value = 1;
                      pii.value = value;
                    },
                  );
                  if (constraints.maxWidth < 620) {
                    return Column(
                      children: [
                        field,
                        const SizedBox(height: SolSpace.sm),
                        toggle,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: SolSpace.xxl),
                      SizedBox(width: 240, child: toggle),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: SolSpace.lg),
          Expanded(
            child: result.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => AdminErrorText(
                error: error,
                onRetry: () => ref.invalidate(adminUsersProvider(query)),
              ),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: SolSpace.md),
                    child: Text(
                      'adminUi.userCount'.tr(args: ['${data.total}']),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: data.items.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.person_search,
                                  size: 40,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: SolSpace.md),
                                Text('adminMore.empty'.tr()),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: data.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: SolSpace.sm),
                            itemBuilder: (context, index) => _UserCard(
                              user: data.items[index],
                              showPii: pii.value,
                            ),
                          ),
                  ),
                  AdminPager(
                    page: data.page,
                    pages: data.pages,
                    onPage: (value) => page.value = value,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.showPii});
  final AdminUser user;
  final bool showPii;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(SolSpace.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 540;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: SolSpace.sm,
                  runSpacing: SolSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(user.username, style: theme.textTheme.titleSmall),
                    AdminStatusBadge(label: 'adminUi.level_${user.level}'.tr()),
                  ],
                ),
                const SizedBox(height: SolSpace.xs),
                Text(
                  user.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: SolSpace.xs),
                Text(
                  'adminUi.joined'.tr(args: [adminDate(user.createdAt)]),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (showPii && user.email != null)
                  Text(user.email!, style: theme.textTheme.bodySmall),
                if (showPii && user.phone != null)
                  Text(user.phone!, style: theme.textTheme.bodySmall),
              ],
            );
            final actions = Wrap(
              spacing: SolSpace.sm,
              runSpacing: SolSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AdminStatusBadge(
                  label:
                      (user.locked ? 'adminMore.locked' : 'adminMore.unlocked')
                          .tr(),
                  warning: user.locked,
                ),
                OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _UserRolesDialog(user: user),
                  ),
                  icon: const Icon(Symbols.manage_accounts, size: 18),
                  label: Text('adminMore.roles'.tr()),
                ),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(
                        user.username.isEmpty
                            ? '?'
                            : user.username.characters.first,
                      ),
                    ),
                    const SizedBox(width: SolSpace.md),
                    Expanded(child: details),
                    if (!compact) ...[
                      const SizedBox(width: SolSpace.lg),
                      actions,
                    ],
                  ],
                ),
                if (compact) ...[const SizedBox(height: SolSpace.md), actions],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _UserRolesDialog extends HookConsumerWidget {
  const _UserRolesDialog({required this.user});
  final AdminUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final revision = useState(0);
    final busy = useState(false);
    final picked = useState<String?>(null);
    final future = useMemoized(() async {
      final api = ref.read(adminApiProvider);
      final all = await api.assignableRoles();
      final mine = await api.userRoles(user.id);
      return (all, mine.toSet());
    }, [user.id, revision.value]);

    Future<void> change(String role, {required bool assign}) async {
      if (busy.value) return;
      busy.value = true;
      try {
        final saved = await runAdminAction(context, ref, () async {
          final api = ref.read(adminApiProvider);
          if (assign) {
            await api.assignRole(user.id, role);
          } else {
            await api.revokeRole(user.id, role);
          }
          return true;
        });
        if (context.mounted && saved == true) {
          picked.value = null;
          revision.value++;
          ref.invalidate(adminUsersProvider);
          ref.invalidate(adminRecentUsersProvider);
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('$error')));
        }
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return AlertDialog(
      title: Row(
        children: [
          Icon(Symbols.manage_accounts, color: colors.primary),
          const SizedBox(width: SolSpace.md),
          Expanded(child: Text('adminUi.manageRoles'.tr())),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user.username, style: theme.textTheme.titleMedium),
              const SizedBox(height: SolSpace.xs),
              Text(
                'adminUi.rolesHint'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SolSpace.xxl),
              FutureBuilder(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return AdminErrorText(
                      error: snapshot.error!,
                      onRetry: () => revision.value++,
                    );
                  }
                  final data = snapshot.data;
                  if (data == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final (all, mine) = data;
                  final remaining = all
                      .where((role) => !mine.contains(role))
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'adminUi.assignedRoles'.tr(),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: SolSpace.sm),
                      if (mine.isEmpty)
                        Text('adminMore.noRoles'.tr())
                      else
                        Wrap(
                          spacing: SolSpace.sm,
                          runSpacing: SolSpace.sm,
                          children: [
                            for (final role in mine)
                              Tooltip(
                                message: role,
                                child: InputChip(
                                  label: Text(adminRoleLabel(role)),
                                  avatar: const Icon(
                                    Symbols.verified_user,
                                    size: 16,
                                  ),
                                  onDeleted: busy.value
                                      ? null
                                      : () => change(role, assign: false),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: SolSpace.xxl),
                      if (remaining.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          key: ValueKey(revision.value),
                          initialValue: picked.value,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'adminMore.addRole'.tr(),
                            prefixIcon: const Icon(
                              Symbols.add_moderator,
                              size: 20,
                            ),
                          ),
                          items: [
                            for (final role in remaining)
                              DropdownMenuItem(
                                value: role,
                                child: Text(adminRoleLabel(role)),
                              ),
                          ],
                          onChanged: busy.value
                              ? null
                              : (value) => picked.value = value,
                        ),
                        const SizedBox(height: SolSpace.md),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: busy.value || picked.value == null
                                ? null
                                : () => change(picked.value!, assign: true),
                            icon: busy.value
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Symbols.add, size: 18),
                            label: Text('adminMore.addRole'.tr()),
                          ),
                        ),
                      ] else
                        Text('adminMore.noMoreRoles'.tr()),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy.value ? null : () => Navigator.of(context).pop(),
          child: Text('adminMore.close'.tr()),
        ),
      ],
    );
  }
}

class AdminAdmissionTab extends HookConsumerWidget {
  const AdminAdmissionTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = useState(false);
    final error = useState<Object?>(null);
    final result = ref.watch(adminAdmissionProvider);

    Future<void> decide(AdmissionUser user, bool approve) async {
      if (busy.value) return;
      final api = ref.read(adminApiProvider);
      busy.value = true;
      error.value = null;
      try {
        final reason = await showDialog<String>(
          context: context,
          builder: (_) =>
              _AdmissionDecisionDialog(user: user, approve: approve),
        );
        if (reason == null || !context.mounted) return;
        final saved = await runAdminAction(
          context,
          ref,
          () => api.decideAdmission(user.id, approve: approve, reason: reason),
        );
        if (saved == null || !context.mounted) return;
        ref.invalidate(adminAdmissionProvider);
        ref.invalidate(adminUsersProvider);
        ref.invalidate(adminRecentUsersProvider);
        ref.invalidate(adminReviewSummaryProvider);
      } catch (e) {
        if (context.mounted) error.value = e;
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Column(
      children: [
        ListTile(
          title: Text('adminMore.admission'.tr()),
          trailing: IconButton(
            onPressed: busy.value
                ? null
                : () => ref.invalidate(adminAdmissionProvider),
            icon: const Icon(Symbols.refresh),
          ),
        ),
        if (busy.value) const LinearProgressIndicator(),
        if (error.value != null) AdminErrorText(error: error.value!),
        Expanded(
          child: result.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => AdminErrorText(
              error: e,
              onRetry: () => ref.invalidate(adminAdmissionProvider),
            ),
            data: (items) => items.isEmpty
                ? Center(child: Text('adminMore.empty'.tr()))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final user = items[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.username,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SelectableText(
                                [
                                  user.id,
                                  if (user.email != null) user.email!,
                                  if (user.appliedAt != null)
                                    adminDate(user.appliedAt!),
                                  if (user.reason != null) user.reason!,
                                ].join('\n'),
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  FilledButton(
                                    onPressed: busy.value
                                        ? null
                                        : () => decide(user, true),
                                    child: Text('adminMore.approve'.tr()),
                                  ),
                                  TextButton(
                                    onPressed: busy.value
                                        ? null
                                        : () => decide(user, false),
                                    child: Text('adminMore.reject'.tr()),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _AdmissionDecisionDialog extends HookWidget {
  const _AdmissionDecisionDialog({required this.user, required this.approve});
  final AdmissionUser user;
  final bool approve;
  @override
  Widget build(BuildContext context) {
    final reason = useTextEditingController();
    useListenable(reason);
    return AlertDialog(
      title: Text((approve ? 'adminMore.approve' : 'adminMore.reject').tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user.username),
            if (!approve)
              TextField(
                controller: reason,
                maxLength: 500,
                maxLines: 3,
                decoration: InputDecoration(labelText: 'adminMore.reason'.tr()),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('cancel'.tr()),
        ),
        FilledButton(
          onPressed: !approve && reason.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, reason.text.trim()),
          child: Text(
            (approve ? 'adminMore.approve' : 'adminMore.reject').tr(),
          ),
        ),
      ],
    );
  }
}
