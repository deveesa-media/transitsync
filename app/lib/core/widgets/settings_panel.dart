import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/preferred_place.dart';
import '../providers/settings_provider.dart';
import '../providers/transit_data_provider.dart';
import '../services/preferences_service.dart';
import '../utils/context_extensions.dart';
import '../../theme/app_theme.dart';
import '../widgets/language_picker_options.dart';
import 'option_tile.dart';
import 'trusted_contacts_settings.dart';

/// Passenger theme, language, and accessibility settings.
class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({
    super.key,
    this.onPickPlace,
    this.showTrustedContacts = false,
    this.onCard = false,
    this.appearanceSectionKey,
    this.languageSectionKey,
    this.trustedContactsKey,
  });

  final ValueChanged<bool>? onPickPlace;
  final bool showTrustedContacts;
  final bool onCard;
  final Key? appearanceSectionKey;
  final Key? languageSectionKey;
  final Key? trustedContactsKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final currentLanguage = settings.locale?.languageCode;
    final dataset = onPickPlace == null
        ? null
        : switch (ref.watch(transitDatasetProvider)) {
            AsyncData(:final value) => value,
            _ => null,
          };

    String savedPlaceLabel(PreferredPlace? place, String fallback) {
      if (place == null) return fallback;
      final name = place.nameFor(context.langCode);
      return dataset != null && dataset.station(place.stationId) == null
          ? '$name · ${l10n.savedItemUnavailable}'
          : name;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sectionTextColor = isDark ? Colors.white : AppColors.tealColor;
    final helperTextColor = isDark
        ? AppColors.mutedOnScaffoldDark
        : AppColors.mutedOnCard;

    Widget section(String title, List<Widget> children, {Key? key}) => Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: context.text.titleLarge?.copyWith(
            color: sectionTextColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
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
        ], key: appearanceSectionKey),
        section(l10n.language, [
          LanguagePickerOptions(
            systemLabel: l10n.languageSystem,
            selectedLanguageCode: currentLanguage,
            onChanged: notifier.setLocale,
          ),
        ], key: languageSectionKey),
        section(l10n.settingsFontSize, [
          for (final scale in PreferencesService.allowedTextScales)
            OptionTile(
              label: switch (scale) {
                0.85 => l10n.textSizeSmall,
                1 => l10n.textSizeNormal,
                1.15 => l10n.textSizeLarge,
                _ => l10n.textSizeVeryLarge,
              },
              selected: settings.textScale == scale,
              onTap: () => notifier.setTextScale(scale),
            ),
        ]),
        section(l10n.settingsWalking, [
          Text(
            l10n.walkingSpeedTitle,
            style: context.text.titleMedium?.copyWith(color: sectionTextColor),
          ),
          for (final speed in PreferencesService.allowedWalkingSpeeds)
            OptionTile(
              label:
                  '${switch (speed) {
                    3.5 => l10n.paceSlow,
                    5 => l10n.paceNormal,
                    _ => l10n.paceFast,
                  }} · ${speed.toStringAsFixed(speed % 1 == 0 ? 0 : 1)} km/h',
              selected: settings.walkingSpeedKmh == speed,
              onTap: () => notifier.setWalkingSpeed(speed),
            ),
          Text(
            l10n.maxWalkingDistanceTitle,
            style: context.text.titleMedium?.copyWith(color: sectionTextColor),
          ),
          for (final distance in PreferencesService.allowedWalkingDistances)
            OptionTile(
              label: context.localizeDigits(l10n.walkDistance(distance)),
              selected: settings.maxWalkingDistanceMeters == distance,
              onTap: () => notifier.setMaxWalkingDistance(distance),
            ),
          Text(
            l10n.walkingTimeHint,
            style: context.text.bodySmall?.copyWith(color: helperTextColor),
          ),
        ]),
        if (showTrustedContacts)
          TrustedContactsSettings(key: trustedContactsKey),
        if (onPickPlace != null) ...[
          section(l10n.onboardingPlacesTitle, [
            OptionTile(
              label: savedPlaceLabel(settings.homePlace, l10n.homePlace),
              icon: Icons.home_outlined,
              selected: settings.homePlace != null,
              onTap: () => onPickPlace!(true),
            ),
            OptionTile(
              label: savedPlaceLabel(settings.workPlace, l10n.workPlace),
              icon: Icons.work_outline,
              selected: settings.workPlace != null,
              onTap: () => onPickPlace!(false),
            ),
          ]),
        ],
        OutlinedButton.icon(
          onPressed: () async {
            await notifier.reopenOnboarding();
            if (context.mounted) context.go('/onboarding');
          },
          icon: const Icon(Icons.tune),
          label: Text(l10n.resetOnboarding),
        ),
        OutlinedButton.icon(
          key: const ValueKey('debug-reset-onboarding-logs'),
          onPressed: () async {
            final languageCode = context.langCode;
            debugPrint(
              '[TransitSync] entryPoint=lib/main_passenger.dart; '
              'AppLocalizations=lib/l10n/generated/app_localizations_'
              '$languageCode.dart; source=lib/l10n/app_$languageCode.arb; '
              'locale=${settings.locale?.languageCode ?? 'system'}; '
              'onboardingKey=isOnboardingDone_v2; '
              'onboardingDone=${settings.onboardingDone}',
            );
            await notifier.resetOnboardingForDebug();
            debugPrint(
              '[TransitSync] onboarding and saved locale preferences reset; '
              'other saved settings preserved.',
            );
            if (context.mounted) context.go('/onboarding');
          },
          icon: const Icon(Icons.restart_alt),
          label: Text(l10n.debugResetOnboardingShowLogs),
        ),
      ],
    );
  }
}
