import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Path, PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../providers/startup_provider.dart';
import '../theme/app_colors.dart';

const _movementEnd = 0.72;
const _nameEnd = 0.88;
const _underlineStart = 0.88;
const _underlineEnd = 0.98;
const _routeInset = 32.0;
const _stationFractions = [0.0, 0.34, 0.67, 1.0];
const _fadeDuration = Duration(milliseconds: 350);
const _readinessLimit = Duration(seconds: 8);
const _reducedMotionHold = Duration(milliseconds: 700);
const _rippleDuration = Duration(milliseconds: 350);

class SplashOverlay extends ConsumerStatefulWidget {
  const SplashOverlay({super.key, required this.child})
    : readinessFuture = null,
      duration = const Duration(milliseconds: 2800);

  @visibleForTesting
  const SplashOverlay.forTesting({
    super.key,
    required this.child,
    @visibleForTesting required this.readinessFuture,
    @visibleForTesting this.duration = const Duration(milliseconds: 2800),
  });

  final Widget child;

  final Future<void>? readinessFuture;

  final Duration duration;

  @override
  ConsumerState<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends ConsumerState<SplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _readinessTimer;
  Timer? _reducedMotionTimer;
  bool _motionResolved = false;
  bool _reducedMotion = false;
  bool _reducedMotionHoldComplete = false;
  bool _timelineComplete = false;
  bool _ready = false;
  bool _skipRequested = false;
  bool _fadeStarted = false;
  bool _fadeComplete = false;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleAnimationStatus)
      ..forward();

    _readinessTimer = Timer(_readinessLimit, _markReady);
    final Future<void> readiness =
        widget.readinessFuture ?? ref.read(startupReadinessProvider.future);
    readiness.then<void>(
      (_) => _markReady(),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Splash startup readiness failed: $error');
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionResolved) return;
    _motionResolved = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!_reducedMotion) return;

    _controller
      ..stop()
      ..value = 1;
    _timelineComplete = true;
    _reducedMotionTimer = Timer(_reducedMotionHold, () {
      if (!mounted) return;
      _reducedMotionHoldComplete = true;
      _maybeStartFade();
    });
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed ||
        _timelineComplete ||
        _fadeStarted) {
      if (status == AnimationStatus.dismissed && _fadeStarted) {
        _fadeComplete = true;
        _removeIfReady();
      }
      return;
    }

    _timelineComplete = true;
    if (mounted) setState(() {});
    _maybeStartFade();
  }

  void _markReady() {
    if (!mounted || _ready) return;
    _readinessTimer?.cancel();
    setState(() => _ready = true);
    _maybeStartFade();
    _removeIfReady();
  }

  void _maybeStartFade() {
    if (_fadeStarted || _gone) return;
    if (_skipRequested) {
      _startFade();
      return;
    }
    if (!_ready || !_timelineComplete) return;
    if (_reducedMotion && !_reducedMotionHoldComplete) return;
    _startFade();
  }

  void _startFade() {
    if (_fadeStarted || _gone) return;
    _reducedMotionTimer?.cancel();
    _fadeStarted = true;
    _controller
      ..duration = _fadeDuration
      ..reverse(from: 1);
  }

  void _skip() {
    if (_fadeStarted || _gone) return;
    _skipRequested = true;
    _timelineComplete = true;
    _controller
      ..stop()
      ..value = 1;
    setState(() {});
    _startFade();
  }

  void _removeIfReady() {
    if (!_ready || !_fadeComplete || _gone || !mounted) return;
    setState(() => _gone = true);
  }

  @override
  void dispose() {
    _readinessTimer?.cancel();
    _reducedMotionTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: _gone
        ? const SystemUiOverlayStyle(
            statusBarColor: AppColors.tealColor,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.tealColor,
            systemNavigationBarDividerColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarContrastEnforced: false,
          )
        : const SystemUiOverlayStyle(
            statusBarColor: AppColors.splashBackground,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.splashBackground,
            systemNavigationBarDividerColor: AppColors.splashBackground,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarContrastEnforced: false,
          ),
    child: Stack(
      key: const ValueKey<String>('splash_overlay_stack'),
      fit: StackFit.expand,
      children: [
        Offstage(offstage: !_gone, child: widget.child),
        if (!_gone)
          const Positioned.fill(
            child: ColoredBox(color: AppColors.splashBackground),
          ),
        if (!_gone)
          Positioned.fill(
            key: const ValueKey<String>('splash_layer'),
            child: IgnorePointer(
              ignoring: _fadeComplete,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _skip,
                child: Semantics(
                  label: 'TransitSync',
                  excludeSemantics: true,
                  child: AnimatedBuilder(
                    animation: _controller,
                    child: AnnotatedRegion<SystemUiOverlayStyle>(
                      value: const SystemUiOverlayStyle(
                        statusBarColor: AppColors.splashBackground,
                        statusBarIconBrightness: Brightness.light,
                        statusBarBrightness: Brightness.dark,
                        systemNavigationBarColor: AppColors.splashBackground,
                        systemNavigationBarDividerColor:
                            AppColors.splashBackground,
                        systemNavigationBarIconBrightness: Brightness.light,
                        systemNavigationBarContrastEnforced: false,
                      ),
                      child: Material(
                        key: const ValueKey<String>('splash_background'),
                        color: AppColors.splashBackground,
                        child: _SplashScene(
                          controller: _controller,
                          duration: widget.duration,
                          timelineComplete: _timelineComplete,
                        ),
                      ),
                    ),
                    builder: (context, child) => Opacity(
                      opacity: _fadeStarted ? _controller.value : 1,
                      child: child,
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

class _SplashScene extends StatelessWidget {
  const _SplashScene({
    required this.controller,
    required this.duration,
    required this.timelineComplete,
  });

  final Animation<double> controller;
  final Duration duration;
  final bool timelineComplete;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: const Offset(0, -90),
          child: ClipRect(
            clipBehavior: Clip.none,
            child: SizedBox(
              key: const ValueKey<String>('splash_animation_box'),
              width: MediaQuery.sizeOf(context).width * 0.9,
              height: 220,
              child: _SRoute(
                controller: controller,
                duration: duration,
                timelineComplete: timelineComplete,
              ),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, 60),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final nameOpacity = timelineComplete
                  ? 1.0
                  : _intervalValue(controller.value, _movementEnd, _nameEnd);
              final underlineProgress = timelineComplete
                  ? 1.0
                  : _intervalValue(
                      controller.value,
                      _underlineStart,
                      _underlineEnd,
                    );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    key: const ValueKey<String>('splash_name'),
                    opacity: nameOpacity,
                    child: Transform.translate(
                      offset: Offset(0, 24 * (1 - nameOpacity)),
                      child: const Text(
                        'TransitSync',
                        style: TextStyle(
                          color: AppColors.splashText,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 72,
                    height: 6,
                    child: Center(
                      child: SizedBox(
                        width: 72 * underlineProgress,
                        height: 6,
                        child: const DecoratedBox(
                          key: ValueKey<String>('splash_underline'),
                          decoration: BoxDecoration(
                            color: AppColors.appOrange,
                            borderRadius: BorderRadius.all(Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _SRoute extends StatelessWidget {
  const _SRoute({
    required this.controller,
    required this.duration,
    required this.timelineComplete,
  });

  final Animation<double> controller;
  final Duration duration;
  final bool timelineComplete;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final routeWidth = width - _routeInset * 2;
      if (width <= 0 || height <= 0 || routeWidth <= 0) {
        return const SizedBox.shrink();
      }

      final size = Size(width, height);
      final path = _createRoute(routeWidth);
      final metric = path.computeMetrics().first;
      final stationPoints = [
        for (final fraction in _stationFractions)
          metric.getTangentForOffset(metric.length * fraction)!.position,
      ];
      final arrivalTimes = [
        for (final fraction in _stationFractions)
          _movementEnd * _inverseEaseInOutCubic(fraction),
      ];
      final rippleWindow =
          _rippleDuration.inMilliseconds / duration.inMilliseconds;

      return AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final progress = timelineComplete
              ? 1.0
              : _routeProgress(controller.value);
          final position = metric
              .getTangentForOffset(metric.length * progress)!
              .position;
          final bump = _trainBump(progress);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: size,
                painter: _RoutePainter(
                  path: path,
                  metric: metric,
                  animation: controller,
                  timelineComplete: timelineComplete,
                  arrivalTimes: arrivalTimes,
                  rippleWindow: rippleWindow,
                ),
              ),
              for (var index = 0; index < stationPoints.length; index++)
                Positioned(
                  left: _routeInset + stationPoints[index].dx - 12,
                  top: stationPoints[index].dy - 12,
                  child: Transform.scale(
                    scale: _stationScale(progress, _stationFractions[index]),
                    child: Container(
                      key: ValueKey<String>('splash_station_$index'),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.splashBackground,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.appOrange,
                          width: 4,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: _routeInset + position.dx - 30,
                top: position.dy - 30,
                child: Transform.scale(
                  scale: bump,
                  child: Container(
                    key: const ValueKey<String>('splash_train'),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.appOrange,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.directions_subway,
                        size: 34,
                        color: AppColors.splashBackground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.path,
    required this.metric,
    required this.animation,
    required this.timelineComplete,
    required this.arrivalTimes,
    required this.rippleWindow,
  }) : super(repaint: animation);

  final Path path;
  final PathMetric metric;
  final Animation<double> animation;
  final bool timelineComplete;
  final List<double> arrivalTimes;
  final double rippleWindow;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = timelineComplete ? 1.0 : _routeProgress(animation.value);
    final timelineValue = timelineComplete ? 1.0 : animation.value;
    canvas.save();
    canvas.translate(_routeInset, 0);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = AppColors.appOrange.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = AppColors.appOrange,
    );

    for (final arrivalTime in arrivalTimes) {
      final elapsed = timelineValue - arrivalTime;
      if (elapsed < 0 || elapsed > rippleWindow) continue;
      final rippleProgress = (elapsed / rippleWindow).clamp(0.0, 1.0);
      final center = metric
          .getTangentForOffset(
            metric.length * _fractionAtAnimationValue(arrivalTime),
          )!
          .position;
      canvas.drawCircle(
        center,
        12 + 20 * rippleProgress,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.appOrange.withValues(
            alpha: 0.6 * (1 - rippleProgress),
          ),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.metric != metric ||
      oldDelegate.animation != animation ||
      oldDelegate.timelineComplete != timelineComplete;
}

Path _createRoute(double width) {
  final path = Path();
  path.moveTo(0, 200);
  path.quadraticBezierTo(width * 0.25, 60, width * 0.5, 120);
  path.quadraticBezierTo(width * 0.75, 180, width, 20);
  return path;
}

double _routeProgress(double animationValue) {
  final movementProgress = (animationValue / _movementEnd).clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(movementProgress);
}

double _inverseEaseInOutCubic(double value) {
  var low = 0.0;
  var high = 1.0;
  for (var iteration = 0; iteration < 24; iteration++) {
    final middle = (low + high) / 2;
    if (Curves.easeInOutCubic.transform(middle) < value) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return (low + high) / 2;
}

double _fractionAtAnimationValue(double animationValue) {
  if (animationValue >= _movementEnd) return 1;
  return _routeProgress(animationValue);
}

double _stationScale(double progress, double fraction) {
  if (progress < fraction - 0.04) return 0;
  final reveal = ((progress - (fraction - 0.04)) / 0.04).clamp(0.0, 1.0);
  return Curves.easeOutBack.transform(reveal);
}

double _trainBump(double progress) {
  var bump = 1.0;
  for (final fraction in _stationFractions) {
    final proximity = 1 - (progress - fraction).abs() / 0.04;
    bump = math.max(bump, 1 + 0.12 * math.max(0, proximity));
  }
  return bump;
}

double _intervalValue(double value, double begin, double end) {
  final interval = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
  return Curves.easeOutCubic.transform(interval);
}
