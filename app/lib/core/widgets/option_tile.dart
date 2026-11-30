import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';
import 'bordered_card.dart';
import '../../theme/app_theme.dart';

/// Large selectable row (theme, language...). Selection also shows a check.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final subtitleColor = isDark
        ? AppColors.mutedOnCardDark
        : AppColors.mutedOnCard;
    final trailingWidget = trailing;
    final title = label.trim().isEmpty
        ? context.l10n.optionTileMissingTitle
        : label;
    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        height: 56,
        child: BorderedCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          onTap: onTap,
          borderColor: selected ? AppColors.primary : null,
          borderWidth: 2,
          borderRadius: BorderRadius.circular(16),
          disableTapAnimation: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon ?? Icons.tune, color: foreground, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.listRowTitle(
                          color: foreground,
                        ).copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.listRowSubtitle(
                            color: subtitleColor,
                          ).copyWith(fontSize: 12),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child:
                      trailingWidget ??
                      (selected
                          ? const Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                            )
                          : const Icon(Icons.chevron_right)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
