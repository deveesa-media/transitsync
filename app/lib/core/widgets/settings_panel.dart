import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/preferred_place.dart';
import '../providers/settings_provider.dart';
import '../providers/transit_data_provider.dart';
import '../services/preferences_service.dart';
import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';
import 'bordered_card.dart';
import 'option_tile.dart';
import 'trusted_contacts_settings.dart';

/// Theme, language and text size. Used by the passenger settings screen and
/// by the admin settings dialog.
class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({
    super.key,
    this.onPickPlace,
    this.showTrustedContacts = false,
  });

  final ValueChanged<bool>? onPickPlace;
  final bool showTrustedContacts;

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
        title(l10n.settingsFontSize),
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
        const SizedBox(height: AppSpacing.sm),
        title(l10n.settingsWalking),
        Text(l10n.walkingSpeedTitle, style: context.text.titleMedium),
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
        Text(l10n.maxWalkingDistanceTitle, style: context.text.titleMedium),
        for (final distance in PreferencesService.allowedWalkingDistances)
          OptionTile(
            label: l10n.walkDistance(distance.toString()),
            selected: settings.maxWalkingDistanceMeters == distance,
            onTap: () => notifier.setMaxWalkingDistance(distance),
          ),
        Text(l10n.walkingTimeHint, style: context.text.bodySmall),
        if (showTrustedContacts) const TrustedContactsSettings(),
        if (onPickPlace != null) ...[
          const SizedBox(height: AppSpacing.sm),
          title(l10n.onboardingPlacesTitle),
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
        ],
        BorderedCard(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.reduceMotion, style: context.text.titleMedium),
            subtitle: Text(l10n.reduceMotionHint),
            value: settings.reduceMotion,
            onChanged: notifier.setReduceMotion,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            await notifier.reopenOnboarding();
            if (context.mounted) context.go('/onboarding');
          },
          icon: const Icon(Icons.tune),
          label: Text(l10n.resetOnboarding),
        ),
      ],
    );
  }
}
