import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/theme.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Direct destinations, kept compact so community content stays above the fold.
class HomeNavigation extends StatelessWidget {
  const HomeNavigation({super.key, required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final width =
            (constraints.maxWidth - SolSpace.sm * (columns - 1)) / columns;
        return Wrap(
          key: const Key('home-navigation'),
          spacing: SolSpace.sm,
          runSpacing: SolSpace.sm,
          children: [
            for (final (kind, icon) in [
              ('questions', Symbols.question_answer),
              ('columns', Symbols.auto_stories),
              ('projects', Symbols.rocket_launch),
              ('competitions', Symbols.emoji_events),
            ])
              SizedBox(
                width: width,
                child: Material(
                  color: colors.soft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SolRadius.sm),
                    side: BorderSide(color: colors.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('home-shortcut-$kind'),
                    onTap: () => onOpen(kind),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: SolSpace.control,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(SolSpace.md),
                        child: Row(
                          children: [
                            Icon(icon, color: colors.accent, size: 20),
                            const SizedBox(width: SolSpace.sm),
                            Expanded(
                              child: Text(
                                'home.shortcutTitle.$kind'.tr(),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: SolSpace.sm),
                            Icon(
                              Symbols.chevron_right,
                              color: colors.muted,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
