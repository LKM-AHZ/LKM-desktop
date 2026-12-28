import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The three kinds of content the workbench create action can start.
enum CreateContentKind { post, article, blog }

extension CreateContentKindLabel on CreateContentKind {
  String get label => switch (this) {
    CreateContentKind.post => '发帖',
    CreateContentKind.article => '发文章',
    CreateContentKind.blog => '博客',
  };

  String get description => switch (this) {
    CreateContentKind.post => '记录想法、提出问题，或分享一个新发现',
    CreateContentKind.article => '写长文，可加小标题、引用、图片与专栏投稿',
    CreateContentKind.blog => '链接你发布在个人网站上的文章与讨论',
  };

  IconData get icon => switch (this) {
    CreateContentKind.post => Symbols.edit_square,
    CreateContentKind.article => Symbols.article,
    CreateContentKind.blog => Symbols.language,
  };

  Color get tint => switch (this) {
    CreateContentKind.post => const Color(0xFFEAF3EC),
    CreateContentKind.article => const Color(0xFFFBF1E2),
    CreateContentKind.blog => const Color(0xFFEAF1FB),
  };

  Color get foreground => switch (this) {
    CreateContentKind.post => const Color(0xFF1F604B),
    CreateContentKind.article => const Color(0xFF956322),
    CreateContentKind.blog => const Color(0xFF4268A6),
  };
}

/// Shows the flat dropdown below the workbench create button.
Future<CreateContentKind?> showCreateContentMenu({
  required BuildContext context,
  required GlobalKey anchorKey,
}) async {
  final anchorContext = anchorKey.currentContext;
  final overlay = Overlay.of(context).context.findRenderObject();
  if (anchorContext == null || overlay is! RenderBox) return null;
  final anchor = anchorContext.findRenderObject();
  if (anchor is! RenderBox) return null;
  final topLeft = anchor.localToGlobal(
    Offset(anchor.size.width - 320, anchor.size.height + 10),
    ancestor: overlay,
  );
  final result = await showMenu<CreateContentKind>(
    context: context,
    elevation: 0,
    color: const Color(0xFFFFFEFA),
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    constraints: const BoxConstraints.tightFor(width: 320),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0x1714231C)),
    ),
    position: RelativeRect.fromRect(
      Rect.fromLTWH(
        topLeft.dx.clamp(12, overlay.size.width - 332).toDouble(),
        topLeft.dy,
        320,
        0,
      ),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final kind in CreateContentKind.values)
        PopupMenuItem<CreateContentKind>(
          value: kind,
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: kind.tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(kind.icon, size: 20, color: kind.foreground),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF14231C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kind.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.6,
                        height: 1.4,
                        color: Color(0xFF6B7B73),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Symbols.chevron_right,
                size: 16,
                color: Color(0xFFA7B3AC),
              ),
            ],
          ),
        ),
    ],
  );
  return result;
}

/// Mobile counterpart: a compact list rising from the bottom edge.
Future<CreateContentKind?> showCreateContentSheet(BuildContext context) {
  return showModalBottomSheet<CreateContentKind>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    elevation: 0,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFEFA),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: const Color(0x1714231C)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 34,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8DED5),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '新建内容',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6B7B73),
                    letterSpacing: .6,
                  ),
                ),
              ),
            ),
            for (final kind in CreateContentKind.values)
              ListTile(
                key: ValueKey('create-content-${kind.name}'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 1,
                ),
                onTap: () => Navigator.of(sheetContext).pop(kind),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kind.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(kind.icon, size: 20, color: kind.foreground),
                ),
                title: Text(
                  kind.label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF14231C),
                  ),
                ),
                subtitle: Text(
                  kind.description,
                  style: const TextStyle(
                    fontSize: 10.8,
                    height: 1.4,
                    color: Color(0xFF6B7B73),
                  ),
                ),
                trailing: const Icon(
                  Symbols.chevron_right,
                  size: 17,
                  color: Color(0xFFA7B3AC),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
}
