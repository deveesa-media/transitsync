import 'dart:async';
import 'dart:ui' show Path, PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/startup_provider.dart';
import '../theme/app_colors.dart';

const _movementEnd = 0.72;
const _nameEnd = 0.88;
const _underlineEnd = 0.98;
const _boxHeight = 220.0;
const _routeInset = 32.0;
const _stationFractions = [0.0, 0.34, 0.67, 1.0];
const _stationRadius = 12.0;
const _trainSize = 60.0;
const _animationDuration = Duration(milliseconds: 2800);
const _fadeDuration = Duration(milliseconds: 350);
const _rippleDuration = Duration(milliseconds: 350);
const _readinessLimit = Duration(seconds: 8);
const _reducedMotionHold = Duration(milliseconds: 700);

const _splashSystemUiStyle = SystemUiOverlayStyle(
  statusBarColor: splashBackground,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: splashBackground,
  systemNavigationBarDividerColor: splashBackground,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

const _normalSystemUiStyle = SystemUiOverlayStyle(
  statusBarColor: AppColors.tealColor,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.tealColor,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

class SplashOverlay extends ConsumerStatefulWidget {
  const SplashOverlay({super.key, required this.child})
    : readinessFuture = null,
      duration = _animationDuration;

  @visibleForTesting
  const SplashOverlay.forTesting({
    super.key,
    required this.child,
    @visibleForTesting required this.readinessFuture,
    @visibleForTesting this.duration = _animationDuration,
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
  bool _fadeStarted = false;
  bool _fadeComplete = false;
  bool _skipRequested = false;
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

    _timelineComplete = true;
    _controller
      ..stop()
      ..value = 1;
    _reducedMotionTimer = Timer(_reducedMotionHold, () {
      if (!mounted) return;
      _reducedMotionHoldComplete = true;
      _maybeStartFade();
    });
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _fadeStarted) {
      _fadeComplete = true;
      _removeIfReady();
      return;
    }
    if (status != AnimationStatus.completed ||
        _timelineComplete ||
        _fadeStarted) {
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
  }

  void _maybeStartFade() {
    if (_fadeStarted || _gone || !_ready || !_timelineComplete) return;
    if (_reducedMotion && !_reducedMotionHoldComplete) return;
    _startFade();
  }

  void _handleTap() {
    if (_fadeStarted || _gone) return;
    _skipRequested = true;
    _timelineComplete = true;
    _controller.stop();
    setState(() {});
    _startFade();
  }

  void _startFade() {
    if (_fadeStarted || _gone) return;
    _readinessTimer?.cancel();
    _reducedMotionTimer?.cancel();
    _timelineComplete = true;
    _fadeStarted = true;
    _controller
      ..duration = _fadeDuration
      ..reverse(from: 1);
  }

  void _removeIfReady() {
    if ((!_ready && !_skipRequested) || !_fadeComplete || _gone || !mounted) {
      return;
    }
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
    value: _gone ? _normalSystemUiStyle : _splashSystemUiStyle,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_gone)
          Positioned.fill(
            key: const ValueKey<String>('splash_layer'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              child: Semantics(
                label: 'TransitSync',
                excludeSemantics: true,
                child: AnimatedBuilder(
                  animation: _controller,
                  child: Material(
                    key: const ValueKey<String>('splash_background'),
                    color: splashBackground,
                    child: _SplashScene(
                      controller: _controller,
                      timelineComplete: _timelineComplete,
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
      ],
    ),
  );
}

class _SplashScene extends StatelessWidget {
  const _SplashScene({
    required this.controller,
    required this.timelineComplete,
  });

  final Animation<double> controller;
  final bool timelineComplete;

  @override
  Widget build(BuildContext context) {
    final animationWidth = MediaQuery.sizeOf(context).width * 0.9;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            key: const ValueKey<String>('splash_animation_box'),
            width: animationWidth,
            height: _boxHeight,
            child: _SRoute(controller: controller),
          ),
          const SizedBox(height: 120),
          _SplashName(
            controller: controller,
            timelineComplete: timelineComplete,
          ),
        ],
      ),
    );
  }
}

class _SplashName extends StatelessWidget {
  const _SplashName({required this.controller, required this.timelineComplete});

  final Animation<double> controller;
  final bool timelineComplete;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final value = timelineComplete ? 1.0 : controller.value;
      final nameOpacity = _intervalValue(value, _movementEnd, _nameEnd);
      final underlineProgress = _intervalValue(value, _nameEnd, _underlineEnd);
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
                  color: splashText,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 72,
            height: 6,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 72 * underlineProgress,
                height: 6,
                decoration: BoxDecoration(
                  color: splashAccent,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _SRoute extends StatelessWidget {
  const _SRoute({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final routeWidth = width - _routeInset * 2;
      if (width <= 0 || height <= 0 || routeWidth <= 0) {
        return const SizedBox.shrink();
      }

      final path = _createRoute(routeWidth);
      final metric = path.computeMetrics().first;
      final stationPoints = [
        for (final fraction in _stationFractions)
          metric.getTangentForOffset(metric.length * fraction)!.position,
      ];
      final arrivalTimes = [
        for (final fraction in _stationFractions)
          _animationTimeForRouteFraction(fraction),
      ];

      return RepaintBoundary(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              key: const ValueKey<String>('splash_route_line'),
              size: Size(width, height),
              painter: _RoutePainter(
                path: path,
                metric: metric,
                stationPoints: stationPoints,
                arrivalTimes: arrivalTimes,
                animation: controller,
              ),
            ),
            for (var index = 0; index < _stationFractions.length; index++)
              Positioned(
                left: _routeInset + stationPoints[index].dx - _stationRadius,
                top: stationPoints[index].dy - _stationRadius,
                child: _StationRing(
                  key: ValueKey<String>('splash_station_$index'),
                  controller: controller,
                  fraction: _stationFractions[index],
                ),
              ),
            _TrainMarker(controller: controller, metric: metric),
          ],
        ),
      );
    },
  );
}

class _TrainMarker extends StatelessWidget {
  const _TrainMarker({required this.controller, required this.metric});

  final Animation<double> controller;
  final PathMetric metric;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final progress = _routeProgress(controller.value);
      final position = metric
          .getTangentForOffset(metric.length * progress)!
          .position;
      return Positioned(
        left: _routeInset + position.dx - _trainSize / 2,
        top: position.dy - _trainSize / 2,
        child: Transform.scale(
          scale: _trainBump(progress),
          child: Container(
            key: const ValueKey<String>('splash_train'),
            width: _trainSize,
            height: _trainSize,
            decoration: BoxDecoration(
              color: splashAccent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(
                Icons.directions_subway,
                size: 34,
                color: splashBackground,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _StationRing extends StatelessWidget {
  const _StationRing({
    super.key,
    required this.controller,
    required this.fraction,
  });

  final Animation<double> controller;
  final double fraction;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, child) => Transform.scale(
      scale: _stationScale(_routeProgress(controller.value), fraction),
      child: child,
    ),
    child: SizedBox(
      width: _stationRadius * 2,
      height: _stationRadius * 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: splashBackground,
          shape: BoxShape.circle,
          border: Border.all(color: splashAccent, width: 4),
        ),
      ),
    ),
  );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.path,
    required this.metric,
    required this.stationPoints,
    required this.arrivalTimes,
    required this.animation,
  }) : super(repaint: animation);

  final Path path;
  final PathMetric metric;
  final List<Offset> stationPoints;
  final List<double> arrivalTimes;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(_routeInset, 0);

    final trackPaint = Paint()
      ..color = splashAccent.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(path, trackPaint);

    final routeProgress = _routeProgress(animation.value);
    final trailPaint = Paint()
      ..color = splashAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      metric.extractPath(0, metric.length * routeProgress),
      trailPaint,
    );

    final rippleWindow =
        _rippleDuration.inMicroseconds / _animationDuration.inMicroseconds;
    for (var index = 0; index < _stationFractions.length; index++) {
      final elapsed = animation.value - arrivalTimes[index];
      if (elapsed < 0 || elapsed >= rippleWindow) continue;
      final rippleProgress = elapsed / rippleWindow;
      final ripplePaint = Paint()
        ..color = splashAccent.withValues(alpha: 0.6 * (1 - rippleProgress))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      final radius =
          _stationRadius +
          (32 - _stationRadius) * Curves.easeOutCubic.transform(rippleProgress);
      canvas.drawCircle(stationPoints[index], radius, ripplePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.metric != metric ||
      oldDelegate.animation != animation;
}

Path _createRoute(double width) {
  final path = Path()
    ..moveTo(0, 200)
    ..quadraticBezierTo(width * 0.25, 60, width * 0.5, 120)
    ..quadraticBezierTo(width * 0.75, 180, width, 20);
  return path;
}

double _routeProgress(double animationValue) => Curves.easeInOutCubic.transform(
  (animationValue / _movementEnd).clamp(0.0, 1.0),
);

double _stationScale(double progress, double fraction) {
  if (progress < fraction - 0.04) return 0;
  final reveal = ((progress - (fraction - 0.04)) / 0.04).clamp(0.0, 1.0);
  return Curves.easeOutBack.transform(reveal);
}

double _trainBump(double progress) {
  var nearestStationProximity = 0.0;
  for (final fraction in _stationFractions) {
    final proximity = 1 - ((progress - fraction).abs() / 0.04);
    nearestStationProximity =
        nearestStationProximity > proximity.clamp(0.0, 1.0)
        ? nearestStationProximity
        : proximity.clamp(0.0, 1.0);
  }
  return 1 + 0.12 * nearestStationProximity;
}

double _animationTimeForRouteFraction(double fraction) {
  var low = 0.0;
  var high = _movementEnd;
  for (var step = 0; step < 24; step++) {
    final middle = (low + high) / 2;
    if (_routeProgress(middle) < fraction) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return (low + high) / 2;
}

double _intervalValue(double value, double begin, double end) {
  final progress = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
  return Curves.easeOutCubic.transform(progress);
}
