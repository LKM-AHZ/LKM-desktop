import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One post in the chosen 方案 B「留白分隔」stream.
///
/// No surface, radius or shadow: posts sit directly on the page ground and
/// are separated by a single hairline. The tile is used on both desktop and
/// mobile; only spacing and the avatar/text scale change on narrow widths.
class ExplorePostTile extends StatelessWidget {
  const ExplorePostTile({
    super.key,
    required this.item,
    required this.boardTitle,
    required this.onTap,
    this.compact = false,
    this.showDivider = true,
  });

  final LkmContentItem item;
  final String? boardTitle;
  final VoidCallback onTap;
  final bool compact;
  final bool showDivider;

  static const _typeLabels = <String, String>{
    'discussion': '讨论',
    'column_post': '专栏',
    'column': '专栏',
    'blog_post': '随笔',
    'blog': '随笔',
    'article': '文章',
    'qa': '问答',
  };

  Color _typeColor() => switch (item.contentType) {
    'column_post' || 'column' => ExplorePalette.violet,
    'blog_post' || 'blog' => ExplorePalette.blue,
    'qa' => ExplorePalette.amber,
    _ => ExplorePalette.brand600,
  };

  String _relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.isNegative || diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
    if (diff.inDays < 1) return '${diff.inHours} 小时前';
    if (diff.inDays < 7) return '${diff.inDays} 天前';
    return '${date.month} 月 ${date.day} 日';
  }

  @override
  Widget build(BuildContext context) {
    final name = item.authorName.trim().isEmpty
        ? '匿名用户'
        : item.authorName.trim();
    final tags = item.tags
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final board = boardTitle?.trim();
    final hasBoard = board != null && board.isNotEmpty;
    final excerpt = item.excerpt.trim().isNotEmpty
        ? item.excerpt.trim()
        : item.content.replaceAll(RegExp(r'<[^>]+>'), ' ').trim();

    final avatarSize = compact ? 32.0 : 36.0;
    final titleSize = compact ? 16.5 : 17.5;
    final horizontal = compact ? 0.0 : 2.0;
    final vertical = compact ? 14.0 : 17.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              vertical,
              horizontal,
              compact ? 15 : 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ExplorePalette.avatarFor(name),
                      ),
                      child: Text(
                        name.characters.first,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: avatarSize * 0.36,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 9 : 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ExplorePalette.ink,
                              fontSize: compact ? 13 : 13.5,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _relativeTime(item.createdAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ExplorePalette.muted,
                              fontSize: 11.3,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _typeLabels[item.contentType] ?? item.contentType,
                      style: TextStyle(
                        color: _typeColor(),
                        fontSize: compact ? 10.8 : 11.3,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 10 : 11),
                Text(
                  item.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ExplorePalette.ink,
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    height: 1.48,
                    letterSpacing: -0.25,
                  ),
                ),
                if (excerpt.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF5D6F65),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],
                const SizedBox(height: 11),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 2,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (hasBoard)
                            Container(
                              margin: const EdgeInsets.only(right: 3),
                              height: 26,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xB8E4EFE7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Symbols.category,
                                    size: 13,
                                    color: ExplorePalette.brand600,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      board,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ExplorePalette.brand600,
                                        fontSize: 11.3,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          for (final tag in tags.take(3))
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 3,
                              ),
                              child: Text(
                                '#$tag',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF72827A),
                                  fontSize: 11.3,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    _ActionGlyph(
                      icon: Symbols.chat_bubble_outline,
                      label: '${item.commentCount}',
                    ),
                    _ActionGlyph(
                      icon: Symbols.favorite_border,
                      label: '${item.likeCount}',
                    ),
                    const _ActionGlyph(
                      icon: Symbols.bookmark_border,
                      label: '',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: Container(height: 1, color: ExplorePalette.line),
          ),
      ],
    );
  }
}

class _ActionGlyph extends StatelessWidget {
  const _ActionGlyph({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF6E7E76)),
          if (label.isNotEmpty) ...[
            const SizedBox(width: 3),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6E7E76),
                fontSize: 10.8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
