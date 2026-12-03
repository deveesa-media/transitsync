import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';

extension TransitModeUi on TransitMode {
  IconData get icon => switch (this) {
    TransitMode.metro => Icons.directions_subway,
    TransitMode.monorail => Icons.tram,
    TransitMode.electricTrain => Icons.train,
    TransitMode.brt => Icons.directions_bus,
    TransitMode.train => Icons.train,
    TransitMode.tram => Icons.tram,
    TransitMode.bus => Icons.directions_bus,
    TransitMode.microbus => Icons.airport_shuttle,
    TransitMode.ferry => Icons.directions_boat,
    TransitMode.walk => Icons.directions_walk,
  };

  Color color(TransitColors t) => switch (this) {
    TransitMode.metro => t.metro,
    TransitMode.monorail => const Color(0xFF7E57C2),
    TransitMode.electricTrain => const Color(0xFF2E7D32),
    TransitMode.brt => const Color(0xFF1976D2),
    TransitMode.train => t.train,
    TransitMode.tram => t.metro,
    TransitMode.bus => t.bus,
    TransitMode.microbus => t.microbus,
    TransitMode.ferry => t.bus,
    TransitMode.walk => t.walk,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TransitMode.metro => l10n.modeMetro,
    TransitMode.monorail => l10n.mapFilterMonorail,
    TransitMode.electricTrain => l10n.mapFilterElectricTrain,
    TransitMode.brt => l10n.mapFilterBrt,
    TransitMode.train => l10n.modeTrain,
    TransitMode.tram => l10n.modeTram,
    TransitMode.bus => l10n.modeBus,
    TransitMode.microbus => l10n.modeMicrobus,
    TransitMode.ferry => l10n.modeFerry,
    TransitMode.walk => l10n.modeWalk,
  };
}

/// Round badge with the vehicle icon (icon first, color second).
class ModeIcon extends StatelessWidget {
  const ModeIcon({super.key, required this.mode, this.size = 40});

  final TransitMode mode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final background = mode.color(context.transit);
    final onBackground = context.colors.onPrimary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(mode.icon, size: size * 0.55, color: onBackground),
    );
  }
}
