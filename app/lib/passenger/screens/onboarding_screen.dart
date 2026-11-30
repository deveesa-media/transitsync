import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/motion/motion.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/localization/app_languages.dart';
import '../../core/providers/location_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/location_service.dart';
import '../../core/services/preferences_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/option_tile.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
import '../widgets/place_picker_sheet.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 6;
  int _step = 0;
  bool _requestingLocation = false;
  LocationPermissionResult? _locationResult;

  Future<void> _pickPlace(bool isHome) async {
    final place = await showPreferredPlacePicker(context);
    if (!mounted || place == null) return;
    await ref
        .read(settingsProvider.notifier)
        .setPreferredPlace(isHome: isHome, place: place);
  }

  Future<void> _requestLocation() async {
    setState(() {
      _requestingLocation = true;
      _locationResult = null;
    });
    try {
      final result = await ref
          .read(locationServiceProvider)
          .requestPermission();
      if (mounted) setState(() => _locationResult = result);
    } finally {
      if (mounted) setState(() => _requestingLocation = false);
    }
  }

  Future<void> _finish({bool useDefaults = false}) async {
    await ref
        .read(settingsProvider.notifier)
        .completeOnboarding(useDefaults: useDefaults);
    if (mounted) context.go('/');
  }

  Future<void> _next() async {
    if (_step == _steps - 1) {
      await _finish();
      return;
    }
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages = [
      _OnboardingPage(
        title: l10n.onboardingLanguageTitle,
        description: l10n.onboardingIntro,
        children: [
          for (final language in appLanguages)
            OptionTile(
              label: language.name,
              selected:
                  settings.locale?.languageCode == language.code ||
                  (settings.locale == null &&
                      Localizations.localeOf(context).languageCode ==
                          language.code),
              onTap: () => ref
                  .read(settingsProvider.notifier)
                  .setLocale(Locale(language.code)),
            ),
        ],
      ),
      _OnboardingPage(
        title: l10n.onboardingTextSizeTitle,
        description: l10n.textSizeHint,
        children: [
          for (final scale in PreferencesService.allowedTextScales)
            OptionTile(
              label: _textScaleLabel(l10n, scale),
              selected: settings.textScale == scale,
              onTap: () =>
                  ref.read(settingsProvider.notifier).setTextScale(scale),
            ),
          BorderedCard(
            padding: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                l10n.textPreview,
                style: context.text.bodyLarge?.copyWith(
                  color: isDark
                      ? AppColors.textOnCardDark
                      : AppColors.textOnCard,
                ),
              ),
            ),
          ),
        ],
      ),
      _OnboardingPage(
        title: l10n.onboardingThemeTitle,
        description: l10n.themePreviewHint,
        children: [
          for (final theme in ThemeMode.values)
            OptionTile(
              label: _themeLabel(l10n, theme),
              icon: _themeIcon(theme),
              selected: settings.themeMode == theme,
              onTap: () =>
                  ref.read(settingsProvider.notifier).setThemeMode(theme),
            ),
          BorderedCard(
            padding: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Icon(Icons.train, color: context.colors.primary),
                  Expanded(
                    child: Text(
                      l10n.appName,
                      style: context.text.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.textOnCardDark
                            : AppColors.textOnCard,
                      ),
                    ),
                  ),
                  const Icon(Icons.check_circle_outline),
                ],
              ),
            ),
          ),
        ],
      ),
      _OnboardingPage(
        title: l10n.onboardingWalkingTitle,
        description: l10n.walkingTimeHint,
        children: [
          Text(
            l10n.walkingSpeedTitle,
            style: context.text.titleMedium?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? context.colors.onSurface
                  : AppColors.tealColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          for (final speed in PreferencesService.allowedWalkingSpeeds)
            OptionTile(
              label:
                  '${_paceLabel(l10n, speed)} · '
                  '${speed.toStringAsFixed(speed % 1 == 0 ? 0 : 1)} km/h',
              selected: settings.walkingSpeedKmh == speed,
              onTap: () =>
                  ref.read(settingsProvider.notifier).setWalkingSpeed(speed),
            ),
          Text(
            l10n.maxWalkingDistanceTitle,
            style: context.text.titleMedium?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? context.colors.onSurface
                  : AppColors.tealColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          for (final distance in PreferencesService.allowedWalkingDistances)
            OptionTile(
              label: context.localizeDigits(l10n.walkDistance(distance)),
              selected: settings.maxWalkingDistanceMeters == distance,
              onTap: () => ref
                  .read(settingsProvider.notifier)
                  .setMaxWalkingDistance(distance),
            ),
        ],
      ),
      _OnboardingPage(
        title: l10n.onboardingPlacesTitle,
        description: l10n.onboardingPlacesHint,
        children: [
          OptionTile(
            label:
                settings.homePlace?.nameFor(context.langCode) ?? l10n.homePlace,
            icon: Icons.home_outlined,
            selected: settings.homePlace != null,
            onTap: () => _pickPlace(true),
          ),
          OptionTile(
            label:
                settings.workPlace?.nameFor(context.langCode) ?? l10n.workPlace,
            icon: Icons.work_outline,
            selected: settings.workPlace != null,
            onTap: () => _pickPlace(false),
          ),
        ],
      ),
      _OnboardingPage(
        title: l10n.onboardingLocationTitle,
        description: l10n.locationRationale,
        children: [
          if (_requestingLocation)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton.icon(
              onPressed: _requestLocation,
              icon: const Icon(Icons.my_location),
              label: Text(l10n.requestLocation),
            ),
          if (_locationResult != null)
            Text(
              _locationMessage(l10n, _locationResult!),
              style: context.text.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.mutedOnScaffoldDark
                    : AppColors.textOnScaffoldLight,
              ),
              textAlign: TextAlign.center,
            ),
          OutlinedButton(
            onPressed: () => _finish(),
            child: Text(l10n.chooseManually),
          ),
        ],
      ),
    ];

    return Scaffold(
      key: ValueKey(
        'onboarding-${Localizations.localeOf(context).languageCode}',
      ),
      backgroundColor: isDark ? AppColors.scaffoldDark : null,
      appBar: TransitAppBar(title: Text(l10n.onboardingTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: MotionTokens.onboardingPage,
                  switchInCurve: MotionTokens.standardCurve,
                  switchOutCurve: MotionTokens.standardCurve,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.topCenter,
                    children: [...previousChildren, ?currentChild],
                  ),
                  transitionBuilder: (child, animation) {
                    final textDirection = Directionality.of(context);
                    final slide =
                        Tween<Offset>(
                          begin: Offset(
                            textDirection == TextDirection.ltr ? 0.08 : -0.08,
                            0,
                          ),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: MotionTokens.standardCurve,
                          ),
                        );
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<int>(_step),
                    child: pages[_step],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: List.generate(
                    _steps,
                    (index) => Semantics(
                      label: l10n.stepNumber(index + 1),
                      selected: index == _step,
                      child: AnimatedContainer(
                        duration: motion(MotionTokens.fast),
                        width: index == _step ? 24 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: index == _step
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                          borderRadius: BorderRadius.circular(AppSpacing.xs),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => _finish(useDefaults: true),
                        child: Text(l10n.onboardingSkip),
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: _next,
                      child: Text(
                        _step == _steps - 1
                            ? l10n.onboardingFinish
                            : l10n.onboardingNext,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _textScaleLabel(AppLocalizations l10n, double scale) =>
      switch (scale) {
        0.85 => l10n.textSizeSmall,
        1 => l10n.textSizeNormal,
        1.15 => l10n.textSizeLarge,
        _ => l10n.textSizeVeryLarge,
      };

  String _themeLabel(AppLocalizations l10n, ThemeMode theme) => switch (theme) {
    ThemeMode.system => l10n.themeSystem,
    ThemeMode.light => l10n.themeLight,
    ThemeMode.dark => l10n.themeDark,
  };

  IconData _themeIcon(ThemeMode theme) => switch (theme) {
    ThemeMode.system => Icons.brightness_auto,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };

  String _paceLabel(AppLocalizations l10n, double speed) => switch (speed) {
    3.5 => l10n.paceSlow,
    5 => l10n.paceNormal,
    _ => l10n.paceFast,
  };

  String _locationMessage(
    AppLocalizations l10n,
    LocationPermissionResult value,
  ) {
    return switch (value) {
      LocationPermissionResult.granted => l10n.locationGranted,
      _ => l10n.locationDenied,
    };
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            title,
            style: context.text.headlineMedium?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? context.colors.onSurface
                  : AppColors.tealColor,
            ),
          ),
          Text(
            description,
            style: context.text.bodyLarge?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.mutedOnScaffoldDark
                  : AppColors.textOnScaffoldLight,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
