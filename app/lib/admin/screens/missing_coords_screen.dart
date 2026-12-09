import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/context_extensions.dart';
import '../admin_strings.dart';
import '../admin_transit_catalog.dart';
import '../firestore_admin_provider.dart';
import '../widgets/admin_page.dart';

class MissingCoordsScreen extends ConsumerWidget {
  const MissingCoordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(adminTransitCatalogProvider);
    final savedStations = ref.watch(firestoreAdminStationsProvider);
    final savedCoordinates = {
      for (final station in savedStations.asData?.value ?? const [])
        if (station.lat != null && station.lng != null) station.id,
    };

    return catalog.when(
      loading: () => Center(child: Text(l10n.adminLoadingStations)),
      error: (error, _) => Center(
        child: Text(
          l10n.adminCouldNotLoadStations,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (data) {
        final pending = data.missingCoordinates
            .where((station) => !savedCoordinates.contains(station.id))
            .toList(growable: false);
        final completed = data.metrics.verifiedCoordinateCount;
        final total = data.metrics.coordinateTarget;
        return AdminPage(
          title: l10n.adminMissingCoordsTitle,
          children: [
            Text(
              l10n.adminMissingCoordsProgress(
                context.localizeDigits('$completed'),
                context.localizeDigits('$total'),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total == 0 ? 0 : completed / total,
              minHeight: 8,
              color: const Color(0xFFF59E0B),
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
            ),
            const SizedBox(height: 16),
            if (savedStations.hasError)
              Text(
                l10n.adminCouldNotLoadStations,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (pending.isEmpty)
              Text(l10n.adminMissingCoordsEmpty)
            else
              for (final station in pending)
                Card(
                  child: ListTile(
                    title: Text(
                      station.nameAr.isEmpty ? station.nameEn : station.nameAr,
                    ),
                    subtitle: Text(
                      '${_modeName(context, station.mode)} - '
                      '${AdminStrings.of(context).cityName(station.city)}\n'
                      '${l10n.stationCoordinatePending}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton(
                      onPressed: () =>
                          context.push('/stations/add', extra: station),
                      child: Text(l10n.adminAddCoordinate),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

String _modeName(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.modeTrain,
  'metro' => context.l10n.modeMetro,
  'monorail' => context.l10n.modeMonorail,
  'lrt' => context.l10n.modeElectricTrain,
  'brt' => context.l10n.modeBrt,
  'tram' => context.l10n.modeTram,
  _ => mode,
};
