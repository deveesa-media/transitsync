import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/backend_trip.dart';
import '../../core/models/network.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/trip.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/firestore_fares_provider.dart';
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
  const ResultsScreen({
    super.key,
    required this.query,
    this.trainMode = false,
    this.safeMode = false,
  });

  final TripQuery query;
  final bool trainMode;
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
    if (query.fromId.trim().isEmpty || query.toId.trim().isEmpty) {
      return Scaffold(
        appBar: TransitAppBar(title: Text(l10n.resultsTitle)),
        body: SafeArea(
          top: false,
          child: ContentWidth(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      l10n.chooseBothPlaces,
                      style: context.text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/search'),
                      icon: const Icon(Icons.route_outlined),
                      label: Text(l10n.searchTrips),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (widget.trainMode) return _buildTrainPlan(context, query);

    final tripsValue = ref.watch(backendTripsProvider(query));
    final connectivity = ref.watch(connectivityProvider);
    final localDataset = ref.watch(localTransitDatasetProvider).asData?.value;
    final stations = ref.watch(stationsProvider).asData?.value ?? const [];
    final fromStation = stations
        .where((station) => station.id == query.fromId)
        .firstOrNull;
    final toStation = stations
        .where((station) => station.id == query.toId)
        .firstOrNull;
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
            tooltip: l10n.favoritesTitle,
            onPressed: () => context.push('/favorites'),
            icon: const Icon(Icons.favorite_border),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: Column(
            children: [
              if (fromStation != null && toStation != null)
                _LiveFarePanel(
                  fromGovernorateId: fromStation.governorateId,
                  toGovernorateId: toStation.governorateId,
                ),
              Expanded(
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
                                l10n.resultsSchedulesAdmin,
                                style: context.text.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              onPressed: () => context.go('/search'),
                              icon: const Icon(Icons.route_outlined),
                              label: Text(
                                l10n.searchTrips,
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
                          l10n.resultsOsmStations,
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
                          title: Text(
                            context.langCode == 'ar'
                                ? station.nameAr
                                : station.nameEn,
                          ),
                          subtitle: Text(
                            context.langCode == 'ar'
                                ? station.governorate
                                : station.city,
                          ),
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
                            l10n.noTrips,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrainPlan(BuildContext context, TripQuery query) {
    return Scaffold(
      appBar: TransitAppBar(title: Text(context.l10n.resultsTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView<List<Station>>(
            value: ref.watch(stationsProvider),
            onRetry: () => ref.invalidate(stationsProvider),
            builder: (stations) {
              if (stations.isEmpty) {
                return _TrainPlanMessage(
                  message: context.l10n.resultsNoStations,
                  onRetry: () => ref.invalidate(stationsProvider),
                );
              }
              final from = stations
                  .where((station) => station.id == query.fromId)
                  .firstOrNull;
              final to = stations
                  .where((station) => station.id == query.toId)
                  .firstOrNull;
              if (from == null || to == null) {
                return _TrainPlanMessage(
                  message: context.l10n.chooseStation,
                  onRetry: () => context.go('/search'),
                  retryLabel: context.l10n.searchTrips,
                );
              }
              return _ApproximateTrainRoute(
                from: from,
                to: to,
                stations: stations,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LiveFarePanel extends ConsumerWidget {
  const _LiveFarePanel({
    required this.fromGovernorateId,
    required this.toGovernorateId,
  });

  final String fromGovernorateId;
  final String toGovernorateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = FareRoute(
      fromGovernorateId: fromGovernorateId,
      toGovernorateId: toGovernorateId,
    );
    final provider = passengerFaresProvider(route);
    ref.listen(provider, (previous, next) {
      final before = previous?.asData?.value;
      final after = next.asData?.value;
      if (before == null || after == null) return;
      final previousById = {for (final fare in before) fare.id: fare};
      final updatedFromServer = after.any((fare) {
        final oldFare = previousById[fare.id];
        return !fare.isFromCache &&
            (oldFare == null || !fare.hasSameFare(oldFare));
      });
      if (updatedFromServer) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminPriceUpdatedLive)),
        );
      }
    });
    final fares = ref.watch(provider);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: BorderedCard(
        margin: EdgeInsets.zero,
        child: fares.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint(
              'Loading passenger Firestore fare failed: $error\n$stackTrace',
            );
            return Text(l10n.errorTitle);
          },
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.transportCompareTitle,
                style: context.text.titleMedium,
              ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(l10n.transportCompareNoFare),
                ),
              for (final fare in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${fare.mode} · ${fare.grade}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${l10n.adminFareDate}: '
                    '${MaterialLocalizations.of(context).formatMediumDate(fare.fareDate.toLocal())}',
                  ),
                  trailing: Text(
                    fare.price.toStringAsFixed(2),
                    style: context.text.titleMedium,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApproximateTrainRoute extends StatelessWidget {
  const _ApproximateTrainRoute({
    required this.from,
    required this.to,
    required this.stations,
  });

  final Station from;
  final Station to;
  final List<Station> stations;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final transfer = _findCairoTransfer(stations, from, to);
    final legs = _buildApproximateTrainLegs(stations, from, to, transfer);
    final estimatedMinutes = transfer == null
        ? _estimatedMinutes(from, to)
        : _estimatedMinutes(from, transfer, to);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          context.l10n.approximateTrainRoute,
          style: context.text.titleLarge?.copyWith(color: textColor),
        ),
        const SizedBox(height: AppSpacing.md),
        BorderedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                transfer == null
                    ? context.l10n.approximateDirectTrainRoute
                    : context.l10n.approximateOneTransferTrainRoute,
                key: const ValueKey<String>('approximate_train_route_type'),
                style: context.text.titleMedium?.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.approximateFromStation(
                  from.name.of(context.langCode),
                ),
                style: context.text.bodyMedium?.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                context.l10n.approximateToStation(to.name.of(context.langCode)),
                style: context.text.bodyMedium?.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.approximateScheduleWarning,
                style: context.text.bodyMedium?.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                estimatedMinutes == null
                    ? context.l10n.approximateDurationUnavailable
                    : context.l10n.approximateDurationLabel(
                        _formatApproximateDuration(context, estimatedMinutes),
                      ),
                key: const ValueKey<String>('approximate_train_duration'),
                style: context.text.bodyMedium?.copyWith(color: textColor),
              ),
              if (transfer != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.l10n.approximateTransferAt(
                    transfer.name.of(context.langCode),
                  ),
                  style: context.text.bodyMedium?.copyWith(color: textColor),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var index = 0; index < legs.length; index++) ...[
          _ApproximateTrainLegCard(index: index, leg: legs[index]),
          const SizedBox(height: AppSpacing.md),
        ],
        OutlinedButton.icon(
          onPressed: () => context.go('/search'),
          icon: const Icon(Icons.edit_location_alt_outlined),
          label: Text(context.l10n.searchTrips),
        ),
      ],
    );
  }
}

class _ApproximateTrainLeg {
  const _ApproximateTrainLeg({
    required this.from,
    required this.to,
    required this.stations,
  });

  final Station from;
  final Station to;
  final List<Station> stations;
}

class _ApproximateTrainLegCard extends StatelessWidget {
  const _ApproximateTrainLegCard({required this.index, required this.leg});

  final int index;
  final _ApproximateTrainLeg leg;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.approximateLegLabel(
              index + 1,
              leg.from.name.of(context.langCode),
              leg.to.name.of(context.langCode),
            ),
            style: context.text.titleMedium?.copyWith(color: textColor),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (stationIndex, station) in leg.stations.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(
                    stationIndex == 0 || stationIndex == leg.stations.length - 1
                        ? Icons.train_outlined
                        : Icons.circle,
                    size:
                        stationIndex == 0 ||
                            stationIndex == leg.stations.length - 1
                        ? 18
                        : 8,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      station.name.of(context.langCode),
                      style: context.text.bodyMedium?.copyWith(
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

Station? _findCairoTransfer(List<Station> stations, Station from, Station to) {
  if (!from.isTrain || !to.isTrain || from.id == to.id) return null;
  final fromCorridor = _stationCorridorPrefix(from.id);
  if (fromCorridor != null && fromCorridor == _stationCorridorPrefix(to.id)) {
    return null;
  }

  for (final station in stations) {
    if (station.id == 'enr-cairo-aswan-001' &&
        station.id != from.id &&
        station.id != to.id) {
      return station;
    }
  }
  for (final station in stations) {
    if (station.name.of('ar') == 'القاهرة' &&
        station.isTrain &&
        station.id != from.id &&
        station.id != to.id) {
      return station;
    }
  }
  return null;
}

List<_ApproximateTrainLeg> _buildApproximateTrainLegs(
  List<Station> stations,
  Station from,
  Station to,
  Station? transfer,
) {
  if (transfer == null) {
    return [
      _ApproximateTrainLeg(from: from, to: to, stations: [from, to]),
    ];
  }

  final firstCorridorPrefix = _stationCorridorPrefix(from.id);
  final transferCorridorPrefix = _stationCorridorPrefix(transfer.id);
  var firstLegStops = <Station>[from, transfer];
  if (firstCorridorPrefix == 'enr-alexandria-abu-qir-' &&
      transferCorridorPrefix == 'enr-cairo-aswan-') {
    final cairoRailTerminus = stations
        .where((station) => station.id == 'enr-alexandria-abu-qir-071')
        .firstOrNull;
    if (cairoRailTerminus != null) {
      firstLegStops = [
        ..._stationsOnCorridor(stations, from, cairoRailTerminus),
        transfer,
      ];
    }
  }
  final secondLegStops = _stationsOnCorridor(stations, transfer, to);

  return [
    _ApproximateTrainLeg(from: from, to: transfer, stations: firstLegStops),
    _ApproximateTrainLeg(from: transfer, to: to, stations: secondLegStops),
  ];
}

List<Station> _stationsOnCorridor(
  List<Station> allStations,
  Station from,
  Station to,
) {
  final fromSequence = _stationSequence(from.id);
  final toSequence = _stationSequence(to.id);
  final prefix = _stationCorridorPrefix(from.id);
  if (fromSequence == null ||
      toSequence == null ||
      prefix == null ||
      _stationCorridorPrefix(to.id) != prefix) {
    return [from, to];
  }

  final low = math.min(fromSequence, toSequence);
  final high = math.max(fromSequence, toSequence);
  final direction = fromSequence <= toSequence ? 1 : -1;
  final stops =
      allStations.where((station) {
        final sequence = _stationSequence(station.id);
        return station.id.startsWith(prefix) &&
            sequence != null &&
            sequence >= low &&
            sequence <= high;
      }).toList()..sort((first, second) {
        final order = _stationSequence(first.id)!
            .compareTo(_stationSequence(second.id)!);
        return order * direction;
      });

  if (stops.isEmpty || stops.first.id != from.id) {
    stops.insert(0, from);
  }
  if (stops.last.id != to.id) stops.add(to);
  return stops;
}

String? _stationCorridorPrefix(String stationId) {
  if (stationId.startsWith('enr-cairo-aswan-')) {
    return 'enr-cairo-aswan-';
  }
  if (stationId.startsWith('enr-alexandria-abu-qir-')) {
    return 'enr-alexandria-abu-qir-';
  }
  return null;
}

int? _stationSequence(String stationId) {
  final match = RegExp(r'-(\d+)$').firstMatch(stationId);
  return match == null ? null : int.tryParse(match.group(1)!);
}

int? _estimatedMinutes(Station from, [Station? transfer, Station? to]) {
  final destination = to ?? transfer;
  if (destination == null ||
      !_hasCoordinates(from) ||
      !_hasCoordinates(destination)) {
    return null;
  }

  var distanceKm = _distanceKm(from, destination);
  if (to != null && transfer != null) {
    if (!_hasCoordinates(transfer)) return null;
    distanceKm = _distanceKm(from, transfer) + _distanceKm(transfer, to);
  }

  const trackDistanceFactor = 1.15;
  const averageTrainSpeedKmh = 70.0;
  const transferBufferMinutes = 30;
  final travelMinutes =
      distanceKm * trackDistanceFactor / averageTrainSpeedKmh * 60;
  final totalMinutes =
      travelMinutes.ceil() +
      (transfer != null && to != null ? transferBufferMinutes : 0);
  return ((totalMinutes + 59) ~/ 60) * 60;
}

bool _hasCoordinates(Station station) =>
    station.hasCoordinates;

double _distanceKm(Station first, Station second) {
  const earthRadiusKm = 6371.0;
  final latitudeDelta = _radians(second.latitude - first.latitude);
  final longitudeDelta = _radians(second.longitude - first.longitude);
  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2) +
      math.cos(_radians(first.latitude)) *
          math.cos(_radians(second.latitude)) *
          math.pow(math.sin(longitudeDelta / 2), 2);
  return earthRadiusKm * 2 * math.asin(math.sqrt(haversine));
}

double _radians(double degrees) => degrees * math.pi / 180;

String _formatApproximateDuration(BuildContext context, int minutes) =>
    context.l10n.durationShort(minutes);

class _TrainPlanMessage extends StatelessWidget {
  const _TrainPlanMessage({
    required this.message,
    required this.onRetry,
    this.retryLabel,
  });

  final String message;
  final VoidCallback onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(message, style: context.text.titleLarge),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(retryLabel ?? context.l10n.retry),
          ),
        ],
      ),
    ),
  );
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
