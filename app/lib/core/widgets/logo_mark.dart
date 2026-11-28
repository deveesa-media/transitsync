import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../utils/context_extensions.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = 40,
    this.showName = true,
    this.onCard = false,
  });

  final double size;
  final bool showName;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Container(
          key: const ValueKey<String>('logo-mark-circle'),
          width: size,
          height: size,
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: AppColors.scaffoldDark,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
          ),
        ),
        if (showName)
          Text(
            context.l10n.appName,
            style: context.text.titleLarge?.copyWith(
              color: onCard
                  ? isDark
                        ? AppColors.textOnCardDark
                        : AppColors.textOnCard
                  : isDark
                  ? AppColors.textOnScaffoldDark
                  : AppColors.tealColor,
            ),
          ),
      ],
    );
  }
}
