import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// 机器人面板已迁入 webf 小程序；后台只保留入口，UI 不再在本仓库复制一份。
class AdminBotTab extends StatelessWidget {
  const AdminBotTab({super.key});

  @override
  Widget build(BuildContext context) {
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
