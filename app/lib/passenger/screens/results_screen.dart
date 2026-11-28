import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/models/trip.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/safety_scoring_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/backend_pending_notice.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
import '../widgets/trip_result_card.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key, required this.query, this.safeMode = false});

  final TripQuery query;
  final bool safeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final stations = switch (ref.watch(stationsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Station>[],
    };
    final settings = ref.watch(settingsProvider);

    Station? stationOf(String id) =>
        stations.where((station) => station.id == id).firstOrNull;

    String nameOf(String id) =>
        stationDisplayName(context, stationOf(id)?.name.of(lang) ?? id);

    final fromStation = stationOf(query.fromId);
    final toStation = stationOf(query.toId);

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.resultsTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView<List<Trip>>(
            value: ref.watch(tripSearchProvider(query)),
            onRetry: () => ref.invalidate(tripSearchProvider(query)),
            builder: (trips) {
              if (trips.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    if (safeMode) ...[
                      const BackendPendingNotice(),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.safetyUnavailableDetails,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.safetyDisclaimer,
                        style: context.text.bodyMedium,
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: BorderedCard(
                          child: Text(
                            l10n.noSchedulesAvailable,
                            style: AppTextStyles.cardTitle(
                              color: context.colors.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }
              final safetyRanked = safeMode
                  ? const SafetyScoringService().rankTrips(
                      trips: trips,
                      stations: stations,
                      originStation: stationOf(query.fromId),
                      destinationStation: stationOf(query.toId),
                      walkingSpeedKmh: settings.walkingSpeedKmh,
                    )
                  : const <SafetyScoredTrip>[];
              final sortedTrips =
                  safeMode
                        ? safetyRanked.map((item) => item.trip).toList()
                        : [...trips]
                    ..sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));
              final safetyByTripId = {
                for (final item in safetyRanked) item.trip.id: item.result,
              };
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (safeMode) ...[
                    const BackendPendingNotice(),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.safetyUnavailableDetails,
                      style: context.text.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.safetyDisclaimer, style: context.text.bodyMedium),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      StationNameLabel(
                        name:
                            fromStation?.name.of('ar') ?? nameOf(query.fromId),
                        englishName: fromStation?.name.of('en'),
                        englishOnly:
                            lang == 'ar' &&
                            fromStation != null &&
                            !fromStation.name.values.containsKey('ar'),
                        style: context.text.titleLarge,
                      ),
                      DataSourceBadge(
                        source: fromStation?.source.json ?? 'unknown',
                      ),
                      const Icon(Icons.arrow_forward),
                      StationNameLabel(
                        name: toStation?.name.of('ar') ?? nameOf(query.toId),
                        englishName: toStation?.name.of('en'),
                        englishOnly:
                            lang == 'ar' &&
                            toStation != null &&
                            !toStation.name.values.containsKey('ar'),
                        style: context.text.titleLarge,
                      ),
                      DataSourceBadge(
                        source: toStation?.source.json ?? 'unknown',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (var i = 0; i < sortedTrips.length; i++) ...[
                    StaggeredReveal(
                      key: ValueKey('trip-result-${sortedTrips[i].id}'),
                      identity: 'trip-result-${sortedTrips[i].id}',
                      index: i,
                      child: TripResultCard(
                        trip: sortedTrips[i],
                        isFastest: !safeMode && i == 0,
                        query: query,
                        fromName: nameOf(query.fromId),
                        toName: nameOf(query.toId),
                        safetyScore: safetyByTripId[sortedTrips[i].id],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
