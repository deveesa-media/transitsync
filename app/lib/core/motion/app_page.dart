import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'motion.dart';
import 'motion_tokens.dart';

/// Screen transition: fade + slide in from the reading direction.
/// Instant when "reduce motion" is on.
CustomTransitionPage<void> appPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: MotionTokens.normal,
    reverseTransitionDuration: MotionTokens.normal,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (reduceMotion(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionTokens.standardCurve,
      );
      final fromRight = Directionality.of(context) == TextDirection.ltr;
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(fromRight ? 0.08 : -0.08, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
