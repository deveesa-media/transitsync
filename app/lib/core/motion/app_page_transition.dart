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
    child: SlideTransition(
      position: Tween<Offset>(
        begin: Offset(fromRight ? 0.02 : -0.02, 0),
        end: Offset.zero,
      ).animate(curved),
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
