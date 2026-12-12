import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/transit_data.dart';
import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';

extension TransitModeUi on TransitMode {
  IconData get icon => switch (this) {
    TransitMode.metro => Icons.directions_subway,
    TransitMode.monorail => Icons.train,
    TransitMode.electricTrain => Icons.train,
    TransitMode.brt => Icons.route,
    TransitMode.train => Icons.train,
    TransitMode.tram || TransitMode.ferry => Icons.train,
    TransitMode.bus => Icons.directions_subway,
    TransitMode.walk => Icons.directions_walk,
  };

  Color color(TransitColors t) => switch (this) {
    TransitMode.metro => t.metro,
    TransitMode.monorail => const Color(0xFF7E57C2),
    TransitMode.electricTrain => const Color(0xFF2E7D32),
    TransitMode.brt => const Color(0xFF1976D2),
    TransitMode.train => t.train,
    TransitMode.tram || TransitMode.ferry => t.metro,
    TransitMode.bus => t.metro,
    TransitMode.walk => t.walk,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TransitMode.metro => l10n.modeMetro,
    TransitMode.monorail => l10n.mapFilterMonorail,
    TransitMode.electricTrain => l10n.mapFilterElectricTrain,
    TransitMode.brt => l10n.mapFilterBrt,
    TransitMode.train => l10n.modeTrain,
    TransitMode.tram || TransitMode.ferry => '',
    TransitMode.bus => l10n.modeMetro,
    TransitMode.walk => l10n.modeWalk,
  };
}

extension TransportTypeModeUi on TransportType {
  TransitMode get transitMode => switch (this) {
    TransportType.metro => TransitMode.metro,
    TransportType.train => TransitMode.train,
    TransportType.monorail => TransitMode.monorail,
    TransportType.electricTrain ||
    TransportType.lrt => TransitMode.electricTrain,
    TransportType.brt => TransitMode.brt,
    TransportType.cta || TransportType.tram => TransitMode.tram,
    TransportType.bus => TransitMode.metro,
    TransportType.ferry => TransitMode.ferry,
  };
}

String transportModeLabel(String mode, AppLocalizations l10n) =>
    switch (mode.trim().toLowerCase()) {
      'train' || 'rail' => l10n.modeTrain,
      'metro' || 'subway' || 'bus' => l10n.modeMetro,
      'monorail' => l10n.modeMonorail,
      'electric_train' || 'light_rail' || 'lrt' => l10n.modeElectricTrain,
      'brt' => l10n.modeBrt,
      _ => '',
    };

/// Round badge with the vehicle icon (icon first, color second).
class ModeIcon extends StatelessWidget {
  const ModeIcon({super.key, required this.mode, this.size = 40});

  final TransitMode mode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isTrain = mode == TransitMode.train;
    final background = isTrain
        ? AppColors.darkBackground
        : mode.color(context.transit);
    final onBackground = isTrain ? AppColors.primary : context.colors.onPrimary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(mode.icon, size: size * 0.55, color: onBackground),
    );
  }
}
