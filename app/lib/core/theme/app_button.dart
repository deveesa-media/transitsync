import 'package:flutter/material.dart';

import '../motion/app_motion_scope.dart';
import '../../theme/app_theme.dart';

enum AppButtonVariant { primary, secondary, dark, chip }

class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.iconSize,
    this.height = 52,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  }) : variant = AppButtonVariant.primary,
       selected = false;

  const AppButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.iconSize,
    this.height = 52,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  }) : variant = AppButtonVariant.secondary,
       selected = false;

  const AppButton.dark({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.iconSize,
    this.height = 52,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  }) : variant = AppButtonVariant.dark,
       selected = false;

  const AppButton.chip({
    super.key,
    required this.onPressed,
    required this.child,
    required this.selected,
    this.icon,
    this.iconSize,
    this.height = 40,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  }) : variant = AppButtonVariant.chip;

  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;
  final double? iconSize;
  final double height;
  final double? width;
  final BorderRadius borderRadius;
  final AppButtonVariant variant;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = switch (variant) {
      AppButtonVariant.primary => AppColors.primaryAction,
      AppButtonVariant.secondary =>
        isDark ? AppColors.cardDark : AppColors.card,
      AppButtonVariant.dark => AppColors.tealColor,
      AppButtonVariant.chip =>
        selected
            ? AppColors.primaryAction
            : isDark
            ? AppColors.cardDark
            : AppColors.card,
    };
    final foreground = switch (variant) {
      AppButtonVariant.primary => AppColors.primaryActionText,
      AppButtonVariant.secondary =>
        isDark ? AppColors.textOnCardDark : AppColors.text,
      AppButtonVariant.dark => isDark ? Colors.white : AppColors.textOnDark,
      AppButtonVariant.chip =>
        selected
            ? AppColors.primaryActionText
            : isDark
            ? Colors.white
            : AppColors.textOnDark,
    };
    final border = switch (variant) {
      AppButtonVariant.primary => AppColors.primaryButtonBorder,
      AppButtonVariant.secondary =>
        isDark ? AppColors.borderDark : AppColors.fieldBorder,
      AppButtonVariant.dark => AppColors.cardDark,
      AppButtonVariant.chip =>
        selected
            ? AppColors.primaryButtonBorder
            : isDark
            ? AppColors.borderDark
            : AppColors.fieldBorder,
    };
    final isPrimary = variant == AppButtonVariant.primary;
    final isChip = variant == AppButtonVariant.chip;
    final label = DefaultTextStyle.merge(
      style: AppTextStyles.button(color: foreground).copyWith(
        fontSize: isChip ? 14 : 16,
        fontWeight: FontWeight.w700,
        height: 1,
      ),
      textAlign: TextAlign.center,
      child: child,
    );
    final content = icon == null
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: iconSize ?? (isChip ? 16 : 20),
                color: foreground,
              ),
              const SizedBox(width: 12),
              label,
            ],
          );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: TapScale(
        child: Material(
          color: background,
          elevation: isPrimary ? 2 : 0,
          shadowColor: AppColors.buttonShadow,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(color: border, width: isDark ? 1 : 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            borderRadius: borderRadius,
            child: SizedBox(
              width: width,
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isChip ? 14 : 16,
                  vertical: isChip ? 8 : 10,
                ),
                child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
