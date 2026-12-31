import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/app_startup_progress.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation only: can be previewed without bootstrapping an account or API.
class StartupSplashView extends StatelessWidget {
  final double progress;
  final String status;
  final bool isBusy;
  final bool isErrored;
  final String? version;
  final Widget? artwork;
  final String? actionLabel;
  final VoidCallback? onAction;

  const StartupSplashView({
    super.key,
    required this.progress,
    required this.status,
    required this.isBusy,
    this.isErrored = false,
    this.version,
    this.artwork,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final type = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final compact = constraints.maxHeight < 700;
            final gutter = wide ? SolSpace.huge : SolSpace.xxl;
            final illustrationSize = wide
                ? math.min(constraints.maxWidth * 0.34, 360.0)
                : compact
                ? 164.0
                : 240.0;
            // The wordmark already carries the brand name; skip a translation
            // that simply repeats it (English) instead of printing it twice.
            final brandName = 'startupBrandName'.tr();
            final showBrandSubtitle = brandName != 'Phientist';

            final illustration = SizedBox.square(
              dimension: illustrationSize,
              child: artwork == null
                  ? StartupOrbitArtwork(animate: isBusy && !isErrored)
                  : ClipRRect(
                      borderRadius: SolRadius.sheetRadius,
                      child: artwork,
                    ),
            );
            final introduction = Column(
              crossAxisAlignment: wide
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'startupWelcomeTitle'.tr(),
                  textAlign: wide ? TextAlign.start : TextAlign.center,
                  style: type.displaySmall?.copyWith(
                    fontSize: wide
                        ? 48
                        : compact
                        ? 30
                        : 36,
                    height: 1.35,
                    letterSpacing: -1,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: SolSpace.lg),
                Text(
                  'startupWelcomeSubtitle'.tr(),
                  textAlign: wide ? TextAlign.start : TextAlign.center,
                  style: type.bodyLarge?.copyWith(
                    height: 1.7,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            );

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.all(gutter),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 1080,
                        minHeight: math.max(
                          0,
                          constraints.maxHeight - gutter * 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: SolSpace.control,
                                height: SolSpace.control,
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.08),
                                  borderRadius: SolRadius.inputRadius,
                                ),
                                child: SvgPicture.asset(
                                  'assets/icons/icon-outline.svg',
                                  key: const Key('startup-app-icon'),
                                  colorFilter: ColorFilter.mode(
                                    colors.primary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                              const SizedBox(width: SolSpace.md),
                              Text(
                                'Phientist',
                                style: type.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              if (showBrandSubtitle) ...[
                                const SizedBox(width: SolSpace.md),
                                Flexible(
                                  child: Text(
                                    brandName,
                                    style: type.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: compact ? SolSpace.xxl : SolSpace.huge,
                            ),
                            child: wide
                                ? Row(
                                    children: [
                                      Expanded(child: introduction),
                                      const SizedBox(width: SolSpace.huge),
                                      illustration,
                                    ],
                                  )
                                : Column(
                                    children: [
                                      illustration,
                                      const SizedBox(height: SolSpace.xxl),
                                      introduction,
                                    ],
                                  ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: wide
                                    ? AlignmentDirectional.centerStart
                                    : Alignment.center,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 440,
                                  ),
                                  child: _StartupStatus(
                                    progress: progress,
                                    status: status,
                                    isBusy: isBusy,
                                    isErrored: isErrored,
                                    actionLabel: actionLabel,
                                    onAction: onAction,
                                  ),
                                ),
                              ),
                              const SizedBox(height: SolSpace.huge),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: SolSpace.lg,
                                runSpacing: SolSpace.sm,
                                children: [
                                  Text(
                                    'startupCommunityMotto'.tr(),
                                    style: type.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  if (version != null && version!.isNotEmpty)
                                    Text(
                                      'v$version',
                                      style: type.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StartupStatus extends StatelessWidget {
  final double progress;
  final String status;
  final bool isBusy;
  final bool isErrored;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StartupStatus({
    required this.progress,
    required this.status,
    required this.isBusy,
    required this.isErrored,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final type = Theme.of(context).textTheme;
    final color = isErrored ? colors.error : colors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: SolSpace.xxs),
              child: Icon(
                isErrored
                    ? Symbols.info
                    : isBusy
                    ? Symbols.slow_motion_video
                    : Symbols.check_circle,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(width: SolSpace.sm),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  key: const Key('startup-status'),
                  style: type.bodyMedium?.copyWith(
                    height: 1.5,
                    color: isErrored ? color : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (isBusy) ...[
              const SizedBox(width: SolSpace.md),
              Text(
                '${(progress.clamp(0.0, 1.0) * 100).round()}%',
                style: type.labelMedium?.copyWith(
                  color: colors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: SolSpace.md),
        StartupProgressBar(
          progress: progress,
          isErrored: isErrored,
          colorScheme: colors,
        ),
        if (actionLabel != null && onAction != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ),
      ],
    );
  }
}

/// Lightweight vector artwork; no network or image decoding on first launch.
class StartupOrbitArtwork extends StatefulWidget {
  final bool animate;

  const StartupOrbitArtwork({super.key, this.animate = true});

  @override
  State<StartupOrbitArtwork> createState() => _StartupOrbitArtworkState();
}

class _StartupOrbitArtworkState extends State<StartupOrbitArtwork>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  void _updateAnimation() {
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(StartupOrbitArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const Key('startup-orbit-artwork'),
          painter: _OrbitPainter(
            colors: Theme.of(context).colorScheme,
            animation: _controller,
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final ColorScheme colors;
  final Animation<double> animation;

  _OrbitPainter({required this.colors, required this.animation})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 360);
    final pen = Paint()..isAntiAlias = true;
    canvas.drawCircle(
      Offset.zero,
      128,
      pen..color = colors.primary.withValues(alpha: 0.045),
    );

    // Quiet measuring marks give the artwork the feel of a scientific diagram.
    pen
      ..color = colors.primary.withValues(alpha: 0.18)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 48; i++) {
      final angle = i * math.pi / 24;
      final start = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(start * 151, start * (i % 4 == 0 ? 158 : 154), pen);
    }
    for (final tilt in [-0.55, 0.85]) {
      canvas.save();
      canvas.rotate(tilt);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 326, height: 146),
        pen..color = colors.primary.withValues(alpha: 0.25),
      );
      final angle = animation.value * math.pi * 2 + tilt;
      final point = Offset(math.cos(angle) * 163, math.sin(angle) * 73);
      canvas.drawCircle(
        point,
        6,
        pen
          ..style = PaintingStyle.fill
          ..color = tilt < 0 ? colors.primary : colors.tertiary,
      );
      pen.style = PaintingStyle.stroke;
      canvas.restore();
    }

    // A bookmark / open field of knowledge, echoing the app's existing icon.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -66, 104, 132),
        const Radius.circular(SolRadius.lg),
      ),
      pen
        ..style = PaintingStyle.fill
        ..color = colors.surface,
    );
    final book = Path()
      ..moveTo(-42, -54)
      ..lineTo(30, -54)
      ..quadraticBezierTo(42, -54, 42, -42)
      ..lineTo(42, 55)
      ..lineTo(0, 40)
      ..lineTo(-42, 55)
      ..close();
    canvas.drawPath(
      book,
      pen
        ..color = colors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawLine(const Offset(-22, -54), const Offset(-22, 47), pen);
    pen
      ..color = colors.primary.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(-8, -20), const Offset(24, -20), pen);
    canvas.drawLine(const Offset(-8, -5), const Offset(16, -5), pen);
    canvas.drawLine(const Offset(-8, 10), const Offset(24, 10), pen);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => oldDelegate.colors != colors;
}
