import 'dart:async';

import 'package:flutter/material.dart';

import 'motion.dart';

/// Plays a 0 -> 1 animation once, after an optional [delay], and rebuilds
/// with the eased value. With "reduce motion" it jumps straight to 1.
class AppearBuilder extends StatefulWidget {
  const AppearBuilder({
    super.key,
    required this.builder,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeOutCubic,
  });

  final Widget Function(BuildContext context, double t) builder;
  final Duration delay;
  final Duration duration;
  final Curve curve;

  @override
  State<AppearBuilder> createState() => _AppearBuilderState();
}

class _AppearBuilderState extends State<AppearBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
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
    this.offset = 0.12,
  });

  final Widget child;
  final Duration delay;

  /// Start position, as a fraction of the child's own height.
  final double offset;

  @override
  Widget build(BuildContext context) {
    return AppearBuilder(
      delay: delay,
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
