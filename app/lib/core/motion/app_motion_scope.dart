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
  final Map<Object, int> _indices = Map<Object, int>.identity();

  int indexFor(Object identity) =>
      _indices.putIfAbsent(identity, () => _indices.length);

  @override
  Widget build(BuildContext context) => widget.child;
}

class TapScale extends StatelessWidget {
  const TapScale({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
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
