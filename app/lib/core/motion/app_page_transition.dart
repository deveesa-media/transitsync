import 'package:flutter/material.dart';

Widget buildAppPageTransition({
  required BuildContext context,
  required Animation<double> animation,
  required Widget child,
}) => child;

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
