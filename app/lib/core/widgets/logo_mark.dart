import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 40, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.transit.outline, width: 2),
          ),
          child: Icon(Icons.alt_route, size: size * 0.6, color: colors.onPrimary),
        ),
        if (showName)
          Text(context.l10n.appName, style: context.text.titleLarge),
      ],
    );
  }
}
