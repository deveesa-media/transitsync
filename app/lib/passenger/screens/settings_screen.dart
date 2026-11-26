import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/settings_panel.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/place_picker_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: TransitAppBar(title: Text(context.l10n.settings)),
      body: SafeArea(
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SettingsPanel(
              showTrustedContacts: true,
              onPickPlace: (isHome) async {
                final place = await showPreferredPlacePicker(context);
                if (!context.mounted || place == null) return;
                await ref
                    .read(settingsProvider.notifier)
                    .setPreferredPlace(isHome: isHome, place: place);
              },
            ),
          ),
        ),
      ),
    );
  }
}
