import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_motion_scope.dart';

/// Screen transition: fade + slide in from the reading direction.
CustomTransitionPage<void> appPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: AppMotionScope(child: child),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        child,
  );
}
