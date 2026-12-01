import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/startup_provider.dart';
import '../theme/app_colors.dart';

const _animationDuration = Duration(milliseconds: 2600);
const _fadeDuration = Duration(milliseconds: 350);
const _readinessLimit = Duration(seconds: 8);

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
  bool _reducedMotion = false;
  bool _timelineComplete = false;
  bool _ready = false;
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
    unawaited(
      readiness.then<void>(
        (_) => _markReady(),
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Splash startup readiness failed: $error');
          _markReady();
        },
      ),
    );
  }

  bool _reducedMotionResolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reducedMotionResolved) return;
    _reducedMotionResolved = true;
    if (!MediaQuery.disableAnimationsOf(context)) return;

    _reducedMotion = true;
    _timelineComplete = true;
    _controller
      ..stop()
      ..duration = Duration.zero
      ..value = 1;
    if (_ready) setState(() => _gone = true);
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
    if (_fadeStarted || _gone || !_ready || !_timelineComplete) {
      return;
    }
    if (_reducedMotion) {
      setState(() => _gone = true);
      return;
    }
    _startFade();
  }

  void _startFade() {
    if (_fadeStarted || _gone) return;
    _readinessTimer?.cancel();
    _fadeStarted = true;
    _controller
      ..duration = _fadeDuration
      ..reverse(from: 1);
  }

  void _removeIfReady() {
    if (!_ready || !_fadeComplete || _gone || !mounted) return;
    setState(() => _gone = true);
  }

  @override
  void dispose() {
    _readinessTimer?.cancel();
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
        final width = constraints.maxWidth;
        if (width <= 0 || constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            const Spacer(),
            SizedBox(
              key: const ValueKey<String>('splash_animation_box'),
              width: width,
              height: 80,
              child: ClipRect(
                key: const ValueKey<String>('splash_track_clip'),
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final value = timelineComplete ? 1.0 : controller.value;
                    final trainProgress = const Interval(
                      0,
                      1600 / 2600,
                      curve: Curves.linear,
                    ).transform(value);
                    final trainLeft = -100 + (width + 200) * trainProgress;
                    return Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 38,
                          child: Container(height: 4, color: splashAccent),
                        ),
                        Positioned(
                          left: trainLeft,
                          top: 10,
                          child: Container(
                            key: const ValueKey<String>('splash_train'),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: splashAccent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.directions_subway,
                              size: 34,
                              color: splashBackground,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),
            AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final value = timelineComplete ? 1.0 : controller.value;
                final nameProgress = const Interval(
                  1600 / 2600,
                  2300 / 2600,
                  curve: Curves.easeOutCubic,
                ).transform(value);
                return Opacity(
                  key: const ValueKey<String>('splash_name'),
                  opacity: nameProgress,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - nameProgress)),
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
                final nameProgress = const Interval(
                  1600 / 2600,
                  2300 / 2600,
                  curve: Curves.easeOutCubic,
                ).transform(value);
                final subtitleProgress = ((nameProgress - 0.45) / 0.55).clamp(
                  0.0,
                  1.0,
                );
                return Opacity(
                  key: const ValueKey<String>('splash_subtitle'),
                  opacity: subtitleProgress,
                  child: const Text(
                    'Smart Transit, Simplified',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 16,
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
          ],
        );
      },
    );
  }
}
