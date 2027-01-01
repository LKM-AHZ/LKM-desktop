import 'package:island/discovery/models/explore_algorithm.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

extension ExploreAlgorithmPresentation on ExploreAlgorithm {
  String get description => switch (this) {
    ExploreAlgorithm.personalized => '优先你关注的板块与偏好话题',
    ExploreAlgorithm.top => '点赞与评论更多的讨论优先',
    ExploreAlgorithm.latest => '按发布时间从新到旧',
  };

  IconData get icon => switch (this) {
    ExploreAlgorithm.personalized => Symbols.auto_awesome,
    ExploreAlgorithm.top => Symbols.local_fire_department,
    ExploreAlgorithm.latest => Symbols.schedule,
  };
}

/// The three-way algorithm switch shown at the top of the mobile filter sheet.
class ExploreAlgorithmCard extends StatelessWidget {
  const ExploreAlgorithmCard({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExploreAlgorithm selected;
  final ValueChanged<ExploreAlgorithm> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6EB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE9D5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Symbols.tune, size: 16, color: ExplorePalette.brand600),
              SizedBox(width: 6),
              Text(
                '算法倾向',
                style: TextStyle(
                  color: ExplorePalette.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              Text(
                '切换后帖子流排序即时生效',
                style: TextStyle(color: ExplorePalette.muted, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ExploreAlgorithmSegmented(selected: selected, onSelected: onSelected),
        ],
      ),
    );
  }
}

/// Flat three-segment selector shared by the mobile filter sheet.
class ExploreAlgorithmSegmented extends StatelessWidget {
  const ExploreAlgorithmSegmented({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExploreAlgorithm selected;
  final ValueChanged<ExploreAlgorithm> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE0EBD9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final algorithm in ExploreAlgorithm.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: algorithm == selected,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('explore-algorithm-${algorithm.name}'),
                    onTap: () => onSelected(algorithm),
                    borderRadius: BorderRadius.circular(9),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: algorithm == selected
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: algorithm == selected
                            ? Border.all(color: const Color(0x1214231C))
                            : null,
                      ),
                      child: Text(
                        algorithm.label,
                        style: TextStyle(
                          color: algorithm == selected
                              ? ExplorePalette.brand
                              : ExplorePalette.ink2,
                          fontSize: 12.3,
                          fontWeight: algorithm == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Desktop filter trigger that opens the three algorithm tendencies.
class ExploreAlgorithmMenuButton extends StatelessWidget {
  const ExploreAlgorithmMenuButton({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExploreAlgorithm selected;
  final ValueChanged<ExploreAlgorithm> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ExploreAlgorithm>(
      key: const ValueKey('explore-algorithm-menu'),
      initialValue: selected,
      onSelected: onSelected,
      tooltip: '筛选 · 算法倾向',
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      color: ExplorePalette.surface,
      constraints: const BoxConstraints.tightFor(width: 314),
      offset: const Offset(0, 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0x1714231C)),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem<ExploreAlgorithm>(
          enabled: false,
          height: 34,
          padding: EdgeInsets.fromLTRB(15, 5, 15, 5),
          child: Text(
            '筛选 · 算法倾向',
            style: TextStyle(
              color: ExplorePalette.muted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final algorithm in ExploreAlgorithm.values)
          PopupMenuItem<ExploreAlgorithm>(
            key: ValueKey('explore-algorithm-option-${algorithm.name}'),
            value: algorithm,
            height: 65,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: _ExploreAlgorithmMenuRow(
              algorithm: algorithm,
              selected: algorithm == selected,
            ),
          ),
      ],
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x1714231C)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Symbols.tune,
                size: 16,
                color: ExplorePalette.brand600,
              ),
              const SizedBox(width: 5),
              Text(
                '筛选 · ${selected.label}',
                style: const TextStyle(
                  color: ExplorePalette.ink2,
                  fontSize: 12.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreAlgorithmMenuRow extends StatelessWidget {
  const _ExploreAlgorithmMenuRow({
    required this.algorithm,
    required this.selected,
  });

  final ExploreAlgorithm algorithm;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: selected ? ExplorePalette.brand50 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: selected ? ExplorePalette.brand : const Color(0xFFF0F2EC),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              algorithm.icon,
              size: 20,
              color: selected
                  ? const Color(0xFFD8F08F)
                  : ExplorePalette.brand600,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  algorithm.label,
                  style: const TextStyle(
                    color: ExplorePalette.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  algorithm.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExplorePalette.muted,
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? ExplorePalette.brand : Colors.transparent,
              border: selected
                  ? null
                  : Border.all(color: const Color(0xFFD5DDD4), width: 1.3),
            ),
            child: selected
                ? const Icon(Symbols.check, size: 14, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}
