import 'package:island/discovery/models/explore_fab_anchor.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:island/shared/widgets/create_content_menu.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Long-press draggable create action used on narrow layouts.
///
/// A quick tap opens the same three create choices through a bottom sheet.
/// Holding lets the button follow the pointer; releasing snaps it to the
/// nearest horizontal edge while keeping its height. The docked edge and
/// height are persisted so the position survives page rebuilds and restarts.
class ExploreCreateFab extends StatefulWidget {
  const ExploreCreateFab({
    super.key,
    required this.bounds,
    required this.preferences,
    required this.onPick,
  });

  final Size bounds;
  final SharedPreferences preferences;
  final ValueChanged<CreateContentKind> onPick;

  @override
  State<ExploreCreateFab> createState() => _ExploreCreateFabState();
}

class _ExploreCreateFabState extends State<ExploreCreateFab> {
  late ExploreFabAnchor _anchor;
  Offset? _dragStart;
  Offset? _dragPosition;

  bool get _dragging => _dragPosition != null;

  @override
  void initState() {
    super.initState();
    _anchor =
        ExploreFabAnchor.read(widget.preferences) ??
        ExploreFabAnchor.defaultAnchor;
  }

  Offset _clamped(Offset value) => Offset(
    value.dx
        .clamp(ExploreFabAnchor.edge, ExploreFabAnchor.maxXFor(widget.bounds))
        .toDouble(),
    value.dy
        .clamp(
          ExploreFabAnchor.topSafe,
          ExploreFabAnchor.maxYFor(widget.bounds),
        )
        .toDouble(),
  );

  void _finishDrag() {
    final current = _dragPosition;
    if (current == null) return;
    final anchor = ExploreFabAnchor.fromPosition(current, widget.bounds);
    anchor.save(widget.preferences);
    setState(() {
      _anchor = anchor;
      _dragStart = null;
      _dragPosition = null;
    });
  }

  Future<void> _showChoices() async {
    final kind = await showCreateContentSheet(context);
    if (kind != null && mounted) widget.onPick(kind);
  }

  @override
  Widget build(BuildContext context) {
    final position = _clamped(_dragPosition ?? _anchor.resolve(widget.bounds));
    return AnimatedPositioned(
      duration: _dragging ? Duration.zero : const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      left: position.dx,
      top: position.dy,
      width: ExploreFabAnchor.size,
      height: ExploreFabAnchor.size,
      child: Semantics(
        button: true,
        label: '新建内容，长按可拖动',
        child: GestureDetector(
          key: const ValueKey('explore-create-fab'),
          behavior: HitTestBehavior.opaque,
          onTap: _showChoices,
          onLongPressStart: (details) {
            final start = _anchor.resolve(widget.bounds);
            setState(() {
              _dragStart = start;
              _dragPosition = start;
            });
          },
          onLongPressMoveUpdate: (details) {
            final start = _dragStart;
            if (start == null) return;
            setState(() {
              // `offsetFromOrigin` is relative to the press point, so the
              // moving button itself cannot feed back into the coordinates.
              _dragPosition = _clamped(start + details.offsetFromOrigin);
            });
          },
          onLongPressEnd: (details) => _finishDrag(),
          onLongPressCancel: _finishDrag,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            scale: _dragging ? 1.07 : 1,
            child: Material(
              elevation: 0,
              shadowColor: Colors.transparent,
              color: _dragging
                  ? ExplorePalette.brand700
                  : ExplorePalette.brand600,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: const Center(
                child: Icon(Symbols.add, color: Color(0xFFD8F08F), size: 27),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
