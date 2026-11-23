import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';
import 'bordered_card.dart';
import 'option_tile.dart';

/// Theme, language and text size. Used by the passenger settings screen and
/// by the admin settings dialog.
class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({super.key});

  /// Languages are always shown in their own language.
  static const _languages = <({String code, String name})>[
    (code: 'ar', name: 'العربية'),
    (code: 'en', name: 'English'),
    (code: 'fr', name: 'Français'),
    (code: 'es', name: 'Español'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final currentLanguage = settings.locale?.languageCode;

    Widget title(String text) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Text(text, style: context.text.headlineSmall),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        title(l10n.appearance),
        OptionTile(
          label: l10n.themeSystem,
          icon: Icons.brightness_auto,
          selected: settings.themeMode == ThemeMode.system,
          onTap: () => notifier.setThemeMode(ThemeMode.system),
        ),
        OptionTile(
          label: l10n.themeLight,
          icon: Icons.light_mode,
          selected: settings.themeMode == ThemeMode.light,
          onTap: () => notifier.setThemeMode(ThemeMode.light),
        ),
        OptionTile(
          label: l10n.themeDark,
          icon: Icons.dark_mode,
          selected: settings.themeMode == ThemeMode.dark,
          onTap: () => notifier.setThemeMode(ThemeMode.dark),
        ),
        const SizedBox(height: AppSpacing.sm),
        title(l10n.language),
        OptionTile(
          label: l10n.languageSystem,
          icon: Icons.phone_android,
          selected: currentLanguage == null,
          onTap: () => notifier.setLocale(null),
        ),
        for (final language in _languages)
          OptionTile(
            label: language.name,
            icon: Icons.translate,
            selected: currentLanguage == language.code,
            onTap: () => notifier.setLocale(Locale(language.code)),
          ),
        const SizedBox(height: AppSpacing.sm),
        title(l10n.largeText),
        BorderedCard(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.largeText, style: context.text.titleMedium),
            subtitle: Text(l10n.largeTextHint),
            value: settings.largeText,
            onChanged: notifier.setLargeText,
          ),
        ),
        BorderedCard(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.reduceMotion, style: context.text.titleMedium),
            subtitle: Text(l10n.reduceMotionHint),
            value: settings.reduceMotion,
            onChanged: notifier.setReduceMotion,
          ),
        ),
      ],
    );
  }
}
