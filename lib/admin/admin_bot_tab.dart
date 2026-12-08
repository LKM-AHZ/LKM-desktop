import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:island/admin/admin_pod.dart';
import 'package:island/core/api/admin_models.dart';
import 'package:island/core/api/api_providers.dart';

/// 机器人面板已迁入 webf 小程序；后台只保留入口，UI 不再在本仓库复制一份。
///
/// 原生 WebF 经回环 HTTP 加载面板产物（见 mini_app_bundle_server.dart）。
/// 保留浏览器打开作为兜底入口，引擎/网络异常时仍可编辑。
class AdminBotTab extends ConsumerWidget {
  const AdminBotTab({super.key});

  Future<void> _openInBrowser(BuildContext context, WidgetRef ref) async {
    try {
      final ticket = await ref.read(adminApiProvider).botTicket();
      final server = ref.read(lkmServerUrlProvider);
      final uri = adminBotPanelUri(server, ticket, '/');
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('launch failed');
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('adminMore.openFailed'.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Symbols.smart_toy, size: 48),
                const SizedBox(height: 16),
                Text(
                  'adminMore.bot'.tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'adminMore.openBotPanelHint'.tr(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () =>
                      context.router.pushPath('/mini-apps/bot-panel'),
                  icon: const Icon(Symbols.open_in_new),
                  label: Text('adminMore.openBotPanel'.tr()),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _openInBrowser(context, ref),
                  icon: const Icon(Symbols.open_in_browser),
                  label: Text('adminMore.editInBrowser'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
