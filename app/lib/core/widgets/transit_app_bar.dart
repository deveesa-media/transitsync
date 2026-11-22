import 'package:flutter/material.dart';

class TransitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TransitAppBar({super.key, this.title, this.actions});

  final Widget? title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title,
      actions: actions,
      toolbarHeight: kToolbarHeight + 8,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    );
  }
}
