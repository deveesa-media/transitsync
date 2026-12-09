import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';
import 'mode_ui.dart';

const _defaultTransportFilterModes = <TransitMode>[
  TransitMode.train,
  TransitMode.metro,
  TransitMode.brt,
  TransitMode.monorail,
  TransitMode.electricTrain,
  TransitMode.tram,
];

class TransportModeFilterChips extends StatelessWidget {
  const TransportModeFilterChips({
    super.key,
    required this.selectedMode,
    required this.onSelected,
    this.modes = _defaultTransportFilterModes,
    this.keyPrefix = 'transport-mode-filter',
    this.scrollable = false,
    this.themeAwareStyle = false,
  });

  final TransitMode? selectedMode;
  final ValueChanged<TransitMode?> onSelected;
  final List<TransitMode> modes;
  final String keyPrefix;
  final bool scrollable;
  final bool themeAwareStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      _buildChip(
        context,
        mode: null,
        label: l10n.modeAll,
        selected: selectedMode == null,
      ),
      for (final mode in modes)
        _buildChip(
          context,
          mode: mode,
          label: switch (mode) {
            TransitMode.electricTrain => l10n.modeElectricTrain,
            TransitMode.tram => l10n.mapFilterTram,
            _ => mode.label(l10n),
          },
          selected: selectedMode == mode,
        ),
    ];

    if (scrollable) {
      return SizedBox(
        height: 48,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 8, children: chips),
        ),
      );
    }

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  Widget _buildChip(
    BuildContext context, {
    required TransitMode? mode,
    required String label,
    required bool selected,
  }) {
    final key = '$keyPrefix-${mode?.name ?? 'all'}';
    final isLightStyle =
        themeAwareStyle && Theme.of(context).brightness == Brightness.light;
    final backgroundColor = isLightStyle
        ? selected
              ? AppColors.primary
              : AppColors.surface
        : AppColors.cardDark;
    final borderColor = selected
        ? AppColors.primary
        : isLightStyle
        ? AppColors.outlineLight
        : AppColors.borderDark;
    final foregroundColor = isLightStyle
        ? AppColors.textOnScaffoldLight
        : selected
        ? AppColors.textOnCardDark
        : AppColors.onSurfaceVariant;
    final iconColor = isLightStyle
        ? AppColors.textOnScaffoldLight
        : selected
        ? AppColors.primary
        : AppColors.mutedOnCardDark;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey<String>(key),
          onTap: () => onSelected(mode),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: selected ? 2 : 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 16,
                  color: iconColor,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  softWrap: true,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
