import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_icon_switcher.dart';

import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/enums.dart';
import '../../core/models/network.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/config/app_config.dart';
import '../../core/services/location_service.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/place_picker_sheet.dart';
import '../widgets/nearby_station_coverage_notice.dart';
import '../widgets/station_picker_sheet.dart';

class NearbyStationsScreen extends ConsumerStatefulWidget {
  const NearbyStationsScreen({super.key, this.allowTripSearch = true});

  final bool allowTripSearch;

  @override
  ConsumerState<NearbyStationsScreen> createState() =>
      _NearbyStationsScreenState();
}

class _NearbyStationsScreenState extends ConsumerState<NearbyStationsScreen> {
  static const _filterModes = [
    TransitMode.metro,
    TransitMode.train,
    TransitMode.tram,
    TransitMode.bus,
    TransitMode.microbus,
    TransitMode.ferry,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(nearbyStationsProvider.notifier).locate());
      }
    });
  }

  Future<void> _chooseManualLocation() async {
    final location = await context.push<LatLng>('/map?pick=true');
    if (location != null && mounted) {
      ref.read(nearbyStationsProvider.notifier).setManualLocation(location);
    }
  }

  Future<void> _chooseStationManually() async {
    final station = await showModalBottomSheet<Station>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const StationPickerSheet(),
    );
    if (station != null && mounted) await _startTrip(station);
  }

  Future<void> _helpAddStation(LatLng position) async {
    final l10n = context.l10n;
    await SharePlus.instance.share(
      ShareParams(
        title: l10n.helpAddStationTitle,
        text: l10n.helpAddStationMessage(
          position.latitude.toStringAsFixed(5),
          position.longitude.toStringAsFixed(5),
        ),
      ),
    );
  }

  Future<void> _startTrip(Station station) async {
    final governorates = await ref.read(governoratesProvider.future);
    final governorate = governorates
        .where((item) => item.id == station.governorateId)
        .firstOrNull;
    if (governorate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.stationRegionUnavailable)),
        );
      }
      return;
    }
    if (!mounted) return;
    unawaited(
      context.push(
        '/search',
        extra: PlaceSelection(governorate: governorate, station: station),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nearby = ref.watch(nearbyStationsProvider);
    ref.listen(
      nearbyStationsProvider.select((state) => state.arrivedStationId),
      (previous, current) {
        if (current == null || current == previous) return;
        final station = ref.read(nearbyStationsProvider).walkingStation;
        if (station == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.arrivalNotification(
                stationDisplayName(context, station.name.of(context.langCode)),
              ),
            ),
          ),
        );
      },
    );

    return Scaffold(
      appBar: TransitAppBar(
        title: Text(l10n.nearestStationsTitle),
        actions: [
          IconButton(
            tooltip: l10n.nearestStationButton,
            onPressed: () =>
                unawaited(ref.read(nearbyStationsProvider.notifier).locate()),
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (nearby.isLoadingLocation) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (nearby.locationIssue != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        _locationIssueText(context, nearby.locationIssue!),
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (nearby.position == null)
                    Text(
                      l10n.manualLocationHint,
                      style: context.text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: FilterChip(
                            label: Text(l10n.modeAll),
                            selected: nearby.modeFilter == null,
                            onSelected: (_) => ref
                                .read(nearbyStationsProvider.notifier)
                                .setModeFilter(null),
                          ),
                        ),
                        for (final mode in _filterModes)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: FilterChip(
                              label: Text(mode.label(l10n)),
                              selected: nearby.modeFilter == mode,
                              onSelected: (selected) => ref
                                  .read(nearbyStationsProvider.notifier)
                                  .setModeFilter(selected ? mode : null),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (nearby.position == null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: OutlinedButton.icon(
                        onPressed: _chooseManualLocation,
                        icon: const Icon(Icons.map_outlined),
                        label: Text(l10n.manualLocationTitle),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: AsyncView<List<NearestStation>>(
                value: ref.watch(nearestStationsProvider),
                onRetry: () {
                  ref.invalidate(stationsProvider);
                  ref.invalidate(nearestStationsProvider);
                },
                builder: (results) {
                  if (nearby.position == null) {
                    return Center(
                      child: Text(
                        _locationIssueText(context, nearby.locationIssue),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (results.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          l10n.noNearbyStations,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  final position = nearby.position!;
                  final showCoverageNotice =
                      results.first.distanceMeters >
                      AppConfig.nearbyStationCoverageWarningMeters;
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: results.length + (showCoverageNotice ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      if (showCoverageNotice && index == 0) {
                        return NearbyStationCoverageNotice(
                          distanceMeters: results.first.distanceMeters,
                          onChooseManually: _chooseStationManually,
                          onHelpAddStation: () =>
                              unawaited(_helpAddStation(position)),
                        );
                      }
                      final result =
                          results[index - (showCoverageNotice ? 1 : 0)];
                      final identity = 'nearby-${result.station.id}';
                      return StaggeredReveal(
                        key: ValueKey(identity),
                        identity: identity,
                        index: index - (showCoverageNotice ? 1 : 0),
                        child: _StationCard(
                          result: result,
                          isFavorite: ref
                              .watch(favoritesProvider)
                              .stationIds
                              .contains(result.station.id),
                          isWalkingTo:
                              nearby.walkingStation?.id == result.station.id,
                          hasArrived:
                              nearby.arrivedStationId == result.station.id,
                          onShowMap: () => unawaited(
                            context.push(
                              Uri(
                                path: '/map',
                                queryParameters: {'station': result.station.id},
                              ).toString(),
                            ),
                          ),
                          onStartTrip: () =>
                              unawaited(_startTrip(result.station)),
                          allowTripSearch: widget.allowTripSearch,
                          onToggleFavorite: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleStation(result.station.id),
                          onToggleWalking: () {
                            final notifier = ref.read(
                              nearbyStationsProvider.notifier,
                            );
                            if (nearby.walkingStation?.id ==
                                result.station.id) {
                              notifier.stopWalking();
                            } else {
                              unawaited(notifier.startWalking(result.station));
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _locationIssueText(BuildContext context, LocationIssue? issue) {
    final l10n = context.l10n;
    return switch (issue) {
      LocationIssue.permissionDenied => l10n.locationDenied,
      LocationIssue.serviceDisabled => l10n.locationServicesDisabled,
      LocationIssue.positionUnavailable => l10n.locationPositionUnavailable,
      null => l10n.manualLocationHint,
    };
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({
    required this.result,
    required this.isFavorite,
    required this.isWalkingTo,
    required this.hasArrived,
    required this.onShowMap,
    required this.onStartTrip,
    required this.allowTripSearch,
    required this.onToggleFavorite,
    required this.onToggleWalking,
  });

  final NearestStation result;
  final bool isFavorite;
  final bool isWalkingTo;
  final bool hasArrived;
  final VoidCallback onShowMap;
  final VoidCallback onStartTrip;
  final bool allowTripSearch;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleWalking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final station = result.station;
    final mode = station.modes.isEmpty
        ? TransitMode.metro
        : station.modes.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ModeIcon(mode: mode, size: 36),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StationNameLabel(
                    name: station.name.of(context.langCode),
                    englishOnly:
                        context.langCode == 'ar' &&
                        !station.name.values.containsKey('ar'),
                    style: context.text.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.favoritesTitle,
                  onPressed: onToggleFavorite,
                  icon: MotionIconSwitcher(
                    icon: isFavorite ? Icons.star : Icons.star_border,
                    state: isFavorite,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DataSourceBadge(source: station.source.json),
                for (final stationMode in station.modes)
                  Text(stationMode.label(l10n)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.distanceEstimate(result.distanceMeters.round()),
              style: context.text.bodyMedium,
            ),
            Text(
              l10n.walkingDuration(result.walkingMinutes),
              style: context.text.bodyMedium,
            ),
            if (result.exceedsWalkingLimit)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.outsideWalkingRange,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            if (hasArrived)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.arrivalNotification(
                    stationDisplayName(
                      context,
                      station.name.of(context.langCode),
                    ),
                  ),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: onShowMap,
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.showStationOnMap),
                ),
                if (allowTripSearch)
                  TextButton.icon(
                    onPressed: onStartTrip,
                    icon: const Icon(Icons.route_outlined),
                    label: Text(l10n.startTripFromStation),
                  ),
                OutlinedButton.icon(
                  onPressed: onToggleWalking,
                  icon: Icon(
                    isWalkingTo
                        ? Icons.stop_circle_outlined
                        : Icons.directions_walk,
                  ),
                  label: Text(
                    isWalkingTo ? l10n.stopWalking : l10n.startWalking,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
