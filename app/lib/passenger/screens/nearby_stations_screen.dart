import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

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
import '../../core/services/open_street_map_note.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_button.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/app_list_row.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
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
  static final _filterModes = TransitMode.values;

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
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) =>
          appSurfaceContent(sheetContext, const StationPickerSheet()),
    );
    if (station != null && mounted) await _startTrip(station);
  }

  Future<void> _helpAddStation(LatLng position) async {
    var opened = false;
    try {
      opened = await launchUrl(
        openStreetMapNoteUri(position),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.helpAddStationOpenFailed)),
      );
    }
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
                metroStationDisplayName(
                  context,
                  station.name.values['ar'] ?? station.name.of('ar'),
                ),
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
        top: false,
        child: Column(
          children: [
            if (nearby.isLoadingLocation) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                      l10n.nearbyLocationRequired,
                      style: context.text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  SizedBox(
                    height: 52,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: 8,
                        children: [
                          _NearbyModeChip(
                            label: l10n.modeAll,
                            icon: Icons.select_all,
                            selected: nearby.modeFilter == null,
                            onTap: () => ref
                                .read(nearbyStationsProvider.notifier)
                                .setModeFilter(null),
                          ),
                          for (final mode in _filterModes)
                            _NearbyModeChip(
                              label: mode.label(l10n),
                              icon: _modeIcon(mode),
                              selected: nearby.modeFilter == mode,
                              onTap: () => ref
                                  .read(nearbyStationsProvider.notifier)
                                  .setModeFilter(mode),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (nearby.position == null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: AppButton.secondary(
                        onPressed: _chooseManualLocation,
                        icon: Icons.map_outlined,
                        child: Text(l10n.manualLocationTitle),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Expanded(
                    child: AsyncView<List<NearestStation>>(
                      value: ref.watch(nearestStationsProvider),
                      onRetry: () {
                        ref.invalidate(stationsProvider);
                        ref.invalidate(nearestStationsProvider);
                      },
                      builder: (results) {
                        if (results.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  BorderedCard(
                                    child: Text(
                                      context.langCode == 'ar'
                                          ? 'مفيش محطات قريبة منك'
                                          : l10n.noNearbyStations,
                                      style: AppTextStyles.cardTitle(
                                        color: context.colors.onSurface,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AppButton.secondary(
                                    onPressed: _chooseStationManually,
                                    icon: Icons.search,
                                    child: Text(
                                      context.langCode == 'ar'
                                          ? 'اختار محطة يدوياً'
                                          : l10n.manualLocationTitle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        final position = nearby.position;
                        final showLocationNotice = position == null;
                        final showCoverageNotice =
                            position != null &&
                            results.first.distanceMeters >
                                AppConfig.nearbyStationCoverageWarningMeters;
                        final noticeCount =
                            (showLocationNotice || showCoverageNotice) ? 1 : 0;
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          itemCount: results.length + noticeCount,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            if (noticeCount == 1 && index == 0) {
                              if (showLocationNotice) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: BorderedCard(
                                    child: Text(
                                      context.l10n.nearbyLocationRequired,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.cardBody(
                                        color: context.colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return NearbyStationCoverageNotice(
                                distanceMeters: results.first.distanceMeters,
                                onChooseManually: _chooseStationManually,
                                onHelpAddStation: () =>
                                    unawaited(_helpAddStation(position)),
                              );
                            }
                            final result = results[index - noticeCount];
                            final identity = 'nearby-${result.station.id}';
                            return StaggeredReveal(
                              key: ValueKey(identity),
                              identity: identity,
                              index: index - noticeCount,
                              child: _StationCard(
                                result: result,
                                isFavorite: ref
                                    .watch(favoritesProvider)
                                    .stationIds
                                    .contains(result.station.id),
                                isWalkingTo:
                                    nearby.walkingStation?.id ==
                                    result.station.id,
                                hasArrived:
                                    nearby.arrivedStationId ==
                                    result.station.id,
                                onShowMap: () => unawaited(
                                  context.push(
                                    Uri(
                                      path: '/map',
                                      queryParameters: {
                                        'station': result.station.id,
                                      },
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
                                    unawaited(
                                      notifier.startWalking(result.station),
                                    );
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
          ],
        ),
      ),
    );
  }

  String _locationIssueText(BuildContext context, LocationIssue? issue) {
    final l10n = context.l10n;
    return switch (issue) {
      LocationIssue.permissionDenied => l10n.nearbyLocationRequired,
      LocationIssue.serviceDisabled => l10n.locationServicesDisabled,
      LocationIssue.positionUnavailable => l10n.locationPositionUnavailable,
      null => l10n.manualLocationHint,
    };
  }
}

IconData _modeIcon(TransitMode mode) => switch (mode) {
  TransitMode.metro => Icons.directions_subway,
  TransitMode.monorail => Icons.tram,
  TransitMode.electricTrain => Icons.train_outlined,
  TransitMode.brt => Icons.directions_bus_outlined,
  TransitMode.train => Icons.train_outlined,
  TransitMode.tram => Icons.tram,
  TransitMode.bus => Icons.directions_bus_outlined,
  TransitMode.microbus => Icons.airport_shuttle_outlined,
  TransitMode.ferry => Icons.directions_boat_outlined,
  TransitMode.walk => Icons.directions_walk,
};

class _NearbyModeChip extends StatelessWidget {
  const _NearbyModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppButton.chip(
      onPressed: onTap,
      selected: selected,
      icon: selected ? Icons.check : icon,
      child: Text(label, maxLines: 1),
    );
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
    final modeNames = station.modes.map((item) => item.label(l10n)).join(' · ');
    final subtitle = [
      if (modeNames.isNotEmpty) modeNames,
      if (result.locationAvailable) ...[
        _distanceLabel(context, result.distanceMeters),
        if (result.distanceMeters <= 10000)
          l10n.walkingDuration(result.walkingMinutes),
      ] else
        l10n.nearbyDistanceUnavailable,
    ].join(' · ');
    return AppListRow(
      title: metroStationDisplayName(
        context,
        station.name.values['ar'] ?? station.name.of('ar'),
      ),
      titleContent: Text(
        metroStationDisplayName(
          context,
          station.name.values['ar'] ?? station.name.of('ar'),
        ),
        style: AppTextStyles.listRowTitle(color: context.colors.onSurface),
        maxLines: 2,
      ),
      subtitle: subtitle,
      icon: _modeIcon(mode),
      onTap: onShowMap,
      showArrow: false,
      trailing: IconButton(
        tooltip: l10n.favoritesTitle,
        onPressed: onToggleFavorite,
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: context.colors.onSurface,
          fixedSize: const Size(48, 48),
          minimumSize: const Size(48, 48),
          maximumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          side: BorderSide.none,
          shape: const CircleBorder(),
          elevation: 0,
        ),
        icon: MotionIconSwitcher(
          icon: isFavorite ? Icons.star : Icons.star_border,
          state: isFavorite,
          size: 20,
        ),
      ),
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          DataSourceBadge(source: station.source.json),
          if (result.exceedsWalkingLimit)
            Text(
              l10n.outsideWalkingRange,
              style: AppTextStyles.caption(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          if (hasArrived)
            Text(
              l10n.arrivalNotification(
                metroStationDisplayName(
                  context,
                  station.name.values['ar'] ?? station.name.of('ar'),
                ),
              ),
              style: AppTextStyles.cardBody(color: context.colors.onSurface),
            ),
          AppButton.secondary(
            onPressed: onShowMap,
            icon: Icons.map_outlined,
            child: Text(l10n.showStationOnMap),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (allowTripSearch) ...[
                Expanded(
                  child: AppButton.primary(
                    onPressed: onStartTrip,
                    icon: Icons.route_outlined,
                    child: Text(l10n.startTripFromStation),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AppButton.secondary(
                  onPressed: onToggleWalking,
                  icon: isWalkingTo
                      ? Icons.stop_circle_outlined
                      : Icons.directions_walk,
                  child: Text(
                    isWalkingTo ? l10n.stopWalking : l10n.startWalking,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _distanceLabel(BuildContext context, double distanceMeters) {
    if (distanceMeters >= 1000) {
      final distanceKm = (distanceMeters / 1000).toStringAsFixed(1);
      return context.langCode == 'ar' ? '$distanceKm كم' : '$distanceKm km';
    }
    return context.langCode == 'ar'
        ? '${distanceMeters.round()} م'
        : '${distanceMeters.round()} m';
  }

  IconData _modeIcon(TransitMode mode) => switch (mode) {
    TransitMode.metro => Icons.directions_subway,
    TransitMode.monorail => Icons.tram,
    TransitMode.electricTrain => Icons.train_outlined,
    TransitMode.brt => Icons.directions_bus_outlined,
    TransitMode.train => Icons.train_outlined,
    TransitMode.tram => Icons.tram,
    TransitMode.bus => Icons.directions_bus_outlined,
    TransitMode.microbus => Icons.airport_shuttle_outlined,
    TransitMode.ferry => Icons.directions_boat_outlined,
    TransitMode.walk => Icons.directions_walk,
  };
}
