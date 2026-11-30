import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/option_tile.dart';
import '../../core/widgets/settings_panel.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
import '../../models/saved_place.dart';
import '../../services/saved_places_service.dart';
import '../widgets/place_picker_sheet.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _appearanceKey = GlobalKey();
  final _languageKey = GlobalKey();
  final _trustedContactsKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) {
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAppBarTextColor =
        AppColors.scaffoldDark.computeLuminance() < 0.5
        ? Colors.white
        : AppColors.textOnScaffoldLight;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          MediaQuery.paddingOf(context).top + 8 + 44 + 4,
        ),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: AppColors.scaffoldDark,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.scaffoldDark,
            systemNavigationBarDividerColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: ColoredBox(
            color: AppColors.scaffoldDark,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: TransitAppBar(
                  toolbarHeight: 44,
                  backgroundColor: AppColors.scaffoldDark,
                  title: Text(
                    '${context.l10n.appName} · ${context.l10n.settings}',
                    style: AppTextStyles.appBarTitle(
                      color: settingsAppBarTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsPanel(
                  showTrustedContacts: true,
                  appearanceSectionKey: _appearanceKey,
                  languageSectionKey: _languageKey,
                  trustedContactsKey: _trustedContactsKey,
                  onPickPlace: (isHome) async {
                    final place = await showPreferredPlacePicker(context);
                    if (!context.mounted || place == null) return;
                    await ref
                        .read(settingsProvider.notifier)
                        .setPreferredPlace(isHome: isHome, place: place);
                  },
                ),
                const SizedBox(height: 12),
                _MyPlacesTile(onTap: () => context.push('/my-places')),
                const SizedBox(height: 12),
                OptionTile(
                  label: 'تنبيهات الرحلات',
                  subtitle: 'إدارة تذكيرات الرحلات المفضلة',
                  icon: Icons.notifications_active_outlined,
                  selected: false,
                  onTap: () => context.push('/settings/notifications'),
                ),
                const SizedBox(height: 12),
                _SafetySection(onFakeCall: () => context.push('/fake-call')),
                const SizedBox(height: 12),
                _MoreSection(
                  onAiChat: () => context.push('/ai-chat'),
                  onSaved: () => context.push('/saved'),
                  onMeetingPoint: () => context.push('/meeting-point'),
                  onImpact: () => context.push('/my-impact'),
                  onTrustedContacts: () => _scrollTo(_trustedContactsKey),
                  onAppearance: () => _scrollTo(_appearanceKey),
                  onLanguage: () => _scrollTo(_languageKey),
                  onFeedback: () => context.push('/settings/feedback'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SafetySection extends StatelessWidget {
  const _SafetySection({required this.onFakeCall});

  final VoidCallback onFakeCall;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.l10n.safetyTitle,
        style: AppTextStyles.sectionHeader(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.tealColor,
        ).copyWith(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      OptionTile(
        label: context.l10n.fakeCallMenuTitle,
        subtitle: context.l10n.fakeCallMenuSubtitle,
        icon: Icons.phone,
        selected: false,
        onTap: onFakeCall,
      ),
    ],
  );
}

class _MyPlacesTile extends StatelessWidget {
  const _MyPlacesTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SavedPlace>>(
      future: SavedPlacesService().getAll(),
      builder: (context, snapshot) {
        final count = snapshot.data?.length ?? 2;
        return OptionTile(
          label: context.l10n.settingsMyPlaces,
          subtitle: context.l10n.settingsPlacesCount(count),
          icon: Icons.place_outlined,
          selected: false,
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );
      },
    );
  }
}

class _MoreSection extends StatelessWidget {
  const _MoreSection({
    required this.onAiChat,
    required this.onSaved,
    required this.onMeetingPoint,
    required this.onImpact,
    required this.onTrustedContacts,
    required this.onAppearance,
    required this.onLanguage,
    required this.onFeedback,
  });

  final VoidCallback onAiChat;
  final VoidCallback onSaved;
  final VoidCallback onMeetingPoint;
  final VoidCallback onImpact;
  final VoidCallback onTrustedContacts;
  final VoidCallback onAppearance;
  final VoidCallback onLanguage;
  final VoidCallback onFeedback;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <({String title, IconData icon, VoidCallback onTap})>[
      (
        title: 'مساعد الرحلات الذكي',
        icon: Icons.chat_bubble_outline,
        onTap: onAiChat,
      ),
      (
        title: 'نقطة التقابل / Meeting Point',
        icon: Icons.people_outline,
        onTap: onMeetingPoint,
      ),
      (
        title: 'أثري الأخضر / My Impact',
        icon: Icons.eco_outlined,
        onTap: onImpact,
      ),
      (
        title: l10n.savedItemsTitle,
        icon: Icons.bookmark_outline,
        onTap: onSaved,
      ),
      (
        title: l10n.trustedContactsTitle,
        icon: Icons.contacts_outlined,
        onTap: onTrustedContacts,
      ),
      (
        title: l10n.appearance,
        icon: Icons.brightness_6_outlined,
        onTap: onAppearance,
      ),
      (title: l10n.language, icon: Icons.translate, onTap: onLanguage),
      (
        title: l10n.feedbackMenuTitle,
        icon: Icons.rate_review_outlined,
        onTap: onFeedback,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.moreTitle,
          style: AppTextStyles.sectionHeader(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : AppColors.tealColor,
          ).copyWith(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const SizedBox(height: 12),
          OptionTile(
            label: items[index].title,
            icon: items[index].icon,
            selected: false,
            trailing: const Icon(Icons.chevron_right),
            onTap: items[index].onTap,
          ),
        ],
      ],
    );
  }
}
