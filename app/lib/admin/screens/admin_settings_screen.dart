import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/context_extensions.dart';
import '../../core/widgets/language_picker_options.dart';
import '../../core/widgets/option_tile.dart';
import '../auth_provider.dart';
import '../admin_settings_provider.dart';
import '../admin_strings.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final strings = AdminStrings.of(context);
    final settings = ref.watch(adminSettingsProvider);
    final notifier = ref.read(adminSettingsProvider.notifier);

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: context.text.titleLarge?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const SizedBox(height: 12),
          children[index],
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          strings.adminSettings,
          style: context.text.headlineSmall?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        section(l10n.appearance, [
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
        ]),
        section(l10n.language, [
          LanguagePickerOptions(
            key: const ValueKey<String>('admin_language_picker'),
            systemLabel: l10n.languageSystem,
            selectedLanguageCode: settings.locale?.languageCode,
            onChanged: notifier.setLocale,
          ),
        ]),
        OptionTile(
          label: strings.signOut,
          icon: Icons.logout,
          selected: false,
          onTap: () {
            ref.read(adminAuthProvider.notifier).signOut();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
