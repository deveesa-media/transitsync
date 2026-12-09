import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/admin_page.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/language_picker_options.dart';
import '../../core/widgets/theme_picker_options.dart';
import '../admin_settings_provider.dart';
import '../admin_theme_provider.dart';
import '../admin_strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/preferences_service.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final strings = AdminStrings.of(context);
    final settings = ref.watch(adminSettingsProvider);
    final appSettings = ref.watch(settingsProvider);
    final notifier = ref.read(adminSettingsProvider.notifier);
    final themeProvider = ref.watch(adminThemeProvider);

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

    return AdminPage(
      title: strings.adminSettings,
      children: [
        ListenableBuilder(
          listenable: themeProvider,
          builder: (context, _) => section(l10n.appearance, [
            ThemePickerOptions(
              selectedThemeMode: themeProvider.themeMode,
              onChanged: (mode) => _setThemeMode(context, themeProvider, mode),
            ),
          ]),
        ),
        section(l10n.language, [
          LanguagePickerOptions(
            key: const ValueKey<String>('admin_language_picker'),
            systemLabel: l10n.languageSystem,
            selectedLanguageCode: settings.locale.languageCode,
            onChanged: notifier.setLocale,
          ),
        ]),
        section(l10n.settingsFontSize, [
          Column(
            key: const ValueKey<String>('admin_text_scale_picker'),
            children: [
              for (final scale in PreferencesService.allowedTextScales) ...[
                if (scale != PreferencesService.allowedTextScales.first)
                  const SizedBox(height: 4),
                _AdminTextScaleOption(
                  key: ValueKey<String>('admin_text_scale_$scale'),
                  label: switch (scale) {
                    0.85 => l10n.adminTextScaleSmall,
                    1 => l10n.adminTextScaleNormal,
                    1.15 => l10n.adminTextScaleLarge,
                    _ => l10n.adminTextScaleExtraLarge,
                  },
                  selected: appSettings.textScale == scale,
                  onTap: () =>
                      ref.read(settingsProvider.notifier).setTextScale(scale),
                ),
              ],
            ],
          ),
        ]),
      ],
    );
  }

  Future<void> _setThemeMode(
    BuildContext context,
    AdminThemeProvider provider,
    ThemeMode mode,
  ) async {
    try {
      await provider.setThemeMode(mode);
    } catch (error) {
      debugPrint('Saving admin theme preference failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _AdminTextScaleOption extends StatelessWidget {
  const _AdminTextScaleOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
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
                  Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 28,
                        end: 28,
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
                    child: selected
                        ? Icon(Icons.check, size: 18, color: colors.primary)
                        : const SizedBox(width: 18, height: 18),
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
