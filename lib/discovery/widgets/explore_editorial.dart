import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Flat guest notice between two hairlines. No box, no tinted card, no radius.
class ExploreGuestStrip extends StatelessWidget {
  const ExploreGuestStrip({
    super.key,
    required this.onLogin,
    required this.onDismiss,
    this.compact = false,
  });

  final VoidCallback onLogin;
  final VoidCallback onDismiss;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 8 : 9),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: ExplorePalette.line, width: 1),
          bottom: BorderSide(color: ExplorePalette.line, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Symbols.eco, size: 18, color: ExplorePalette.brand500),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: compact
                ? const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '访客模式',
                        style: TextStyle(
                          color: ExplorePalette.brand,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '登录后解锁「已订阅」「好友圈」',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF62746A),
                          fontSize: 10.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  )
                : Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: '你正在以访客身份浏览  ',
                          style: TextStyle(
                            color: ExplorePalette.brand,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.3,
                          ),
                        ),
                        TextSpan(
                          text: '登录后解锁「已订阅」「好友圈」，还能发帖、收藏和参与讨论',
                          style: TextStyle(
                            color: const Color(0xFF62746A),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Material(
            color: ExplorePalette.brand,
            borderRadius: BorderRadius.circular(9),
            child: InkWell(
              onTap: onLogin,
              borderRadius: BorderRadius.circular(9),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 12,
                  vertical: compact ? 6 : 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      compact ? '登录' : '登录 / 注册',
                      style: const TextStyle(
                        color: Color(0xFFF7FFF4),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Symbols.arrow_forward,
                      size: 13,
                      color: Color(0xFFF7FFF4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 2),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'close'.tr(),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Symbols.close,
                size: 15,
                color: Color(0xFF8B9A91),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Chosen flat editorial treatment for「本周精选」.
///
/// No dark card, radius or shadow: a deep-green heavy headline with a lime
/// highlighter on “AI”, plus a dark-green planet in concentric orbits on the
/// right. It stays the first visual anchor without being boxed.
class ExploreEditorialHero extends StatelessWidget {
  const ExploreEditorialHero({
    super.key,
    required this.item,
    required this.onTap,
    this.compact = false,
  });

  final LkmContentItem item;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final readingMinutes = (item.content.length / 400).ceil().clamp(1, 30);
    final reading = '$readingMinutes 分钟阅读';
    final excerpt = item.excerpt.trim().isNotEmpty
        ? item.excerpt.trim()
        : item.content.replaceAll(RegExp(r'<[^>]+>'), ' ').trim();
    final author = item.authorName.trim().isEmpty
        ? '编辑部'
        : item.authorName.trim();

    return Container(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.fromLTRB(0, compact ? 15 : 22, 0, compact ? 17 : 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x57E8F3DC), Color(0x00F3F5EF)],
        ),
        border: Border(
          bottom: BorderSide(color: ExplorePalette.line, width: 1),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _EditorialDotsPainter(compact)),
            ),
          ),
          if (!compact)
            const Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 280,
              child: _PlanetArt(compact: false),
            ),
          if (compact)
            const Positioned(
              right: 0,
              top: 0,
              width: 190,
              height: 158,
              child: _PlanetArt(compact: true),
            ),
          Padding(
            padding: EdgeInsets.only(right: compact ? 16 : 270),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: compact ? 24 : 26,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: ExplorePalette.brand,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x59143428),
                        blurRadius: 14,
                        offset: Offset(0, 7),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.auto_awesome,
                        size: 12,
                        color: ExplorePalette.lime,
                      ),
                      SizedBox(width: 5),
                      Text(
                        '本周精选 · 跨学科',
                        style: TextStyle(
                          color: Color(0xFFF0FFD0),
                          fontSize: 10.2,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .5,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 9 : 12),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      color: ExplorePalette.brand,
                      fontSize: compact ? 22 : 29,
                      fontWeight: FontWeight.w800,
                      height: 1.38,
                      letterSpacing: compact ? -0.55 : -0.95,
                    ),
                    children: [
                      const TextSpan(text: '当 '),
                      const TextSpan(
                        text: 'AI',
                        style: TextStyle(
                          backgroundColor: ExplorePalette.lime,
                          color: ExplorePalette.brand,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: compact
                            ? ' 走进实验室：\n下一代科研协作会是什么样？'
                            : ' 走进实验室：\n下一代科研协作会是什么样？',
                      ),
                    ],
                  ),
                ),
                if (!compact && excerpt.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF5C6F64),
                      fontSize: 13,
                      height: 1.65,
                    ),
                  ),
                ],
                SizedBox(height: compact ? 11 : 13),
                Row(
                  children: [
                    Container(
                      width: compact ? 22 : 24,
                      height: compact ? 22 : 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ExplorePalette.avatarFor(author),
                      ),
                      child: Text(
                        author.characters.first,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 9 : 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '$author  ·  $reading',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF53675C),
                          fontSize: compact ? 10.5 : 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: compact ? 14 : 16,
            bottom: compact ? 13 : 14,
            child: Material(
              color: compact ? ExplorePalette.brand : Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: ExplorePalette.cardBorder),
              ),
              elevation: 0,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: compact ? 32 : 36,
                  height: compact ? 32 : 36,
                  child: Icon(
                    Symbols.arrow_outward,
                    size: compact ? 16 : 17,
                    color: compact ? ExplorePalette.lime : ExplorePalette.brand,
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

class _EditorialDotsPainter extends CustomPainter {
  const _EditorialDotsPainter(this.compact);
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ExplorePalette.brand.withValues(alpha: 0.08);
    const step = 13.0;
    for (double y = 0; y < size.height; y += step) {
      for (
        double x = size.width * (compact ? 0.55 : 0.5);
        x < size.width;
        x += step
      ) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EditorialDotsPainter oldDelegate) =>
      oldDelegate.compact != compact;
}

class _PlanetArt extends StatelessWidget {
  const _PlanetArt({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -34,
            top: -46,
            child: _ring(170, const Color(0x1A0F3B2E), dashed: false),
          ),
          Positioned(
            right: -9,
            top: -21,
            child: _ring(120, const Color(0x2E0F3B2E), dashed: true),
          ),
          Positioned(
            right: 13,
            top: 1,
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  radius: .9,
                  colors: [
                    Color(0xFFE8F7BF),
                    Color(0x8FC7E186),
                    Color(0x2EADD381),
                  ],
                ),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0x2E2F7D62), width: 1),
                ),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 13,
                height: 13,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: ExplorePalette.brand,
                ),
              ),
            ),
          ),
          Positioned(
            right: 44,
            top: 74,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF2D7A60),
              ),
            ),
          ),
        ],
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: 8,
          top: -28,
          child: _ring(230, const Color(0x240F3B2E), dashed: false),
        ),
        Positioned(
          right: 37,
          top: 1,
          child: _ring(172, const Color(0x3D0F3B2E), dashed: true),
        ),
        Positioned(
          right: 61,
          top: 25,
          child: Container(
            width: 124,
            height: 124,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment(-0.32, -0.42),
                radius: .95,
                colors: [
                  Color(0xFF2B7D5F),
                  Color(0xFF17543F),
                  Color(0xFF0F3B2E),
                ],
                stops: [0, .42, .74],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x8C0F3B2E),
                  blurRadius: 34,
                  offset: Offset(0, 22),
                ),
              ],
            ),
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ExplorePalette.lime,
                boxShadow: [
                  BoxShadow(color: Color(0x99D8F08F), blurRadius: 22),
                ],
              ),
            ),
          ),
        ),
        ..._dots(),
        _chip('AI × 生物学', Symbols.auto_awesome, top: 23, right: 148),
        _chip('计算 × 设计', Symbols.tag, top: 111, right: 6),
        _chip('开放科学', Symbols.eco, top: 116, right: 176, faded: true),
        Positioned(right: 40, top: 4, child: _dot(7, const Color(0xFF1E6B52))),
        Positioned(right: 8, top: 61, child: _dot(5, const Color(0xFF2D7A60))),
      ],
    );
  }

  List<Widget> _dots() => const [];

  Widget _ring(double size, Color color, {required bool dashed}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1),
      ),
    );
  }

  Widget _dot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: const [BoxShadow(color: Color(0x6BD8F08F), spreadRadius: 3)],
      ),
    );
  }

  Widget _chip(
    String label,
    IconData icon, {
    required double top,
    required double right,
    bool faded = false,
  }) {
    return Positioned(
      right: right,
      top: top,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: faded ? const Color(0xB8FFFFFF) : const Color(0xE6FFFFFF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x1A0F3B2E)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x45123428),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: ExplorePalette.brand500),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: ExplorePalette.brand,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
