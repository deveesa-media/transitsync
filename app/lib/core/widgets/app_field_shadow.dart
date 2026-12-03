import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_card.dart';

class AppFieldShadow extends StatelessWidget {
  const AppFieldShadow({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final textTheme = theme.textTheme.apply(
      bodyColor: foreground,
      displayColor: foreground,
    );
    return DecoratedBox(
      decoration: cardDecoration.copyWith(
        color: theme.cardColor,
        borderRadius: borderRadius,
        border: Border.fromBorderSide(
          BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.fieldBorder,
            width: isDark ? 1 : 1.5,
          ),
        ),
      ),
      child: Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            onSurface: foreground,
            onSurfaceVariant: subtitle,
          ),
          textTheme: textTheme,
          iconTheme: theme.iconTheme.copyWith(color: foreground),
        ),
        child: child,
      ),
    );
  }
}
