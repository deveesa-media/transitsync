import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_motion_scope.dart';
import 'motion_tokens.dart';

/// Screen transition: fade + slide in from the reading direction.
CustomTransitionPage<void> appPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: AppMotionScope(child: child),
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionTokens.standardCurve,
      );
      final fromRight = Directionality.of(context) == TextDirection.ltr;
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              fromRight ? (1 - curved.value) * 4 : -(1 - curved.value) * 4,
              (1 - curved.value) * 20,
            ),
            child: child,
          ),
          child: child,
        ),
      );
    },
  );
}
