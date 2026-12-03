import 'package:flutter/material.dart';

import '../motion/app_motion_scope.dart';
import '../../theme/app_theme.dart';

const BoxDecoration cardDecoration = BoxDecoration(
  color: AppColors.card,
  border: Border.fromBorderSide(
    BorderSide(color: AppColors.fieldBorder, width: 1.5),
  ),
  borderRadius: BorderRadius.all(Radius.circular(16)),
  boxShadow: [
    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
  ],
);

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.color,
    this.onTap,
    this.hardShadow = false,
    this.borderColor,
    this.borderWidth = 1.5,
    this.leftBorderWidth = 0,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.disableTapAnimation = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final VoidCallback? onTap;
  final bool hardShadow;
  final Color? borderColor;
  final double borderWidth;
  final double leftBorderWidth;
  final BorderRadius borderRadius;
  final bool disableTapAnimation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final bodyForeground = isDark
        ? AppColors.bodyOnScaffoldDark
        : AppColors.textOnCard;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final surface = color ?? (isDark ? AppColors.cardDark : AppColors.card);
    final defaultBorder = isDark ? AppColors.borderDark : AppColors.fieldBorder;
    final radius = borderRadius;
    final decoration = cardDecoration.copyWith(
      color: surface,
      borderRadius: radius,
      border: Border.fromBorderSide(
        BorderSide(
          color: borderColor ?? defaultBorder,
          width: borderColor == null ? (isDark ? 1 : 1.5) : borderWidth,
        ),
      ),
    );
    final textTheme = theme.textTheme.apply(
      bodyColor: bodyForeground,
      displayColor: foreground,
    );
    final content = Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: foreground,
          onSurfaceVariant: subtitle,
        ),
        textTheme: textTheme,
        cardColor: surface,
        iconTheme: theme.iconTheme.copyWith(color: foreground),
        listTileTheme: ListTileThemeData(
          textColor: foreground,
          iconColor: foreground,
          selectedColor: foreground,
        ),
      ),
      child: DefaultTextStyle(
        style: textTheme.bodyMedium!.copyWith(color: bodyForeground),
        child: Material(
          color: Colors.transparent,
          child: onTap == null
              ? Padding(padding: padding, child: child)
              : InkWell(
                  onTap: onTap,
                  borderRadius: radius,
                  child: Padding(padding: padding, child: child),
                ),
        ),
      ),
    );
    final card = Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: decoration,
        child: ClipRRect(borderRadius: radius, child: content),
      ),
    );
    final scalableCard = TapScale(
      enabled: onTap != null && !disableTapAnimation,
      child: card,
    );
    final index = AppMotionScope.indexFor(context, this);
    return StaggeredCard(
      identity: 'app-card-$index',
      index: index,
      staggerStep: AppMotionScope.staggerStepFor(context),
      staggerLimit: AppMotionScope.staggerLimitFor(context),
      child: scalableCard,
    );
  }
}
