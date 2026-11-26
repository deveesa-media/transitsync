import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/models/trip.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/trip_result_card.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key, required this.query});

  final TripQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final stations = switch (ref.watch(stationsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Station>[],
    };

    Station? stationOf(String id) =>
        stations.where((station) => station.id == id).firstOrNull;

    String nameOf(String id) =>
        stationDisplayName(context, stationOf(id)?.name.of(lang) ?? id);

    final fromStation = stationOf(query.fromId);
    final toStation = stationOf(query.toId);

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.resultsTitle)),
      body: SafeArea(
        child: ContentWidth(
          child: AsyncView<List<Trip>>(
            value: ref.watch(tripSearchProvider(query)),
            onRetry: () => ref.invalidate(tripSearchProvider(query)),
            builder: (trips) {
              if (trips.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Center(
                    child: Text(
                      l10n.noSchedulesAvailable,
                      style: context.text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final sorted = [...trips]
                ..sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      StationNameLabel(
                        name: nameOf(query.fromId),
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
                        name: nameOf(query.toId),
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
                  for (var i = 0; i < sorted.length; i++) ...[
                    StaggeredReveal(
                      key: ValueKey('trip-result-${sorted[i].id}'),
                      identity: 'trip-result-${sorted[i].id}',
                      index: i,
                      child: TripResultCard(
                        trip: sorted[i],
                        isFastest: i == 0,
                        query: query,
                        fromName: nameOf(query.fromId),
                        toName: nameOf(query.toId),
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
