import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/metro_station_utils.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/app_list_row.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/station_name_label.dart';

/// Bottom sheet with every station in one simple list.
class StationPickerSheet extends ConsumerStatefulWidget {
  const StationPickerSheet({super.key});

  @override
  ConsumerState<StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends ConsumerState<StationPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    return LayoutBuilder(
      builder: (context, constraints) {
        final desiredHeight = MediaQuery.sizeOf(context).height * 0.7;
        final height = constraints.hasBoundedHeight
            ? desiredHeight.clamp(0.0, constraints.maxHeight).toDouble()
            : desiredHeight;
        return SizedBox(
          height: height,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppFieldShadow(
                  child: TextField(
                    style: appTextFieldStyle(context),
                    onChanged: (value) => setState(() => _query = value),
                    decoration: appInputDecoration(
                      context,
                      context.l10n.stationSearchHint,
                    ).copyWith(prefixIcon: const Icon(Icons.search)),
                  ),
                ),
              ),
              Expanded(
                child: AsyncView<List<Station>>(
                  value: ref.watch(localNearbyStationsProvider),
                  onRetry: () => ref.invalidate(localNearbyStationsProvider),
                  builder: (allStations) {
                    final stations =
                        allStations
                            .where(
                              (station) =>
                                  normalized.isEmpty ||
                                  station.name.values.values.any(
                                    (name) =>
                                        name.toLowerCase().contains(
                                          normalized,
                                        ) ||
                                        cleanMetroStationName(name)
                                            .toLowerCase()
                                            .contains(normalized),
                                  ),
                            )
                            .toList()
                          ..sort(
                            (a, b) =>
                                cleanMetroStationName(
                                  a.name.values['ar'] ?? a.name.of('ar'),
                                ).compareTo(
                                  cleanMetroStationName(
                                    b.name.values['ar'] ?? b.name.of('ar'),
                                  ),
                                ),
                          );
                    if (stations.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: BorderedCard(
                            child: Text(
                              context.l10n.mapNoStations,
                              style: AppTextStyles.cardTitle(
                                color: context.colors.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: stations.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        return AppListRow(
                          title: metroStationDisplayName(
                            context,
                            station.name.values['ar'] ?? station.name.of('ar'),
                          ),
                          icon: Icons.directions_subway,
                          onTap: () => Navigator.of(context).pop(station),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
