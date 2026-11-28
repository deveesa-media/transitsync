import 'package:flutter/material.dart';

import '../localization/app_languages.dart';
import 'option_tile.dart';

class LanguagePickerOptions extends StatelessWidget {
  const LanguagePickerOptions({
    super.key,
    required this.systemLabel,
    required this.selectedLanguageCode,
    required this.onChanged,
  });

  final String systemLabel;
  final String? selectedLanguageCode;
  final ValueChanged<Locale?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey<String>('language-picker-options'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      OptionTile(
        label: systemLabel,
        icon: Icons.phone_android,
        selected: selectedLanguageCode == null,
        onTap: () => onChanged(null),
      ),
      for (final language in appLanguages)
        OptionTile(
          label: language.name,
          icon: Icons.translate,
          selected: selectedLanguageCode == language.code,
          onTap: () => onChanged(Locale(language.code)),
        ),
    ],
  );
}
