import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/theme.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:island/shared/widgets/content/cloud_files.dart';

/// The desktop shell's compact, shared navigation header.
class WorkbenchHeader extends StatelessWidget {
  const WorkbenchHeader({
    super.key,
    required this.title,
    required this.onSearch,
    required this.onAccount,
    required this.onSettings,
    this.avatarUrl,
    this.fallbackName,
  });

  final String title;
  final String? avatarUrl;
  final String? fallbackName;
  final VoidCallback onSearch;
  final VoidCallback onAccount;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);
    return Material(
      color: colors.rail,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (constraints.maxWidth > 640)
                          TextSpan(
                            text: '${'workbench.community'.tr()}  /  ',
                            style: TextStyle(color: colors.muted),
                          ),
                        TextSpan(text: title),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: constraints.maxWidth > 640 ? 280 : 160,
                  child: OutlinedButton.icon(
                    onPressed: onSearch,
                    icon: const Icon(Symbols.search, size: 17),
                    label: Text(
                      'workbench.search'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SolRadius.sm),
                      ),
                      side: BorderSide(color: colors.line),
                      alignment: Alignment.centerLeft,
                      foregroundColor: colors.muted,
                      backgroundColor: colors.panel,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'settings'.tr(),
                  onPressed: onSettings,
                  icon: const Icon(Symbols.settings, size: 20),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: onAccount,
                  child: avatarUrl != null || fallbackName != null
                      ? ProfilePictureWidget(
                          imageUrl: avatarUrl,
                          fallbackName: fallbackName,
                          radius: 13,
                        )
                      : Text('login'.tr()),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class WorkbenchBrand extends StatelessWidget {
  const WorkbenchBrand({super.key, required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    return SizedBox(
      width: expanded ? 228 : 80,
      height: 84,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: expanded ? 20 : 22),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WorkbenchPalette.hero,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Symbols.wb_sunny,
                size: 23,
                color: WorkbenchPalette.mint,
              ),
            ),
            if (expanded) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phientist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Phientist Community',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        height: 1.1,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
