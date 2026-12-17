import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/core/api/admin_api.dart';

/// 机器人面板入口 + 原生概览（`GET /admin/bot/overview`）。
///
/// 完整的配置/日志/插件操作仍在内嵌面板里；这里只展示后台打开时的运行状态，
/// 面板不可用时给出明确降级提示。
class AdminBotTab extends ConsumerWidget {
  const AdminBotTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(adminBotOverviewProvider);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Symbols.smart_toy, size: 40),
                    const SizedBox(width: 12),
                    Text(
                      'adminMore.bot'.tr(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                overview.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Row(
                    children: [
                      Expanded(child: Text('$error')),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(adminBotOverviewProvider),
                        child: Text('adminReview.retry'.tr()),
                      ),
                    ],
                  ),
                  data: (data) => _Overview(overview: data),
                ),
                const SizedBox(height: 20),
                Text('adminMore.openBotPanelHint'.tr()),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          context.router.pushPath('/mini-apps/bot-panel'),
                      icon: const Icon(Symbols.open_in_new),
                      label: Text('adminMore.openBotPanel'.tr()),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => const _LiveLogsDialog(),
                      ),
                      icon: const Icon(Symbols.sensors),
                      label: Text('adminMore.liveLogsNative'.tr()),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _exportLogs(context, ref),
                      icon: const Icon(Symbols.download),
                      label: Text('adminMore.exportLogs'.tr()),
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
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final AdminBotOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!overview.configured) {
      return Text(
        'adminMore.botUnconfigured'.tr(),
        style: theme.textTheme.bodyMedium,
      );
    }
    if (!overview.available) {
      return Text(
        'adminMore.botUnavailable'.tr(),
        style: theme.textTheme.bodyMedium,
      );
    }
    final metrics = <(String, String)>[
      if (overview.version != null)
        ('adminMore.metric_version', overview.version!),
      if (overview.dashboardVersion != null)
        ('adminMore.metric_dashboard_version', overview.dashboardVersion!),
      if (overview.platformCount != null)
        ('adminMore.metric_platform_count', '${overview.platformCount}'),
      if (overview.providerCount != null)
        ('adminMore.metric_provider_count', '${overview.providerCount}'),
      if (overview.pluginCount != null)
        ('adminMore.metric_plugin_count', '${overview.pluginCount}'),
      if (overview.messageCount != null)
        ('adminMore.metric_message_count', '${overview.messageCount}'),
      if (overview.cpuPercent != null)
        (
          'adminMore.metric_cpu_percent',
          overview.cpuPercent!.toStringAsFixed(1),
        ),
      if (overview.memoryProcessMb != null)
        ('adminMore.metric_memory_process_mb', '${overview.memoryProcessMb}'),
      if (overview.memorySystemMb != null)
        ('adminMore.metric_memory_system_mb', '${overview.memorySystemMb}'),
      if (overview.threadCount != null)
        ('adminMore.metric_thread_count', '${overview.threadCount}'),
    ];
    return Wrap(
      spacing: 20,
      runSpacing: 10,
      children: [
        for (final (label, value) in metrics)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
      ],
    );
  }
}

Future<void> _exportLogs(BuildContext context, WidgetRef ref) async {
  try {
    final bytes = await ref.read(adminApiProvider).botExportLogs();
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/lkmbot-logs-${DateTime.now().millisecondsSinceEpoch}.zip',
    );
    await file.writeAsBytes(bytes);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('adminMore.logsExported'.tr(args: [file.path]))),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$error')));
  }
}

/// 实时日志：把 admin 代理的 SSE 流按行渲染，最多保留 500 行。
class _LiveLogsDialog extends ConsumerStatefulWidget {
  const _LiveLogsDialog();

  @override
  ConsumerState<_LiveLogsDialog> createState() => _LiveLogsDialogState();
}

class _LiveLogsDialogState extends ConsumerState<_LiveLogsDialog> {
  static const _maxLines = 500;
  final _lines = <String>[];
  final _scroll = ScrollController();
  StreamSubscription<List<int>>? _subscription;
  String _buffer = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final stream = await ref.read(adminApiProvider).botLogsLive();
      _subscription = stream.listen(
        _onChunk,
        onError: (Object error) {
          if (mounted) setState(() => _error = '$error');
        },
      );
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  void _onChunk(List<int> chunk) {
    _buffer += utf8.decode(chunk, allowMalformed: true);
    final parts = _buffer.split('\n');
    _buffer = parts.removeLast();
    var changed = false;
    for (final raw in parts) {
      final line = raw.trimRight();
      if (line.isEmpty || line.startsWith(':')) continue;
      final text = line.startsWith('data:')
          ? line.substring(5).trim()
          : line;
      if (text.isEmpty) continue;
      _lines.add(text);
      changed = true;
    }
    if (_lines.length > _maxLines) {
      _lines.removeRange(0, _lines.length - _maxLines);
    }
    if (changed && mounted) setState(() {});
    if (_scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('adminMore.liveLogsNative'.tr()),
      content: SizedBox(
        width: 620,
        height: 420,
        child: _error != null
            ? Text(_error!)
            : _lines.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                controller: _scroll,
                itemCount: _lines.length,
                itemBuilder: (context, index) => SelectableText(
                  _lines[index],
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('adminMore.close'.tr()),
        ),
      ],
    );
  }
}
