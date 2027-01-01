import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:island/discovery/models/explore_fab_anchor.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:island/shared/widgets/create_content_menu.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Draggable create action used on narrow layouts.
///
/// A quick tap opens the same three create choices through a bottom sheet.
/// Dragging lets the button follow the pointer in any direction; releasing
/// snaps it to the nearest horizontal edge while keeping its height. The
/// docked edge and height are persisted so the position survives page rebuilds
/// and restarts.
class ExploreCreateFab extends StatefulWidget {
  const ExploreCreateFab({
    super.key,
    required this.bounds,
    required this.preferences,
    required this.onPick,
    this.reading = false,
    this.readingBounds,
    this.readingBottomInset = 0,
  });

  final Size bounds;
  final SharedPreferences preferences;
  final ValueChanged<CreateContentKind> onPick;

  /// When the shell's bottom navigation is collapsed for reading, the button
  /// parks at the bottom-right so it lines up with the small nav circle.
  final bool reading;
  final Size? readingBounds;
  final double readingBottomInset;

  @override
  State<ExploreCreateFab> createState() => _ExploreCreateFabState();
}

class _ExploreCreateFabState extends State<ExploreCreateFab> {
  late ExploreFabAnchor _anchor;
  Offset? _pointerStart;
  Offset? _dragStart;
  Offset? _dragPosition;

  bool get _dragging => _dragPosition != null;

  Size get _activeBounds =>
      widget.reading ? (widget.readingBounds ?? widget.bounds) : widget.bounds;

  @override
  void initState() {
    super.initState();
    _anchor =
        ExploreFabAnchor.read(widget.preferences) ??
        ExploreFabAnchor.defaultAnchor;
  }

  Offset _clamped(Offset value) => Offset(
    value.dx
        .clamp(ExploreFabAnchor.edge, ExploreFabAnchor.maxXFor(_activeBounds))
        .toDouble(),
    value.dy
        .clamp(
          ExploreFabAnchor.topSafe,
          ExploreFabAnchor.maxYFor(_activeBounds),
        )
        .toDouble(),
  );

  Offset _readingPosition() {
    final bounds = _activeBounds;
    return Offset(
      ExploreFabAnchor.maxXFor(bounds),
      bounds.height - widget.readingBottomInset - ExploreFabAnchor.size,
    );
  }

  void _finishDrag() {
    final current = _dragPosition;
    if (current == null) return;
    final anchor = ExploreFabAnchor.fromPosition(current, _activeBounds);
    anchor.save(widget.preferences);
    setState(() {
      _anchor = anchor;
      _pointerStart = null;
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
    final base = widget.reading && !_dragging
        ? _readingPosition()
        : _anchor.resolve(_activeBounds);
    final position = _clamped(_dragPosition ?? base);
    return AnimatedPositioned(
      duration: _dragging ? Duration.zero : const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      left: position.dx,
      top: position.dy,
      width: ExploreFabAnchor.size,
      height: ExploreFabAnchor.size,
      child: Semantics(
        button: true,
        label: '新建内容，可拖动',
        // Claim the pointer eagerly so the feed's scroll recogniser cannot win
        // the gesture arena and turn a drag of the button into a page scroll.
        child: RawGestureDetector(
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (_) {},
                ),
          },
          child: Listener(
            key: const ValueKey('explore-create-fab'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              setState(() {
                _pointerStart = event.position;
                _dragStart = widget.reading
                    ? _readingPosition()
                    : _anchor.resolve(widget.bounds);
                _dragPosition = null;
              });
            },
            onPointerMove: (event) {
              final start = _dragStart;
              final pointerStart = _pointerStart;
              if (start == null || pointerStart == null) return;
              final delta = event.position - pointerStart;
              if (_dragPosition == null && delta.distance < 3) return;
              setState(() {
                // Track the pointer's travel from where the drag began. The
                // moving button itself cannot feed back into the coordinates.
                _dragPosition = _clamped(start + delta);
              });
            },
            onPointerUp: (_) {
              if (_dragPosition != null) {
                _finishDrag();
              } else {
                _pointerStart = null;
                _dragStart = null;
                _showChoices();
              }
            },
            onPointerCancel: (_) {
              _pointerStart = null;
              _dragStart = null;
              _finishDrag();
            },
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
                  child: Icon(Symbols.add, color: Color(0xFFD8F08F), size: 20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
