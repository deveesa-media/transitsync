import 'package:flutter/material.dart';

import 'app_motion_scope.dart';
import 'motion_tokens.dart';

Widget buildAppPageTransition({
  required BuildContext context,
  required Animation<double> animation,
  required Widget child,
}) {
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
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => buildAppPageTransition(
    context: context,
    animation: animation,
    child: AppMotionScope(key: ObjectKey(route), child: child),
  );
}
