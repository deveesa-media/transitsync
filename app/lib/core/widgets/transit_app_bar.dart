import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class TransitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TransitAppBar({
    super.key,
    this.title,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.toolbarHeight = kToolbarHeight + 8,
  });

  final Widget? title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? Navigator.canPop(context);
    final headerActions = actions
        ?.map(
          (action) => IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.tealColor,
                foregroundColor: Colors.white,
                fixedSize: const Size(40, 40),
                minimumSize: const Size(40, 40),
                maximumSize: const Size(40, 40),
                padding: EdgeInsets.zero,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
            child: action,
          ),
        )
        .toList();
    return AppBar(
      title: title == null
          ? null
          : DefaultTextStyle.merge(
              style: AppTextStyles.appBarTitle(
                color: foregroundColor ?? Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: title!,
            ),
      leading: canPop
          ? SizedBox.square(
              dimension: 40,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  fixedSize: const Size(40, 40),
                  minimumSize: const Size(40, 40),
                  maximumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            )
          : null,
      automaticallyImplyLeading: false,
      actions: headerActions,
      backgroundColor: backgroundColor ?? AppColors.tealColor,
      foregroundColor: foregroundColor ?? Colors.white,
      toolbarHeight: toolbarHeight,
      centerTitle: true,
      scrolledUnderElevation: 0,
    );
  }
}
