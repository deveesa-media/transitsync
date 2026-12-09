import 'dart:async';

import 'package:flutter/material.dart';

import 'motion_tokens.dart';

/// Plays a 0 -> 1 animation once, after an optional [delay], and rebuilds
/// with the eased value.
class AppearBuilder extends StatefulWidget {
  const AppearBuilder({
    super.key,
    required this.builder,
    this.delay = Duration.zero,
    this.duration = MotionTokens.slow,
    this.curve = MotionTokens.standardCurve,
    this.keepAlive = false,
  });

  final Widget Function(BuildContext context, double t) builder;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final bool keepAlive;

  @override
  State<AppearBuilder> createState() => _AppearBuilderState();
}

class _AppearBuilderState extends State<AppearBuilder>
    with
        SingleTickerProviderStateMixin,
        AutomaticKeepAliveClientMixin<AppearBuilder> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;
  bool _started = false;

  @override
  bool get wantKeepAlive => widget.keepAlive;

  @override
  void didUpdateWidget(covariant AppearBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keepAlive != widget.keepAlive) updateKeepAlive();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started ||
        widget.duration == Duration.zero ||
        !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _started = true;
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.duration == Duration.zero ||
        MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, 1);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          widget.builder(context, widget.curve.transform(_controller.value)),
    );
  }
}

/// Fade + small slide up. Use [delay] to make a list enter one by one.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 0.02,
    this.keepAlive = false,
  });

  final Widget child;
  final Duration delay;

  /// Start position, as a fraction of the child's own height.
  final double offset;
  final bool keepAlive;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AppearBuilder(
      delay: delay,
      keepAlive: keepAlive,
      builder: (context, t) => Opacity(
        opacity: t.clamp(0.0, 1.0).toDouble(),
        child: FractionalTranslation(
          translation: Offset(0, (1 - t) * offset),
          child: child,
        ),
      ),
    );
  }
}

class StaggeredReveal extends StatelessWidget {
  const StaggeredReveal({
    super.key,
    required this.identity,
    required this.index,
    required this.child,
    this.staggerStep = MotionTokens.staggerStep,
    this.staggerLimit = MotionTokens.staggerLimit,
  });

  final String identity;
  final int index;
  final Widget child;
  final Duration staggerStep;
  final int staggerLimit;

  @override
  Widget build(BuildContext context) {
    if (index >= staggerLimit) return child;
    return Reveal(
      key: ValueKey(identity),
      delay: MotionTokens.staggerDelay(index, step: staggerStep),
      keepAlive: true,
      child: child,
    );
  }
}
