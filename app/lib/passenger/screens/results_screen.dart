import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/backend_trip.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/trip.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/backend_pending_notice.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/backend_trip_card.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.query, this.safeMode = false});

  final TripQuery query;
  final bool safeMode;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retryTrips() {
    ref.invalidate(backendTripsProvider(widget.query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = widget.query;
    final tripsValue = ref.watch(backendTripsProvider(query));
    final connectivity = ref.watch(connectivityProvider);
    final localDataset = ref.watch(localTransitDatasetProvider).asData?.value;
    final osmStations =
        localDataset?.stations
            .where(
              (station) =>
                  station.country == 'EG' && station.source == DataSource.osm,
            )
            .take(12)
            .toList(growable: false) ??
        const [];

    return Scaffold(
      appBar: TransitAppBar(
        title: Text(l10n.resultsTitle),
        actions: [
          IconButton(
            tooltip: context.langCode == 'ar' ? 'المفضلة' : 'Favorites',
            onPressed: () => context.push('/favorites'),
            icon: const Icon(Icons.favorite_border),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView<List<BackendTrip>>(
            value: tripsValue,
            onRetry: _retryTrips,
            errorBuilder: (context, error, stackTrace) => _TripsErrorView(
              error: error,
              isOnline: connectivity.asData?.value,
              onRetry: _retryTrips,
            ),
            builder: (trips) {
              if (trips.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    if (widget.safeMode) ...[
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
                    OutlinedButton.icon(
                      onPressed: () => context.push<void>('/map'),
                      icon: const Icon(Icons.map_outlined),
                      label: Text(l10n.showStationOnMap),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BorderedCard(
                              child: Text(
                                context.langCode == 'ar'
                                    ? 'المواعيد هتتضاف من الأدمن'
                                    : 'Schedules will be added by the admin.',
                                style: context.text.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              onPressed: () => context.go('/search'),
                              icon: const Icon(Icons.route_outlined),
                              label: Text(
                                context.langCode == 'ar'
                                    ? 'خطط لرحلة'
                                    : l10n.searchTrips,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (osmStations.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          context.langCode == 'ar'
                              ? 'محطات OSM'
                              : 'OSM stations',
                          style: context.text.titleMedium,
                        ),
                      ),
                    for (final station in osmStations)
                      BorderedCard(
                        onTap: () => context.push(
                          Uri(
                            path: '/map',
                            queryParameters: {'station': station.id},
                          ).toString(),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.train_outlined),
                          title: Text(station.name(context.langCode)),
                          subtitle: Text('${station.city} · OSM'),
                        ),
                      ),
                  ],
                );
              }

              final referenceMinute =
                  query.departMinuteOfDay ?? _currentMinuteOfDay();
              final orderedTrips = _sortByDepartureTime(trips, referenceMinute);
              final searchText = _normalizeSearch(_searchController.text);
              final matchingTrips = orderedTrips.where((trip) {
                if (searchText.isEmpty) return true;
                final stationNames = _normalizeSearch(
                  '${trip.fromNameAr} ${trip.toNameAr}',
                );
                return stationNames.contains(searchText);
              }).toList();

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (widget.safeMode) ...[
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.stationSearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .deleteButtonTooltip,
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                    ),
                  ),
                  _showMetroMapButton(context),
                  if (matchingTrips.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: BorderedCard(
                          child: Text(
                            context.langCode == 'ar'
                                ? 'مفيش رحلات'
                                : l10n.noTrips,
                            style: context.text.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  else
                    for (final trip in matchingTrips) ...[
                      BackendTripCard(
                        trip: trip,
                        onShowOnMap: () =>
                            BackendTripCard.showTripOnMap(context, trip),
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

class _TripsErrorView extends StatelessWidget {
  const _TripsErrorView({
    required this.error,
    required this.isOnline,
    required this.onRetry,
  });

  final Object error;
  final bool? isOnline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final currentError = error;
    final apiStatusCode = currentError is ApiException
        ? currentError.statusCode
        : null;
    final message = isOnline == false
        ? context.l10n.errorBody
        : isOnline == true && apiStatusCode != null
        ? context.l10n.tripsApiError
        : context.l10n.tripsServerUnavailable;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Icon(
              isOnline == false
                  ? Icons.wifi_off_rounded
                  : Icons.cloud_off_outlined,
              size: 48,
              color: context.colors.error,
            ),
            Text(
              context.l10n.errorTitle,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              message,
              style: context.text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _showMetroMapButton(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: OutlinedButton.icon(
      onPressed: () async {
        await context.push<void>('/map?metroOnly=true');
      },
      icon: const Icon(Icons.map_outlined),
      label: Text(context.l10n.showStationOnMap),
    ),
  );
}

int _currentMinuteOfDay() {
  final now = TimeOfDay.now();
  return now.hour * 60 + now.minute;
}

String _normalizeSearch(String value) {
  return value.trim().toLowerCase().replaceAll(
    RegExp(r'[\u064B-\u065F\u0670\u0640]'),
    '',
  );
}

List<BackendTrip> _sortByDepartureTime(
  List<BackendTrip> trips,
  int referenceMinute,
) {
  final indexedTrips = trips.asMap().entries.toList();
  indexedTrips.sort((first, second) {
    final firstMinute = first.value.departureMinuteOfDay;
    final secondMinute = second.value.departureMinuteOfDay;
    if (firstMinute == null || secondMinute == null) {
      if (firstMinute == null && secondMinute == null) {
        return first.key.compareTo(second.key);
      }
      return firstMinute == null ? 1 : -1;
    }

    final firstOffset = (firstMinute - referenceMinute + 1440) % 1440;
    final secondOffset = (secondMinute - referenceMinute + 1440) % 1440;
    final timeOrder = firstOffset.compareTo(secondOffset);
    return timeOrder == 0 ? first.key.compareTo(second.key) : timeOrder;
  });
  return indexedTrips.map((entry) => entry.value).toList(growable: false);
}
