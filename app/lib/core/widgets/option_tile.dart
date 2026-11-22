import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';
import 'bordered_card.dart';

/// Large selectable row (theme, language...). The selected one turns yellow
/// and shows a check mark, so selection is not shown by color alone.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.onPrimary : null;
    return Semantics(
      button: true,
      selected: selected,
      child: BorderedCard(
        onTap: onTap,
        color: selected ? colors.primary : null,
        child: Row(
          spacing: 12,
          children: [
            if (icon != null) Icon(icon, color: foreground),
            Expanded(
              child: Text(
                label,
                style: context.text.titleMedium?.copyWith(color: foreground),
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: foreground),
          ],
        ),
      ),
    );
  }
}
