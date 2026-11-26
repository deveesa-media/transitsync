import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/startup_provider.dart';
import '../theme/app_colors.dart';
import 'motion.dart';
import 'motion_tokens.dart';

/// Opening animation, drawn on top of the app while it loads:
/// a route draws itself, a vehicle drives along it, stops pop up as it
/// passes, then the name appears. Tap to skip. Shown once per app start.
///
/// Because it is an overlay (not a route), it works the same for the
/// passenger app and the admin dashboard, and never touches navigation.
class SplashOverlay extends ConsumerStatefulWidget {
  const SplashOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends ConsumerState<SplashOverlay>
    with SingleTickerProviderStateMixin {
  static const _minimumDuration = MotionTokens.splashMinimum;
  static const _reducedMotionDuration = MotionTokens.reducedMotionSplash;
  static const _maximumWait = MotionTokens.splashTimeout;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _minimumDuration,
  );
  Timer? _maximumWaitTimer;
  Timer? _minimumDurationTimer;
  bool _started = false;
  bool _dataReady = false;
  bool _minimumDurationElapsed = false;
  bool _leaving = false;
  bool _gone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduced = reduceMotion(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startSplash(reduced: reduced);
    });
  }

  void _startSplash({required bool reduced}) {
    final minimumDuration = reduced ? _reducedMotionDuration : _minimumDuration;
    _minimumDurationTimer = Timer(minimumDuration, () {
      if (!mounted) return;
      _minimumDurationElapsed = true;
      _tryLeave();
    });
    _maximumWaitTimer = Timer(_maximumWait, () {
      if (!mounted) return;
      _dataReady = true;
      _tryLeave();
    });
    if (reduced) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void _tryLeave() {
    if (!mounted || _leaving) return;
    if (!_dataReady || !_minimumDurationElapsed) return;
    _maximumWaitTimer?.cancel();
    _minimumDurationTimer?.cancel();
    setState(() => _leaving = true);
  }

  void _skipAnimation() {
    _controller.value = 1;
  }

  @override
  void dispose() {
    _maximumWaitTimer?.cancel();
    _minimumDurationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readiness = ref.watch(startupReadinessProvider);
    ref.listen(startupReadinessProvider, (previous, next) {
      if (next.hasValue || next.hasError) {
        _dataReady = true;
        _tryLeave();
      }
    });
    if (readiness.hasValue || readiness.hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _dataReady = true;
        _tryLeave();
      });
    }
    // The app stays at the same place in the tree, so removing the overlay
    // never rebuilds the router or loses its state.
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_gone)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _leaving,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _skipAnimation,
                child: AnimatedOpacity(
                  opacity: _leaving ? 0 : 1,
                  duration: MotionTokens.normal,
                  curve: MotionTokens.standardCurve,
                  onEnd: () {
                    if (_leaving && mounted) setState(() => _gone = true);
                  },
                  child: _SplashContent(animation: _controller),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

Path _routePath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * 0.10, h * 0.55)
    ..cubicTo(w * 0.32, h * 0.22, w * 0.52, h * 0.78, w * 0.90, h * 0.36);
}

class _SplashContent extends StatelessWidget {
  const _SplashContent({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.yellow,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          if (size.isEmpty) return const SizedBox.shrink();
          final path = _routePath(size);
          final metric = path.computeMetrics().first;
          return AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final t = animation.value;
              final progress = MotionTokens.emphasizedCurve.transform(
                const Interval(0.0, 0.72).transform(t),
              );
              final textT = MotionTokens.standardCurve.transform(
                const Interval(0.6, 0.9).transform(t),
              );
              final tangent = metric.getTangentForOffset(
                metric.length * progress,
              );
              final position = tangent?.position ?? Offset.zero;
              final angle = tangent == null
                  ? 0.0
                  : math.atan2(tangent.vector.dy, tangent.vector.dx);

              return Stack(
                children: [
                  CustomPaint(
                    size: size,
                    painter: _RoutePainter(
                      path: path,
                      metric: metric,
                      progress: progress,
                    ),
                  ),
                  Positioned(
                    left: position.dx - 30,
                    top: position.dy - 22,
                    child: Transform.rotate(
                      angle: angle * 0.3,
                      child: const _Vehicle(),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: size.height * 0.64,
                    child: Opacity(
                      opacity: textT,
                      child: Transform.translate(
                        offset: Offset(0, (1 - textT) * 24),
                        child: Column(
                          children: [
                            Text(
                              'TransitSync',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 72 * textT,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppPalette.ink,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Vehicle extends StatelessWidget {
  const _Vehicle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 44,
      decoration: BoxDecoration(
        color: AppPalette.ink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.directions_subway,
        color: AppPalette.yellow,
        size: 28,
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.path,
    required this.metric,
    required this.progress,
  });

  final Path path;
  final PathMetric metric;
  final double progress;

  static const _stops = <double>[0.0, 0.34, 0.67, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = AppPalette.ink.withValues(alpha: 0.12);
    canvas.drawPath(path, track);

    final drawn = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = AppPalette.ink;
    canvas.drawPath(metric.extractPath(0, metric.length * progress), drawn);

    for (final stop in _stops) {
      final local = ((progress - stop) / 0.1).clamp(0.0, 1.0).toDouble();
      if (local <= 0) continue;
      final scale = MotionTokens.overshootCurve.transform(local);
      final center = metric.getTangentForOffset(metric.length * stop)!.position;
      canvas.drawCircle(center, 16 * scale, Paint()..color = AppPalette.paper);
      canvas.drawCircle(
        center,
        16 * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = AppPalette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
