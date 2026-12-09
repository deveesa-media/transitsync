import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../utils/context_extensions.dart';
import '../../theme/app_theme.dart';
import 'bordered_card.dart';
import 'mode_ui.dart';

class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.titleContent,
    this.subtitle,
    this.icon = Icons.directions_transit_outlined,
    this.mode,
    this.leading,
    this.trailing,
    this.details,
    this.onTap,
    this.selected = false,
    this.showArrow = true,
    this.textColor,
    this.subtitleTextColor,
    this.margin = EdgeInsets.zero,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final Widget? titleContent;
  final String? subtitle;
  final IconData icon;
  final TransitMode? mode;
  final Widget? leading;
  final Widget? trailing;
  final Widget? details;
  final VoidCallback? onTap;
  final bool selected;
  final bool showArrow;
  final Color? textColor;
  final Color? subtitleTextColor;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleText = title.trim().isEmpty
        ? context.l10n.optionTileMissingTitle
        : title;
    final foreground =
        textColor ?? (isDark ? AppColors.textOnCardDark : AppColors.textOnCard);
    final iconForeground = AppColors.textOnCard;
    final subtitleColor =
        subtitleTextColor ??
        (isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard);
    final accent = AppColors.accent(Theme.of(context).brightness);
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: BorderedCard(
        onTap: onTap,
        borderColor: selected ? AppColors.primary : null,
        borderWidth: 2,
        borderRadius: BorderRadius.circular(16),
        margin: margin,
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (mode case final mode?)
                  ModeIcon(mode: mode, size: 48)
                else
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: leading == null
                        ? IconTheme.merge(
                            data: IconThemeData(
                              size: context.scaleIcon(22),
                              color: iconForeground,
                            ),
                            child: Icon(icon, color: iconForeground, size: 22),
                          )
                        : IconTheme.merge(
                            data: IconThemeData(
                              color: iconForeground,
                              opacity: 1,
                            ),
                            child: leading!,
                          ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        titleContent ??
                            Text(
                              titleText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.listRowTitle(
                                color: foreground,
                              ),
                            ),
                        if (subtitle case final subtitle?
                            when subtitle.trim().isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.listRowSubtitle(
                              color: subtitleColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconTheme.merge(
                        data: IconThemeData(color: foreground, opacity: 1),
                        child: trailing!,
                      ),
                    ),
                  ),
                if (showArrow) Icon(Icons.chevron_right, color: foreground),
              ],
            ),
            if (details != null) ...[const SizedBox(height: 10), details!],
          ],
        ),
      ),
    );
  }
}
