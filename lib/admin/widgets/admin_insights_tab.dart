import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/admin/widgets/admin_widgets.dart';

/// `/admin/analytics/*`, `/admin/points-report` and `/admin/user-dim`.
class AdminInsightsTab extends HookConsumerWidget {
  const AdminInsightsTab({super.key});

  static const _datasets = ['app_logs', 'event_failures', 'audit_logs'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataset = useState(_datasets.first);
    final dimQuery = useState('');
    final summary = ref.watch(adminAnalyticsSummaryProvider(dataset.value));
    final points = ref.watch(adminPointsReportProvider);
    final dim = ref.watch(
      adminDimProvider((page: 1, query: dimQuery.value)),
    );
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Row(
          children: [
            DropdownButton<String>(
              value: dataset.value,
              onChanged: (value) {
                if (value != null) dataset.value = value;
              },
              items: [
                for (final name in _datasets)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
            ),
            const Spacer(),
            IconButton(
              tooltip: 'refresh'.tr(),
              onPressed: () {
                ref.invalidate(adminAnalyticsSummaryProvider(dataset.value));
                ref.invalidate(adminPointsReportProvider);
                ref.invalidate(adminDimProvider);
              },
              icon: const Icon(Symbols.refresh_rounded),
            ),
          ],
        ),
        _Section(
          title: 'adminPanel.analyticsSummary'.tr(),
          child: summary.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => AdminErrorText(
              error: error,
              onRetry: () =>
                  ref.invalidate(adminAnalyticsSummaryProvider(dataset.value)),
            ),
            data: (rows) => rows.isEmpty
                ? Text('adminPanel.analyticsEmpty'.tr())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final row in rows.take(20))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            row.entries
                                .map((e) => '${e.key}: ${e.value}')
                                .join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        _Section(
          title: 'adminPanel.pointsReport'.tr(),
          child: points.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => AdminErrorText(
              error: error,
              onRetry: () => ref.invalidate(adminPointsReportProvider),
            ),
            data: (report) {
              if (report.isEmpty) {
                return Text('adminPanel.analyticsEmpty'.tr());
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'adminPanel.pointsTotalDelta'.tr(
                      args: ['${report['total_delta'] ?? 0}'],
                    ),
                  ),
                  Text(
                    'adminPanel.pointsTotalEntries'.tr(
                      args: ['${report['total_entries'] ?? 0}'],
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              );
            },
          ),
        ),
        _Section(
          title: 'adminPanel.userDim'.tr(),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'adminPanel.userDimSearch'.tr(),
                  prefixIcon: const Icon(Symbols.search),
                ),
                onSubmitted: (value) => dimQuery.value = value.trim(),
              ),
              const SizedBox(height: 8),
              dim.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => AdminErrorText(
                  error: error,
                  onRetry: () => ref.invalidate(adminDimProvider),
                ),
                data: (page) => page.items.isEmpty
                    ? Text('adminPanel.analyticsEmpty'.tr())
                    : Column(
                        children: [
                          for (final user in page.items)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                user.nickname == null ||
                                        user.nickname!.isEmpty
                                    ? user.username
                                    : '${user.nickname} (${user.username})',
                              ),
                              subtitle: Text(
                                [
                                  user.accountLevel,
                                  if (user.role != null &&
                                      user.role!.isNotEmpty)
                                    user.role!,
                                  if (user.isBanned) 'banned',
                                  if (user.isLocked) 'locked',
                                ].join(' · '),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
