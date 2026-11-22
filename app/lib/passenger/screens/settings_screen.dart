import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/settings_panel.dart';
import '../../core/widgets/transit_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TransitAppBar(title: Text(context.l10n.settings)),
      body: SafeArea(
        child: ContentWidth(
          child: const SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: SettingsPanel(),
          ),
        ),
      ),
    );
  }
}
