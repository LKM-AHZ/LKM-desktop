import 'package:material_ui/material_ui.dart';
import 'package:auto_route/auto_route.dart';
import 'package:island/core/services/responsive.dart';

/// Whether the shell's bottom icon row is currently collapsed for reading.
/// Pages can listen to this to park their own floating controls in the same row.
final ValueNotifier<bool> bottomNavCollapsed = ValueNotifier<bool>(false);

// Tab routes that should show the bottom navigation
const kTabRoutes = [
  '/',
  '/explore',
  '/search',
  '/chat',
  '/account',
  '/library/files',
  '/mini-apps',
  '/creators',
];

const kWideScreenRouteStart = 5;

String? _normalizeRoutePath(String? route) {
  if (route == null) return null;
  if (route.isEmpty) return '/';

  Uri uri;
  try {
    uri = Uri.parse(route);
  } catch (_) {
    return route;
  }

  var path = uri.path;
  if (path.isEmpty) path = '/';
  if (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  return path;
}

bool shouldShowBottomNavForCurrentPath(
  BuildContext context, {
  List<String>? routes,
}) {
  final effectiveRoutes = routes ?? kTabRoutes;
  final currentLocation = _normalizeRoutePath(context.router.root.currentPath);
  if (currentLocation == null) return false;

  return effectiveRoutes.any((route) {
    final normalized = _normalizeRoutePath(route);
    if (normalized == null) return false;
    return currentLocation == normalized;
  });
}

/// Tab shell's bottom bar: shows only on the configured tab routes, and — on
/// those — slides out of the way while the page below is scrolled down (see
/// [ScrollHideBottomNav]). Use it as a `Scaffold.bottomNavigationBar`.
class ConditionalBottomNav extends StatefulWidget {
  final Widget child;

  /// Shown at the bottom-left while [ScrollHideBottomNav] has collapsed the
  /// bar after a downward scroll. Tapping it reveals the bar again.
  final Widget? collapsedChild;
  final List<String>? routes;

  /// Scroll distance before the bar leaves or returns; see
  /// [ScrollHideBottomNav.hideThreshold].
  final double hideThreshold;

  /// Time the bar takes to leave or return; see
  /// [ScrollHideBottomNav.hideDuration].
  final Duration hideDuration;

  /// Whether the bar slides out of the way while the page scrolls down.
  /// `false` keeps it fixed in place.
  final bool hideOnScroll;

  const ConditionalBottomNav({
    super.key,
    required this.child,
    this.collapsedChild,
    this.routes,
    this.hideThreshold = kBottomNavHideScrollThreshold,
    this.hideDuration = kBottomNavHideDuration,
    this.hideOnScroll = true,
  });

  @override
  State<ConditionalBottomNav> createState() => _ConditionalBottomNavState();
}

class _ConditionalBottomNavState extends State<ConditionalBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0, // Start fully visible
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _sizeAnimation = curve;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateVisibility(bool shouldShow) {
    if (shouldShow == _isVisible) return;
    setState(() {
      _isVisible = shouldShow;
    });
    if (shouldShow) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultRoutes = kTabRoutes.sublist(
      0,
      isWideScreen(context) ? null : kWideScreenRouteStart,
    );
    final effectiveRoutes = widget.routes ?? defaultRoutes;

    final shouldShowBottomNav = shouldShowBottomNavForCurrentPath(
      context,
      routes: effectiveRoutes,
    );

    // Schedule visibility update after the frame to avoid build during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateVisibility(shouldShowBottomNav);
    });

    return SizeTransition(
      sizeFactor: _sizeAnimation,
      axisAlignment: -1,
      child: IgnorePointer(
        ignoring: !_isVisible,
        // Route changes collapse the slot; within it, ScrollHideBottomNav
        // slides the bar down out of its clipped band.
        child: ScrollHideBottomNav(
          enabled: _isVisible && widget.hideOnScroll,
          resetToken: _normalizeRoutePath(context.router.root.currentPath),
          hideThreshold: widget.hideThreshold,
          hideDuration: widget.hideDuration,
          collapsedChild: widget.collapsedChild,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Default scroll distance that must accumulate in one direction before the
/// bar commits to leaving or returning.
///
/// Accumulated rather than per-event, so one sub-pixel tick cannot flip the
/// bar on its own; the jitter that out-of-bounds rubber bands produce is
/// handled separately by the bounds checks in the handler.
///
/// Eight logical pixels leaves almost nothing on the table: the bar is gone
/// as soon as the feed meaningfully moves, and back on the first sign of
/// scrolling up. Raise it for a calmer bar.
///
/// Override per call site with [ScrollHideBottomNav.hideThreshold] or
/// [ConditionalBottomNav.hideThreshold].
const double kBottomNavHideScrollThreshold = 8.0;

/// Default time the bar takes to leave or return.
const Duration kBottomNavHideDuration = Duration(milliseconds: 200);

/// Bottom bar that slides away while the page below it is scrolled down.
///
/// The bar keeps the height its slot declared: it translates down out of its
/// clipped slot, so the `MediaQuery.padding.bottom` a `Scaffold` injects into
/// its body under `extendBody: true` never changes and the page does not jump
/// when the bar leaves or returns. The body stays reachable in the meantime.
///
/// Scrolling is read from the [ScrollNotificationObserver] that every
/// `Scaffold` installs above its slots, so pages publish nothing. Only the
/// outermost viewport counts ([ScrollNotification.depth] `0`) and only on the
/// vertical axis, so a nested horizontal rail, `TabBarView` or inner list
/// cannot move the bar.
class ScrollHideBottomNav extends StatefulWidget {
  /// Whether the bar may leave. `false` forces it back in, for callers that
  /// collapse the slot themselves or turn scroll hiding off.
  final bool enabled;

  /// Re-shows the bar whenever it changes, so a newly opened page starts with
  /// its bar rather than inheriting the previous page's hidden state.
  final Object? resetToken;

  /// Scroll distance that must accumulate in one direction before the bar
  /// leaves or returns. Lower is twitchier; zero follows every delta.
  final double hideThreshold;

  /// How long the bar takes to leave or return.
  final Duration hideDuration;

  /// The bar itself.
  final Widget child;

  /// A small affordance shown at the bottom-left while the bar is collapsed.
  final Widget? collapsedChild;

  const ScrollHideBottomNav({
    super.key,
    required this.child,
    this.collapsedChild,
    this.enabled = true,
    this.resetToken,
    this.hideThreshold = kBottomNavHideScrollThreshold,
    this.hideDuration = kBottomNavHideDuration,
  });

  @override
  State<ScrollHideBottomNav> createState() => _ScrollHideBottomNavState();
}

class _ScrollHideBottomNavState extends State<ScrollHideBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ScrollNotificationObserverState? _observer;
  double _scrollDistance = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.hideDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_handleScrollNotification);
    // The nearest one is the enclosing Scaffold's, which owns the body this
    // bar sits under.
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_handleScrollNotification);
  }

  @override
  void didUpdateWidget(covariant ScrollHideBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hideDuration != oldWidget.hideDuration) {
      _controller.duration = widget.hideDuration;
    }
    if (!widget.enabled || widget.resetToken != oldWidget.resetToken) {
      _setHidden(false);
    }
  }

  @override
  void dispose() {
    _observer?.removeListener(_handleScrollNotification);
    _controller.dispose();
    super.dispose();
  }

  void _setHidden(bool hidden) {
    _scrollDistance = 0;
    bottomNavCollapsed.value = hidden;
    if (_controller.value == (hidden ? 1.0 : 0.0)) return;
    if (hidden) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _handleScrollNotification(ScrollNotification notification) {
    if (!widget.enabled) return;
    if (notification.depth != 0) return;
    if (notification.metrics.axis != Axis.vertical) return;
    if (notification is UserScrollNotification) {
      // A drag starts from rest, so distance accumulated before it was
      // released must not carry over into it.
      _scrollDistance = 0;
      return;
    }
    if (notification is! ScrollUpdateNotification) return;
    final delta = notification.scrollDelta;
    if (delta == null) return;
    final metrics = notification.metrics;
    // A page whose content fits its viewport can only rubber-band — a
    // refreshable feed pulled down, a list bounced at its end. Those offsets
    // are real, and a drag past the threshold would flicker the bar out over
    // nothing, so they never hide it.
    if (metrics.maxScrollExtent <= metrics.minScrollExtent) return;
    // A pull past either edge reveals nothing the current position does not
    // already show, so that rubber band must never cost the bar. Without this
    // the trailing bounce — a fling off the end of the feed — accumulates real
    // positive deltas and flickers the bar out and back.
    if (metrics.pixels > metrics.maxScrollExtent) return;
    // The leading edge is stronger than the trailing one: it always wants its
    // bar back, which also swallows a bounce off the top.
    if (metrics.pixels <= metrics.minScrollExtent) {
      _setHidden(false);
      return;
    }
    _scrollDistance += delta;
    if (_scrollDistance >= widget.hideThreshold) {
      _setHidden(true);
    } else if (_scrollDistance <= -widget.hideThreshold) {
      _setHidden(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Clipped to the slot: the slid-out bar paints nothing outside its own
    // band, and the body it uncovers takes the pointers.
    return ClipRect(
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = Curves.easeOutCubic.transform(_controller.value);
              return IgnorePointer(
                ignoring: t > .5,
                child: Transform.scale(
                  key: const ValueKey('scroll-hide-bottom-nav-bar'),
                  scaleX: 1 - t,
                  scaleY: 1,
                  alignment: Alignment.bottomLeft,
                  child: child,
                ),
              );
            },
            child: widget.child,
          ),
          if (widget.collapsedChild != null)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = Curves.easeOutCubic.transform(_controller.value);
                  return IgnorePointer(
                    ignoring: t < .5,
                    child: Opacity(
                      opacity: t,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Transform.scale(
                          scale: .86 + .14 * t,
                          alignment: Alignment.bottomLeft,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _setHidden(false),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: widget.collapsedChild,
              ),
            ),
        ],
      ),
    );
  }
}
