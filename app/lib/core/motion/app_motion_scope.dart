import 'dart:collection';

import 'package:flutter/material.dart';

import 'appear_builder.dart';
import 'motion_tokens.dart';

class AppMotionScope extends StatefulWidget {
  const AppMotionScope({
    super.key,
    required this.child,
    this.staggerStep = MotionTokens.staggerStep,
    this.staggerLimit = MotionTokens.staggerLimit,
  });

  final Widget child;
  final Duration staggerStep;
  final int staggerLimit;

  static int? indexFor(BuildContext context, Object identity) => context
      .findAncestorStateOfType<_AppMotionScopeState>()
      ?.indexFor(identity);

  static Duration staggerStepFor(BuildContext context) =>
      context.findAncestorWidgetOfExactType<AppMotionScope>()?.staggerStep ??
      MotionTokens.staggerStep;

  static int staggerLimitFor(BuildContext context) =>
      context.findAncestorWidgetOfExactType<AppMotionScope>()?.staggerLimit ??
      MotionTokens.staggerLimit;

  @override
  State<AppMotionScope> createState() => _AppMotionScopeState();
}

class _AppMotionScopeState extends State<AppMotionScope> {
  final HashMap<Object, int> _indices = HashMap<Object, int>.identity();

  int indexFor(Object identity) =>
      _indices.putIfAbsent(identity, () => _indices.length);

  @override
  Widget build(BuildContext context) => widget.child;
}

class TapScale extends StatefulWidget {
  const TapScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  final Set<int> _activePointers = <int>{};

  void _updatePointer(int pointer, bool isDown) {
    if (!widget.enabled) return;
    setState(() {
      if (isDown) {
        _activePointers.add(pointer);
      } else {
        _activePointers.remove(pointer);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: (event) => _updatePointer(event.pointer, true),
      onPointerUp: (event) => _updatePointer(event.pointer, false),
      onPointerCancel: (event) => _updatePointer(event.pointer, false),
      child: AnimatedScale(
        scale: _activePointers.isNotEmpty ? widget.scale : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class StaggeredCard extends StatelessWidget {
  const StaggeredCard({
    super.key,
    required this.identity,
    required this.index,
    required this.child,
    this.staggerStep = MotionTokens.staggerStep,
    this.staggerLimit = MotionTokens.staggerLimit,
  });

  final String identity;
  final int? index;
  final Widget child;
  final Duration staggerStep;
  final int staggerLimit;

  @override
  Widget build(BuildContext context) {
    final index = this.index;
    if (index == null) return child;
    return StaggeredReveal(
      identity: identity,
      index: index,
      staggerStep: staggerStep,
      staggerLimit: staggerLimit,
      child: child,
    );
  }
}
