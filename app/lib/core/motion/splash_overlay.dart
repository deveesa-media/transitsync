import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/startup_provider.dart';
import '../theme/app_colors.dart';

const _animationDuration = Duration(milliseconds: 2800);
const _fadeDuration = Duration(milliseconds: 350);
const _readinessLimit = Duration(seconds: 8);
const _reducedMotionHoldDuration = Duration(milliseconds: 700);
const _rippleDuration = Duration(milliseconds: 350);
const _stationPopDuration = Duration(milliseconds: 250);
const _trainTravelEnd = 0.72;
const _nameRevealEnd = 0.98;
const _stationWindow = 0.04;
const _routeFractions = <double>[0, 0.34, 0.67, 1];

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
  @visibleForTesting
  final Future<void>? readinessFuture;
  @visibleForTesting
  final Duration duration;

  @override
  ConsumerState<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends ConsumerState<SplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _readinessTimer;
  Timer? _reducedMotionHoldTimer;
  bool _reducedMotionResolved = false;
  bool _reducedMotionHoldComplete = true;
  bool _timelineComplete = false;
  bool _ready = false;
  bool _fadeStarted = false;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleAnimationStatus)
      ..forward();
    _readinessTimer = Timer(_readinessLimit, () {
      debugPrint('Splash startup readiness timed out after $_readinessLimit.');
      _markReady();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final Future<void> readiness =
          widget.readinessFuture ?? ref.read(startupReadinessProvider.future);
      unawaited(
        readiness.then<void>(
          (_) => _markReady(),
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Splash startup readiness failed: $error\n$stackTrace');
            _markReady();
          },
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reducedMotionResolved) return;
    _reducedMotionResolved = true;
    if (!MediaQuery.disableAnimationsOf(context)) return;

    _reducedMotionHoldComplete = false;
    _timelineComplete = true;
    _controller
      ..stop()
      ..value = 1;
    _reducedMotionHoldTimer = Timer(_reducedMotionHoldDuration, () {
      if (!mounted) return;
      _reducedMotionHoldComplete = true;
      _maybeStartFade();
    });
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (_fadeStarted && status == AnimationStatus.completed) {
      _removeIfReady();
      return;
    }
    if (_fadeStarted) return;
    if (status != AnimationStatus.completed ||
        _timelineComplete ||
        _fadeStarted) {
      return;
    }

    _timelineComplete = true;
    if (mounted) setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (mounted) _maybeStartFade();
      });
    });
  }

  void _markReady() {
    if (!mounted || _ready) return;
    _readinessTimer?.cancel();
    setState(() => _ready = true);
    _maybeStartFade();
  }

  void _handleSkip() {
    if (_fadeStarted || _gone) return;
    _timelineComplete = true;
    _controller
      ..stop()
      ..value = 1;
    setState(() {});
    _maybeStartFade();
  }

  void _maybeStartFade() {
    if (_fadeStarted ||
        _gone ||
        !_ready ||
        !_timelineComplete ||
        !_reducedMotionHoldComplete) {
      return;
    }
    _startFade();
  }

  void _startFade() {
    if (_fadeStarted || _gone) return;
    _readinessTimer?.cancel();
    _reducedMotionHoldTimer?.cancel();
    _fadeStarted = true;
    _controller
      ..stop()
      ..duration = _fadeDuration
      ..value = 0;
    setState(() {});
    _controller.forward();
  }

  void _removeIfReady() {
    if (!_ready || _gone || !mounted) return;
    setState(() => _gone = true);
  }

  @override
  void dispose() {
    _readinessTimer?.cancel();
    _reducedMotionHoldTimer?.cancel();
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
              onTap: _handleSkip,
              child: Semantics(
                label: 'TransitSync',
                excludeSemantics: true,
                child: AnimatedBuilder(
                  animation: _controller,
                  child: Material(
                    key: const ValueKey<String>('splash_background'),
                    color: splashBackground,
                    child: _OpeningScene(
                      controller: _controller,
                      timelineComplete: _timelineComplete,
                      duration: widget.duration,
                    ),
                  ),
                  builder: (context, child) => Opacity(
                    key: const ValueKey<String>('splash_overlay_opacity'),
                    opacity: _fadeStarted ? 1 - _controller.value : 1,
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

class _OpeningScene extends StatelessWidget {
  const _OpeningScene({
    required this.controller,
    required this.timelineComplete,
    required this.duration,
  });

  final Animation<double> controller;
  final bool timelineComplete;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        if (!availableWidth.isFinite ||
            availableWidth <= 0 ||
            !constraints.maxHeight.isFinite ||
            constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }

        final animationBoxWidth = availableWidth * 0.9;
        if (animationBoxWidth <= 0) return const SizedBox.shrink();

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                key: const ValueKey<String>('splash_animation_box'),
                width: animationBoxWidth,
                height: 260,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: LayoutBuilder(
                    builder: (context, routeConstraints) {
                      final routeWidth = routeConstraints.maxWidth;
                      if (routeWidth <= 0 || routeConstraints.maxHeight <= 0) {
                        return const SizedBox.shrink();
                      }

                      final geometry = _RouteGeometry.create(routeWidth);
                      return AnimatedBuilder(
                        animation: controller,
                        builder: (context, _) {
                          final value = timelineComplete
                              ? 1.0
                              : controller.value;
                          final progress = _trainProgress(value);
                          final trainPosition = geometry.metric
                              .getTangentForOffset(
                                geometry.metric.length * progress,
                              )!
                              .position;
                          final bump = _trainBump(progress);
                          final trainScale = 1 + 0.12 * bump;

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    painter: _RoutePainter(
                                      controller: controller,
                                      geometry: geometry,
                                      timelineComplete: timelineComplete,
                                    ),
                                  ),
                                ),
                              ),
                              for (final station in geometry.stations) ...[
                                _buildRipple(station, value),
                                _buildStationRing(station, value),
                              ],
                              Positioned(
                                left: trainPosition.dx - 30,
                                top: trainPosition.dy - 30,
                                child: Transform.scale(
                                  scale: trainScale,
                                  child: Container(
                                    key: const ValueKey<String>('splash_train'),
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.directions_subway,
                                      size: 34,
                                      color: splashBackground,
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
                ),
              ),
              const SizedBox(height: 96),
              AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final value = timelineComplete ? 1.0 : controller.value;
                  final nameProgress = const Interval(
                    _trainTravelEnd,
                    _nameRevealEnd,
                    curve: Curves.easeOutCubic,
                  ).transform(value);
                  return Opacity(
                    key: const ValueKey<String>('splash_name'),
                    opacity: nameProgress,
                    child: Transform.translate(
                      offset: Offset(0, 24 * (1 - nameProgress)),
                      child: const Text(
                        'TransitSync',
                        style: TextStyle(
                          color: splashText,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final value = timelineComplete ? 1.0 : controller.value;
                  final underlineProgress = const Interval(
                    0.84,
                    _nameRevealEnd,
                    curve: Curves.easeOutCubic,
                  ).transform(value);
                  return Container(
                    key: const ValueKey<String>('splash_underline'),
                    width: 72 * underlineProgress,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRipple(_RouteStation station, double value) {
    final age = _rippleAge(value, station.arrivalTime, duration);
    final opacity = age < 0 || age >= 1 ? 0.0 : 0.6 * (1 - age);
    return Positioned(
      left: station.position.dx - 32,
      top: station.position.dy - 32,
      child: Opacity(
        key: ValueKey<String>('splash_ripple_${station.index}'),
        opacity: opacity,
        child: CustomPaint(
          size: const Size.square(64),
          painter: _ArrivalRipplePainter(
            controller: controller,
            arrivalTime: station.arrivalTime,
            duration: duration,
            timelineComplete: timelineComplete,
          ),
        ),
      ),
    );
  }

  Widget _buildStationRing(_RouteStation station, double value) {
    final scale = _stationScale(value, station.popStartTime, duration);
    return Positioned(
      left: station.position.dx - 12,
      top: station.position.dy - 12,
      child: Transform.scale(
        key: ValueKey<String>('splash_station_${station.index}'),
        scale: scale,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: splashBackground,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 4),
          ),
        ),
      ),
    );
  }
}

class _RouteGeometry {
  _RouteGeometry({
    required this.path,
    required this.metric,
    required this.stations,
  });

  factory _RouteGeometry.create(double width) {
    final path = Path()
      ..moveTo(0, 200)
      ..quadraticBezierTo(width * 0.25, 60, width * 0.5, 120)
      ..quadraticBezierTo(width * 0.75, 180, width, 20);
    final metric = path.computeMetrics().first;
    final stations = List<_RouteStation>.generate(_routeFractions.length, (
      index,
    ) {
      final fraction = _routeFractions[index];
      final position = metric
          .getTangentForOffset(metric.length * fraction)!
          .position;
      final popThreshold = (fraction - _stationWindow).clamp(0.0, 1.0);
      return _RouteStation(
        index: index,
        position: position,
        arrivalTime: _trainTravelEnd * _inverseEaseInOutCubic(fraction),
        popStartTime:
            _trainTravelEnd * _inverseEaseInOutCubic(popThreshold.toDouble()),
      );
    }, growable: false);
    return _RouteGeometry(path: path, metric: metric, stations: stations);
  }

  final Path path;
  final PathMetric metric;
  final List<_RouteStation> stations;
}

class _RouteStation {
  const _RouteStation({
    required this.index,
    required this.position,
    required this.arrivalTime,
    required this.popStartTime,
  });

  final int index;
  final Offset position;
  final double arrivalTime;
  final double popStartTime;
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.controller,
    required this.geometry,
    required this.timelineComplete,
  }) : super(repaint: controller);

  final Animation<double> controller;
  final _RouteGeometry geometry;
  final bool timelineComplete;

  @override
  void paint(Canvas canvas, Size size) {
    final value = timelineComplete ? 1.0 : controller.value;
    final progress = _trainProgress(value);
    canvas.drawPath(
      geometry.path,
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final travelledLength = geometry.metric.length * progress;
    if (travelledLength <= 0) return;
    canvas.drawPath(
      geometry.metric.extractPath(0, travelledLength),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.timelineComplete != timelineComplete;
}

class _ArrivalRipplePainter extends CustomPainter {
  _ArrivalRipplePainter({
    required this.controller,
    required this.arrivalTime,
    required this.duration,
    required this.timelineComplete,
  }) : super(repaint: controller);

  final Animation<double> controller;
  final double arrivalTime;
  final Duration duration;
  final bool timelineComplete;

  @override
  void paint(Canvas canvas, Size size) {
    final value = timelineComplete ? 1.0 : controller.value;
    final age = _rippleAge(value, arrivalTime, duration);
    if (age < 0 || age >= 1) return;
    final radius = 12 + 20 * Curves.easeOutCubic.transform(age);
    canvas.drawCircle(
      size.center(Offset.zero),
      radius,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _ArrivalRipplePainter oldDelegate) =>
      oldDelegate.arrivalTime != arrivalTime ||
      oldDelegate.duration != duration ||
      oldDelegate.timelineComplete != timelineComplete;
}

double _trainProgress(double value) {
  final travelProgress = (value / _trainTravelEnd).clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(travelProgress.toDouble());
}

double _trainBump(double progress) {
  var bump = 0.0;
  for (final fraction in _routeFractions) {
    bump = math.max(
      bump,
      math.max(0.0, 1 - (progress - fraction).abs() / _stationWindow),
    );
  }
  return bump;
}

double _stationScale(double value, double startTime, Duration duration) {
  final popLength =
      _stationPopDuration.inMicroseconds / duration.inMicroseconds;
  final progress = ((value - startTime) / popLength).clamp(0.0, 1.0);
  if (progress <= 0) return 0;
  return Curves.easeOutBack
      .transform(progress.toDouble())
      .clamp(0.0, 1.12)
      .toDouble();
}

double _rippleAge(double value, double arrivalTime, Duration duration) {
  final rippleLength = _rippleDuration.inMicroseconds / duration.inMicroseconds;
  return (value - arrivalTime) / rippleLength;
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
