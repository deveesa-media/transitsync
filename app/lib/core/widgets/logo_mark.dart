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
        Hero(
          tag: 'app_logo',
          child: ClipRRect(
            key: const ValueKey<String>('logo-mark-circle'),
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/logo.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (showName)
          Flexible(
            child: Text(
              context.l10n.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleLarge?.copyWith(
                color: onCard
                    ? isDark
                          ? AppColors.textOnCardDark
                          : AppColors.textOnCard
                    : isDark
                    ? AppColors.textOnScaffoldDark
                    : AppColors.textOnScaffoldLight,
              ),
            ),
          ),
      ],
    );
  }
}
