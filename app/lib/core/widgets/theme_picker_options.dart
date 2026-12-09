import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';

class ThemePickerOptions extends StatelessWidget {
  const ThemePickerOptions({
    super.key,
    required this.selectedThemeMode,
    required this.onChanged,
  });

  final ThemeMode selectedThemeMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ThemeOption(
          optionKey: const ValueKey<String>('theme_picker_dark'),
          label: context.l10n.themeDark,
          icon: Icons.dark_mode_outlined,
          selected: selectedThemeMode == ThemeMode.dark,
          onTap: () => onChanged(ThemeMode.dark),
        ),
        const SizedBox(height: 4),
        _ThemeOption(
          optionKey: const ValueKey<String>('theme_picker_light'),
          label: context.l10n.themeLight,
          icon: Icons.light_mode_outlined,
          selected: selectedThemeMode == ThemeMode.light,
          onTap: () => onChanged(ThemeMode.light),
        ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.optionKey,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final Key optionKey;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: SizedBox(
        key: optionKey,
        height: 56,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Icon(icon, size: 20, color: colors.onSurfaceVariant),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 32,
                        end: 32,
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 20,
                      color: selected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
