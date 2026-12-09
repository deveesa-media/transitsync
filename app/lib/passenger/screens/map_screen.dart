import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/motion/motion_icon_switcher.dart';
import '../../core/models/backend_trip.dart';
import '../../core/models/enums.dart';
import '../../core/models/gtfs_metro_station.dart';
import '../../core/models/map_journey.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/network.dart';
import '../../core/models/localized_text.dart';
import '../../core/data/json_transit_repository.dart';
import '../../core/data/egypt_governorates.dart';
import '../../core/config/app_config.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/meeting_point_service.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/services/station_rating_service.dart';
import '../../core/theme/app_button.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/utils/egypt_transit_regions.dart';
import '../../core/utils/metro_station_utils.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
import '../widgets/place_picker_sheet.dart';

enum _MapTypeFilter { all, train, metro, monorail, brt, electricTrain, tram }

const _supportedMapTypes = {
  TransportType.metro,
  TransportType.monorail,
  TransportType.electricTrain,
  TransportType.brt,
  TransportType.train,
  TransportType.tram,
};
const _mapGovernorateOrder = [
  'cairo',
  'giza',
  'alexandria',
  'dakahlia',
  'red-sea',
  'beheira',
  'fayoum',
  'gharbia',
  'ismailia',
  'monufia',
  'minya',
  'qalyubia',
  'new-valley',
  'suez',
  'aswan',
  'assiut',
  'beni-suef',
  'port-said',
  'damietta',
  'sharqia',
  'south-sinai',
  'kafr-el-sheikh',
  'matrouh',
  'luxor',
  'qena',
  'north-sinai',
  'sohag',
];

extension on _MapTypeFilter {
  TransportType? get transportType => switch (this) {
    _MapTypeFilter.all => null,
    _MapTypeFilter.metro => TransportType.metro,
    _MapTypeFilter.monorail => TransportType.monorail,
    _MapTypeFilter.electricTrain => TransportType.electricTrain,
    _MapTypeFilter.brt => TransportType.brt,
    _MapTypeFilter.train => TransportType.train,
    _MapTypeFilter.tram => TransportType.tram,
  };

  String label(AppLocalizations l10n) => switch (this) {
    _MapTypeFilter.all => l10n.modeAll,
    _MapTypeFilter.metro => l10n.mapFilterMetro,
    _MapTypeFilter.monorail => l10n.mapFilterMonorail,
    _MapTypeFilter.electricTrain => l10n.mapFilterElectricTrain,
    _MapTypeFilter.brt => l10n.mapFilterBrt,
    _MapTypeFilter.train => l10n.mapFilterTrain,
    _MapTypeFilter.tram => l10n.mapFilterTram,
  };

  IconData get icon => switch (this) {
    _MapTypeFilter.all => Icons.select_all,
    _MapTypeFilter.metro => TransitMode.metro.icon,
    _MapTypeFilter.monorail => TransitMode.monorail.icon,
    _MapTypeFilter.electricTrain => TransitMode.electricTrain.icon,
    _MapTypeFilter.brt => TransitMode.brt.icon,
    _MapTypeFilter.train => TransitMode.train.icon,
    _MapTypeFilter.tram => TransitMode.tram.icon,
  };

  Color get color => switch (this) {
    _MapTypeFilter.all => AppColors.primary,
    _MapTypeFilter.metro => const Color(0xFFE53935),
    _MapTypeFilter.monorail => const Color(0xFF7E57C2),
    _MapTypeFilter.electricTrain => const Color(0xFF2E7D32),
    _MapTypeFilter.brt => const Color(0xFF1976D2),
    _MapTypeFilter.train => AppColors.primary,
    _MapTypeFilter.tram => const Color(0xFFFBC02D),
  };
}

Widget _mapFrame(Widget child) => Container(
  key: const ValueKey<String>('map-frame'),
  margin: const EdgeInsets.all(8),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white, width: 1),
    boxShadow: const [
      BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
  ),
  padding: const EdgeInsets.all(4),
  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
);

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({
    super.key,
    this.selectLocation = false,
    this.focusStationId,
    this.meetingPoint,
    this.gtfsMetroOnly = false,
    this.journey,
  });

  final bool selectLocation;
  final String? focusStationId;
  final MeetingPointMapData? meetingPoint;
  final bool gtfsMetroOnly;
  final MapJourney? journey;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late Future<TransitDataset> _mapStationsFuture;
  TransitDataset? _mapReferenceDataset;
  String? _region;
  int _mapRetryGeneration = 0;
  bool _mapLoadingCancelled = false;
  bool _mapStyleUnavailable = false;
  bool _mapStationCardExpanded = false;
  bool _mapFullScreen = false;
  bool _meetingSelectionActive = false;
  LatLng? _firstMeetingLocation;
  LatLng? _secondMeetingLocation;
  _MapTypeFilter _selectedFilter = _MapTypeFilter.all;
  GtfsMetroStation? _selectedGtfsStation;
  double _gtfsMapZoom = 10.5;
  Future<BackendTrip?>? _nearestTrip;

  @override
  void initState() {
    super.initState();
    if (!widget.gtfsMetroOnly) {
      _mapStationsFuture = _loadMapStations();
      unawaited(_loadMapReferenceDataset());
    }
  }

  Future<TransitDataset> _loadMapStations() async {
    return ref
        .read(mapTransitDatasetProvider.future)
        .timeout(const Duration(seconds: 10));
  }

  Future<void> _loadMapReferenceDataset() async {
    try {
      final dataset = await ref.read(mapReferenceDatasetProvider.future);
      if (!mounted) return;
      setState(() => _mapReferenceDataset = dataset);
    } on Object catch (error, stackTrace) {
      debugPrint('Loading map reference data failed: $error\n$stackTrace');
    }
  }

  TransitDataset _mapDatasetWithReferenceData(TransitDataset stations) {
    final reference = _mapReferenceDataset;
    if (reference == null) return stations;
    return TransitDataset(
      meta: reference.meta,
      stations: stations.stations,
      lines: reference.lines,
      routes: reference.routes,
    );
  }

  void _retryMapStations() {
    ref.invalidate(mapTransitDatasetProvider);
    setState(() {
      _mapLoadingCancelled = false;
      _mapStationsFuture = _loadMapStations();
    });
  }

  void _cancelMapStations() {
    ref.invalidate(mapTransitDatasetProvider);
    setState(() => _mapLoadingCancelled = true);
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onMapFallbackChanged(bool usingFallback) {
    if (!mounted) return;
    setState(() => _mapStyleUnavailable = usingFallback);
  }

  void _onMapError(String error) {
    if (!mounted) return;
    if (widget.gtfsMetroOnly) {
      debugPrint('GTFS map is unavailable: $error');
      setState(() => _mapStyleUnavailable = true);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  void _retryMap() {
    setState(() {
      _mapStyleUnavailable = false;
      _mapRetryGeneration++;
    });
  }

  String _regionDisplayName(BuildContext context, String region) {
    final city = region.split('|').skip(1).join('|');
    if (region == 'EG|Egypt') return context.l10n.mapRegionEgypt;
    if (city == greaterCairoRegionName) return context.l10n.greaterCairo;
    final governorate = egyptGovernorates
        .where(
          (item) => item.name.values.values.any(
            (name) => name.toLowerCase() == city.toLowerCase(),
          ),
        )
        .firstOrNull;
    if (governorate != null) {
      return governorateDisplayName(context, governorate);
    }
    return governorateTextDisplayName(context, city);
  }

  Future<void> _showRegionPicker({
    required List<String> regions,
    required Map<String, int> stationCounts,
    required String selectedRegion,
    required List<TransitStation> stations,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = await showModalBottomSheet<String>(
      context: context,
      sheetAnimationStyle: AnimationStyle.noAnimation,
      showDragHandle: false,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.bottomSheetDark : AppColors.card,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.fieldBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.mapRegion,
                    style: AppTextStyles.cardTitle(
                      color: isDark
                          ? AppColors.textOnScaffoldDark
                          : AppColors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.card,
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.fieldBorder,
                        width: isDark ? 1 : 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListView.separated(
                      itemCount: regions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final region = regions[index];
                        final isSelected = region == selectedRegion;
                        final count = stationCounts[region] ?? 0;
                        return InkWell(
                          onTap: () => Navigator.of(context).pop(region),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.listRowDark
                                  : AppColors.card,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : isDark
                                    ? AppColors.borderDark
                                    : AppColors.border,
                                width: isSelected ? 2 : (isDark ? 1 : 1.5),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _regionDisplayName(context, region),
                                    style:
                                        AppTextStyles.listRowTitle(
                                          color: isDark
                                              ? AppColors.textOnScaffoldDark
                                              : AppColors.text,
                                        ).copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  context.l10n.mapStationCount(count),
                                  style: AppTextStyles.listRowSubtitle(
                                    color: AppColors.primary,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _region = selected);
    final center = _regionCenter(selected, stations);
    final cameraMove = AppMapControllerStore.instance.moveTo(
      latitude: center.latitude,
      longitude: center.longitude,
      zoom: selected == 'EG|Egypt' ? 5 : 12,
    );
    await ref.read(preferencesServiceProvider).setLastMapRegion(selected);
    await cameraMove;
  }

  Future<void> _centerOnUserLocation() async {
    var position = ref.read(nearbyStationsProvider).position;
    if (position == null) {
      await ref.read(nearbyStationsProvider.notifier).locate();
      if (!mounted) return;
      position = ref.read(nearbyStationsProvider).position;
    }
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.gtfsMetroOnly
                ? context.l10n.mapUnavailable
                : context.l10n.safeTripLocationUnavailable,
          ),
        ),
      );
      return;
    }
    await AppMapControllerStore.instance.moveTo(
      latitude: position.latitude,
      longitude: position.longitude,
      zoom: 15,
    );
  }

  bool _matchesFilter(TransitStation station) => switch (_selectedFilter) {
    _MapTypeFilter.all => station.types.any(_supportedMapTypes.contains),
    _ => station.types.contains(_selectedFilter.transportType),
  };

  bool _matchesRegion(TransitStation station, String region) {
    if (region == 'EG|Egypt') return station.country == 'EG';
    final parts = region.split('|');
    final governorate = parts.skip(1).join('|');
    return station.country == parts.first &&
        station.governorate.toLowerCase() == governorate.toLowerCase();
  }

  LatLng _regionCenter(String region, List<TransitStation> stations) {
    if (region == 'EG|Egypt') return const LatLng(30.0444, 31.2357);
    final city = region.split('|').skip(1).join('|').toLowerCase();
    if (city == greaterCairoRegionName.toLowerCase()) {
      return const LatLng(30.05, 31.25);
    }
    if (city == 'cairo') return const LatLng(30.04, 31.23);
    if (city == 'alexandria') return const LatLng(31.20, 29.92);
    final cityStations = stations
        .where(
          (station) =>
              station.hasCoordinates && _matchesRegion(station, region),
        )
        .toList(growable: false);
    if (cityStations.isEmpty) {
      final governorate = egyptGovernorates
          .where(
            (item) => item.name.values.values.any(
              (name) => name.toLowerCase() == city,
            ),
          )
          .firstOrNull;
      return governorate == null
          ? const LatLng(30.0444, 31.2357)
          : LatLng(governorate.latitude, governorate.longitude);
    }
    return LatLng(
      cityStations.map((station) => station.lat).reduce((a, b) => a + b) /
          cityStations.length,
      cityStations.map((station) => station.lng).reduce((a, b) => a + b) /
          cityStations.length,
    );
  }

  void _startMeetingSelection() {
    setState(() {
      _meetingSelectionActive = true;
      _firstMeetingLocation = null;
      _secondMeetingLocation = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.mapMeetingPointFirstPrompt)),
    );
  }

  void _onMapTap(LatLng point) {
    if (widget.selectLocation) {
      context.pop(point);
      return;
    }
    if (!_meetingSelectionActive) return;
    if (_firstMeetingLocation == null) {
      setState(() => _firstMeetingLocation = point);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapMeetingPointSecondPrompt)),
      );
      return;
    }

    setState(() {
      _meetingSelectionActive = false;
      _secondMeetingLocation = point;
    });
  }

  String _distanceLabel(double meters, AppLocalizations l10n) => meters >= 1000
      ? l10n.mapDistanceKilometers((meters / 1000).toStringAsFixed(1))
      : l10n.mapDistanceMeters(meters.round());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOffline = ref
        .watch(connectivityProvider)
        .when(
          data: (isOnline) => !isOnline,
          loading: () => true,
          error: (error, stackTrace) => true,
        );
    return Scaffold(
      appBar: _mapFullScreen
          ? null
          : TransitAppBar(
              title: Text(
                widget.gtfsMetroOnly ? l10n.mapFilterMetro : l10n.mapTitle,
              ),
              actions: widget.gtfsMetroOnly
                  ? const []
                  : [
                      IconButton(
                        tooltip: l10n.nearestStationButton,
                        onPressed: () => unawaited(context.push('/nearby')),
                        icon: const Icon(Icons.place_outlined),
                      ),
                    ],
            ),
      body: SafeArea(
        top: false,
        child: widget.gtfsMetroOnly
            ? _buildGtfsMetroBranch(context, isOffline: isOffline)
            : FutureBuilder<TransitDataset>(
                future: _mapStationsFuture,
                builder: (context, snapshot) {
                  if (_mapLoadingCancelled) {
                    return _buildMapWithoutStations(
                      context,
                      isOffline: isOffline,
                      isCancelled: true,
                    );
                  }
                  if (snapshot.connectionState != ConnectionState.done) {
                    return _buildMapWithoutStations(
                      context,
                      isOffline: isOffline,
                      isLoading: true,
                    );
                  }
                  if (snapshot.hasError) {
                    debugPrint(
                      'Loading map stations failed: ${snapshot.error}',
                    );
                    return _buildMapWithoutStations(
                      context,
                      isOffline: isOffline,
                      dataError: snapshot.error,
                    );
                  }
                  final dataset = snapshot.data;
                  if (dataset == null) {
                    return _buildMapWithoutStations(
                      context,
                      isOffline: isOffline,
                      dataError: StateError(
                        'The map stations response was empty.',
                      ),
                    );
                  }
                  return _buildMap(
                    context,
                    _mapDatasetWithReferenceData(dataset),
                    isOffline: isOffline,
                  );
                },
              ),
      ),
    );
  }

  Widget _buildGtfsMetroBranch(
    BuildContext context, {
    required bool isOffline,
  }) {
    final dataset = ref.watch(mapReferenceDatasetProvider).asData?.value;
    return ref
        .watch(gtfsMetroStationsProvider)
        .when(
          data: (stations) => _buildGtfsMetroMap(
            context,
            stations,
            dataset: dataset,
            isOffline: isOffline,
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              _buildGtfsMetroMapError(context, context.l10n.mapNeedInternet),
        );
  }

  Widget _buildGtfsMetroMapError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: BorderedCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(message),
              AppButton.secondary(
                onPressed: () => ref.invalidate(gtfsMetroStationsProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGtfsMetroMap(
    BuildContext context,
    List<GtfsMetroStation> stations, {
    required bool isOffline,
    TransitDataset? dataset,
  }) {
    if (stations.isEmpty) {
      return _buildGtfsMetroMapError(context, context.l10n.mapNoStations);
    }

    final location = ref.watch(
      nearbyStationsProvider.select((state) => state.position),
    );
    final journeySegments = _journeyCoordinates(widget.journey, dataset);
    final journeyCoordinates = journeySegments.expand((segment) => segment);
    final mapLatitude = journeyCoordinates.isEmpty
        ? null
        : journeyCoordinates.map((point) => point[0]).reduce((a, b) => a + b) /
              journeyCoordinates.length;
    final mapLongitude = journeyCoordinates.isEmpty
        ? null
        : journeyCoordinates.map((point) => point[1]).reduce((a, b) => a + b) /
              journeyCoordinates.length;
    final latitude = mapLatitude ?? 30.0444;
    final longitude = mapLongitude ?? 31.2357;
    return Stack(
      fit: StackFit.expand,
      children: [
        _mapFrame(
          RepaintBoundary(
            child: AppMap(
              key: ValueKey('gtfs-metro-map:$_mapRetryGeneration'),
              initialLatitude: latitude,
              initialLongitude: longitude,
              initialZoom: journeyCoordinates.isEmpty ? 10.5 : 12.5,
              stations: [
                for (final station in stations)
                  AppMapStation(
                    id: station.id,
                    nameArabic: metroStationDisplayName(
                      context,
                      station.nameAr,
                    ),
                    nameLatin: stationDisplayName(
                      context,
                      station.nameAr,
                      fallbackName: station.nameEn,
                    ),
                    latitude: station.latitude,
                    longitude: station.longitude,
                    mode: 'metro',
                  ),
                if (location != null)
                  AppMapStation(
                    id: 'user-location',
                    nameArabic: context.l10n.mapMyLocation,
                    nameLatin: context.l10n.mapMyLocation,
                    latitude: location.latitude,
                    longitude: location.longitude,
                    mode: 'user',
                  ),
                if (dataset != null)
                  for (final segment in widget.journey?.segments ?? const [])
                    for (final stationId in [segment.fromCode, segment.toCode])
                      if (stationId != null)
                        if (dataset.station(stationId) case final routeStation?)
                          if (routeStation.hasCoordinates)
                            AppMapStation(
                              id: 'journey-${routeStation.id}',
                              nameArabic: stationDisplayName(
                                context,
                                routeStation.nameAr,
                                fallbackName: routeStation.nameEn,
                              ),
                              nameLatin: stationDisplayName(
                                context,
                                routeStation.nameAr,
                                fallbackName: routeStation.nameEn,
                              ),
                              latitude: routeStation.lat,
                              longitude: routeStation.lng,
                              mode: 'meeting',
                            ),
              ],
              routes: [
                for (final segment in journeySegments)
                  if (segment.length > 1)
                    AppMapRoute(coordinates: segment, mode: 'metro'),
              ],
              clusterStations: false,
              languageCode: context.langCode,
              isOffline: isOffline,
              retryToken: _mapRetryGeneration,
              onTap: (latitude, longitude) =>
                  _onGtfsMetroMapTap(LatLng(latitude, longitude), stations),
              onZoomChanged: (zoom) {
                _gtfsMapZoom = zoom;
              },
              onFallbackChanged: _onMapFallbackChanged,
              onError: _onMapError,
            ),
          ),
        ),
        if (isOffline || _mapStyleUnavailable)
          PositionedDirectional(
            top: AppSpacing.sm,
            start: AppSpacing.sm,
            end: AppSpacing.sm,
            child: BorderedCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: context.colors.onSurface),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(context.l10n.mapNeedInternet)),
                  AppButton.secondary(
                    onPressed: _retryMap,
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          ),
        PositionedDirectional(
          bottom: _selectedGtfsStation == null ? AppSpacing.lg : 220,
          end: AppSpacing.sm,
          child: FloatingActionButton.small(
            heroTag: 'gtfs-map-my-location',
            tooltip: context.l10n.mapMyLocation,
            onPressed: () => unawaited(_centerOnUserLocation()),
            child: const Icon(Icons.my_location),
          ),
        ),
        if (journeySegments.any((segment) => segment.length < 2))
          PositionedDirectional(
            top: AppSpacing.xl + 48,
            start: AppSpacing.sm,
            end: AppSpacing.sm,
            child: BorderedCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                context.l10n.mapPartialRouteUnavailable,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        if (_selectedGtfsStation case final station?)
          PositionedDirectional(
            bottom: AppSpacing.md,
            start: AppSpacing.md,
            end: AppSpacing.md,
            child: BorderedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    metroStationDisplayName(
                      context,
                      station.nameAr,
                      fallbackName: station.nameEn,
                    ),
                    style: context.text.titleMedium,
                  ),
                  Text(context.l10n.mapLineLabel(station.line)),
                  FutureBuilder<BackendTrip?>(
                    future: _nearestTrip,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return Text(context.l10n.mapNearestTripSearching);
                      }
                      if (snapshot.hasError) {
                        return Text(context.l10n.mapScheduleUnavailable);
                      }
                      final trip = snapshot.data;
                      if (trip == null) {
                        return Text(context.l10n.mapNoNearbyTrip);
                      }
                      final destinationStation = stations
                          .where((candidate) => candidate.id == trip.toCode)
                          .firstOrNull;
                      final destinationName = destinationStation == null
                          ? trip.toNameAr.trim().isNotEmpty
                                ? trip.toNameAr
                                : trip.toCode
                          : metroStationDisplayName(
                              context,
                              destinationStation.nameAr,
                              fallbackName: destinationStation.nameEn,
                            );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.mapNearestTripInfo(
                              trip.departureTime ??
                                  context.l10n.mapTimeUnspecified,
                              destinationName,
                            ),
                            softWrap: true,
                          ),
                          Text(
                            context.l10n.historicalScheduleNotice,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      FilledButton.tonal(
                        onPressed: () =>
                            unawaited(_startSearchFromGtfsStation(station)),
                        child: Text(context.l10n.mapStartHere),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => unawaited(_openGtfsStation(station)),
                        icon: const Icon(Icons.directions),
                        label: Text(context.l10n.mapGoThere),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _onGtfsMetroMapTap(LatLng point, List<GtfsMetroStation> stations) {
    GtfsMetroStation? nearestStation;
    var nearestDistance = double.infinity;
    for (final station in stations) {
      final distance = NearestStationService.distanceMeters(
        point.latitude,
        point.longitude,
        station.latitude,
        station.longitude,
      );
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestStation = station;
      }
    }

    final metersPerPixel =
        156543.03392 *
        math.cos(point.latitude * math.pi / 180) /
        math.pow(2, _gtfsMapZoom);
    final tapThreshold = math.max(80.0, metersPerPixel * 12).toDouble();
    setState(() {
      _selectedGtfsStation = nearestDistance <= tapThreshold
          ? nearestStation
          : null;
      _nearestTrip = _selectedGtfsStation == null
          ? null
          : _findNearestGtfsTrip(_selectedGtfsStation!, stations);
    });
  }

  List<List<List<double>>> _journeyCoordinates(
    MapJourney? journey,
    TransitDataset? dataset,
  ) {
    if (journey == null) return const [];
    final segments = <List<List<double>>>[];
    for (final segment in journey.segments) {
      final coordinates = <List<double>>[];
      final wantedLine = _normalizeMapName(segment.line);
      final line = dataset?.lines.where((candidate) {
        final code = _normalizeMapName(candidate.code ?? '');
        final id = _normalizeMapName(candidate.id);
        return candidate.transportType == TransportType.metro &&
            (code == wantedLine ||
                id.endsWith(wantedLine) ||
                wantedLine.endsWith(code));
      }).firstOrNull;
      final orderedStops = line == null || dataset == null
          ? const <TransitStation>[]
          : line.stationIds
                .map(dataset.station)
                .whereType<TransitStation>()
                .toList(growable: false);
      final startIndex = _findJourneyStop(
        orderedStops,
        segment.fromCode,
        segment.fromName,
      );
      final endIndex = _findJourneyStop(
        orderedStops,
        segment.toCode,
        segment.toName,
      );

      if (startIndex >= 0 && endIndex >= 0) {
        final step = startIndex <= endIndex ? 1 : -1;
        for (var index = startIndex; index != endIndex + step; index += step) {
          final stop = orderedStops[index];
          if (stop.hasCoordinates && stop.lat.isFinite && stop.lng.isFinite) {
            _appendCoordinate(coordinates, [stop.lat, stop.lng]);
          }
        }
        segments.add(coordinates);
        continue;
      }

      final fromStation = dataset?.station(segment.fromCode ?? '');
      final toStation = dataset?.station(segment.toCode ?? '');
      if (fromStation != null &&
          toStation != null &&
          fromStation.hasCoordinates &&
          toStation.hasCoordinates) {
        segments.add([
          [fromStation.lat, fromStation.lng],
          [toStation.lat, toStation.lng],
        ]);
        continue;
      }

      segments.add(coordinates);
    }
    return segments;
  }

  int _findJourneyStop(List<TransitStation> stops, String? code, String name) {
    final normalizedName = _normalizeMapName(name);
    final normalizedCode = _normalizeMapName(
      code?.split('-').skip(1).join(' ') ?? '',
    );
    for (var index = 0; index < stops.length; index++) {
      final stop = stops[index];
      final english = _normalizeMapName(stop.nameEn);
      final arabic = _normalizeMapName(stop.nameAr);
      if ((code != null &&
              _normalizeMapName(stop.id) == _normalizeMapName(code)) ||
          _containsStationName(english, normalizedCode) ||
          _containsStationName(english, normalizedName) ||
          _containsStationName(arabic, normalizedName)) {
        return index;
      }
    }
    return -1;
  }

  bool _containsStationName(String station, String candidate) =>
      candidate.length >= 4 &&
      (station.contains(candidate) || candidate.contains(station));

  String _normalizeMapName(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');

  void _appendCoordinate(List<List<double>> target, List<double> point) {
    if (target.isEmpty ||
        (target.last[0] - point[0]).abs() > 0.00001 ||
        (target.last[1] - point[1]).abs() > 0.00001) {
      target.add(point);
    }
  }

  Future<BackendTrip?> _findNearestGtfsTrip(
    GtfsMetroStation station,
    List<GtfsMetroStation> gtfsStations,
  ) async => null;

  Future<void> _startSearchFromGtfsStation(GtfsMetroStation station) async {
    try {
      final dataset = await ref.read(mapReferenceDatasetProvider.future);
      final repository = JsonTransitRepository(dataset: dataset);
      final governorates = await repository.getGovernorates();
      final governorate = governorates
          .where((item) => item.id == 'cairo')
          .firstOrNull;
      if (governorate == null) {
        throw StateError('No Cairo governorate in local data');
      }
      final selectedStation = Station(
        id: station.id,
        name: LocalizedText({'ar': station.nameAr, 'en': station.nameEn}),
        governorateId: governorate.id,
        metroLines: [station.line],
        latitude: station.latitude,
        longitude: station.longitude,
        modes: const [TransitMode.metro],
        source: DataSource.openData,
      );
      if (!mounted) return;
      unawaited(
        context.push<void>(
          '/search',
          extra: PlaceSelection(
            governorate: governorate,
            station: selectedStation,
          ),
        ),
      );
    } on Exception catch (error, stackTrace) {
      debugPrint(
        'Opening search from a metro station failed: $error\n$stackTrace',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapOpenSearchFailure)),
      );
    }
  }

  Future<void> _openGtfsStation(GtfsMetroStation station) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${station.latitude},${station.longitude}',
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.mapOpenExternalMapsFailure)),
        );
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Opening station directions failed: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapOpenExternalMapsFailure)),
      );
    }
  }

  Widget _buildMapWithoutStations(
    BuildContext context, {
    required bool isOffline,
    Object? dataError,
    bool showNoStations = false,
    bool isLoading = false,
    bool isCancelled = false,
  }) {
    final l10n = context.l10n;
    final stationsUnavailable =
        dataError != null || showNoStations || isCancelled;
    final message = isLoading
        ? l10n.loading
        : isCancelled
        ? l10n.mapLoadCancelled
        : dataError != null
        ? l10n.mapLoadFailure
        : _mapStyleUnavailable && !showNoStations
        ? l10n.mapTilesError
        : l10n.mapNoStations;
    return Stack(
      children: [
        _mapFrame(
          RepaintBoundary(
            child: AppMap(
              key: ValueKey('map:$_mapRetryGeneration'),
              initialLatitude: 30.0444,
              initialLongitude: 31.2357,
              initialZoom: 12,
              languageCode: context.langCode,
              isOffline: isOffline,
              retryToken: _mapRetryGeneration,
              onTap: (latitude, longitude) =>
                  _onMapTap(LatLng(latitude, longitude)),
              onFallbackChanged: _onMapFallbackChanged,
              onError: _onMapError,
            ),
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.sm,
          start: AppSpacing.sm,
          end: AppSpacing.sm,
          child: BorderedCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.cardBody(
                      color: context.colors.onSurface,
                    ),
                  ),
                ),
                if (isLoading) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AppButton.secondary(
                    onPressed: _retryMapStations,
                    child: Text(l10n.retry),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton.secondary(
                    onPressed: _cancelMapStations,
                    child: Text(l10n.mapCancelLoading),
                  ),
                ] else if (stationsUnavailable || _mapStyleUnavailable)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.sm,
                    ),
                    child: AppButton.secondary(
                      onPressed: () {
                        if (_mapStyleUnavailable) _retryMap();
                        _retryMapStations();
                      },
                      child: Text(l10n.retry),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!widget.selectLocation)
          Positioned(
            bottom: 100,
            right: 16,
            child: AppButton.primary(
              onPressed: _startMeetingSelection,
              height: 48,
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              icon: Icons.swap_horiz,
              child: Text(l10n.mapMeetingPointButton),
            ),
          ),
      ],
    );
  }

  Widget _buildMap(
    BuildContext context,
    TransitDataset dataset, {
    required bool isOffline,
  }) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final journeySegments = _journeyCoordinates(widget.journey, dataset);
    final journeyPoints = journeySegments.expand((segment) => segment).toList();
    final journeyCenter = journeyPoints.isEmpty
        ? null
        : LatLng(
            journeyPoints.map((point) => point[0]).reduce((a, b) => a + b) /
                journeyPoints.length,
            journeyPoints.map((point) => point[1]).reduce((a, b) => a + b) /
                journeyPoints.length,
          );
    final userPosition = ref.watch(
      nearbyStationsProvider.select((state) => state.position),
    );
    final metroStations = metroTransitStationsOnly(dataset.stations);
    final otherSupportedStations = dataset.stations.where(
      (station) =>
          !station.types.contains(TransportType.metro) &&
          station.types.any(_supportedMapTypes.contains),
    );
    final stations = [...metroStations, ...otherSupportedStations];
    if (stations.isEmpty) {
      return _buildMapWithoutStations(
        context,
        isOffline: isOffline,
        showNoStations: true,
      );
    }
    const defaultRegion = 'EG|Egypt';
    final regions = [
      defaultRegion,
      for (final governorateId in _mapGovernorateOrder)
        'EG|${egyptGovernorates.singleWhere((item) => item.id == governorateId).name.of('en')}',
    ];
    final focusCandidate = stations
        .where(
          (station) =>
              station.id == widget.focusStationId && station.hasCoordinates,
        )
        .firstOrNull;
    final focusRegion = focusCandidate == null
        ? null
        : '${focusCandidate.country}|${focusCandidate.governorate}';
    final region = regions.contains(_region)
        ? _region!
        : focusRegion != null && regions.contains(focusRegion)
        ? focusRegion
        : regions.contains(defaultRegion)
        ? defaultRegion
        : regions.first;
    final parts = region.split('|');
    final country = parts.first;
    final stationCounts = <String, int>{
      for (final item in regions)
        item: stations
            .where(
              (station) =>
                  _matchesRegion(station, item) && _matchesFilter(station),
            )
            .length,
    };
    final regionStations = stations
        .where((station) => _matchesRegion(station, region))
        .toList();
    final visibleStations = regionStations.where(_matchesFilter).toList();
    final ratingState = ref.watch(stationRatingsProvider);
    final stationRatings =
        ratingState.asData?.value ?? const <String, StationRatingSummary>{};
    final badRatedStations = visibleStations
        .where(
          (station) =>
              station.hasCoordinates &&
              stationRatings[station.id]?.requiresAlert == true,
        )
        .toList();
    if (userPosition != null) {
      badRatedStations.sort(
        (first, second) =>
            NearestStationService.distanceMeters(
              userPosition.latitude,
              userPosition.longitude,
              first.lat,
              first.lng,
            ).compareTo(
              NearestStationService.distanceMeters(
                userPosition.latitude,
                userPosition.longitude,
                second.lat,
                second.lng,
              ),
            ),
      );
    }
    final alertStation = badRatedStations.firstOrNull;
    final List<TransitStation> betterRatedStations;
    if (alertStation == null) {
      betterRatedStations = const [];
    } else {
      final alertId = alertStation.id;
      final alertLat = alertStation.lat;
      final alertLng = alertStation.lng;
      betterRatedStations =
          visibleStations.where((station) {
            if (!station.hasCoordinates ||
                station.id == alertId ||
                stationRatings[station.id]?.status != 'good') {
              return false;
            }
            return NearestStationService.distanceMeters(
                  alertLat,
                  alertLng,
                  station.lat,
                  station.lng,
                ) <=
                AppConfig.feedbackAlertMaximumDiameterMeters;
          }).toList()..sort(
            (first, second) =>
                NearestStationService.distanceMeters(
                  alertLat,
                  alertLng,
                  first.lat,
                  first.lng,
                ).compareTo(
                  NearestStationService.distanceMeters(
                    alertLat,
                    alertLng,
                    second.lat,
                    second.lng,
                  ),
                ),
          );
    }
    final betterRatedStation = betterRatedStations.firstOrNull;
    final cityLineRoutes = dataset.lines
        .where(
          (line) =>
              _supportedMapTypes.contains(line.transportType) &&
              line.country == country &&
              (region == 'EG|Egypt' ||
                  line.stationIds.any(
                    (stationId) => regionStations.any(
                      (station) => station.id == stationId,
                    ),
                  )) &&
              line.shape != null,
        )
        .toList();
    final visibleLines = cityLineRoutes
        .where(
          (line) =>
              _selectedFilter == _MapTypeFilter.all ||
              line.transportType == _selectedFilter.transportType,
        )
        .toList();
    final focusedStation = regionStations
        .where((station) => station.id == widget.focusStationId)
        .firstOrNull;
    final center =
        journeyCenter ??
        (focusedStation == null
            ? _regionCenter(region, regionStations)
            : LatLng(focusedStation.lat, focusedStation.lng));
    final mapWidget = _mapFrame(
      RepaintBoundary(
        child: AppMap(
          key: ValueKey('map:$_mapRetryGeneration'),
          initialLatitude: journeyCenter != null
              ? journeyCenter.latitude
              : widget.meetingPoint == null
              ? center.latitude
              : (widget.meetingPoint!.firstLocation.latitude +
                        widget.meetingPoint!.secondLocation.latitude) /
                    2,
          initialLongitude: journeyCenter != null
              ? journeyCenter.longitude
              : widget.meetingPoint == null
              ? center.longitude
              : (widget.meetingPoint!.firstLocation.longitude +
                        widget.meetingPoint!.secondLocation.longitude) /
                    2,
          initialZoom: widget.journey != null
              ? 11
              : widget.meetingPoint != null
              ? 12
              : focusedStation == null
              ? region == defaultRegion
                    ? 5
                    : 12
              : 15,
          languageCode: context.langCode,
          isOffline: isOffline,
          retryToken: _mapRetryGeneration,
          stations: [
            for (final station in visibleStations)
              if (station.hasCoordinates)
                AppMapStation(
                  id: station.id,
                  nameArabic: station.types.contains(TransportType.metro)
                      ? metroStationDisplayName(context, station.nameAr)
                      : stationDisplayName(context, station.nameAr),
                  nameLatin: stationDisplayName(
                    context,
                    station.nameAr,
                    fallbackName: station.nameEn,
                  ),
                  latitude: station.lat,
                  longitude: station.lng,
                  mode: _mapModeKey(
                    station.types.firstWhere(_supportedMapTypes.contains),
                  ),
                  crowdStatus: stationRatings[station.id]?.status,
                  approximate: station.approx,
                ),
            if (userPosition != null)
              AppMapStation(
                id: 'user-location',
                nameArabic: '',
                nameLatin: '',
                latitude: userPosition.latitude,
                longitude: userPosition.longitude,
                mode: 'user',
              ),
            if (widget.meetingPoint case final meetingPoint?) ...[
              AppMapStation(
                id: 'meeting-first',
                nameArabic: l10n.meetingPointMapFirst,
                nameLatin: l10n.meetingPointMapFirst,
                latitude: meetingPoint.firstLocation.latitude,
                longitude: meetingPoint.firstLocation.longitude,
                mode: 'meeting',
              ),
              AppMapStation(
                id: 'meeting-second',
                nameArabic: l10n.meetingPointMapSecond,
                nameLatin: l10n.meetingPointMapSecond,
                latitude: meetingPoint.secondLocation.latitude,
                longitude: meetingPoint.secondLocation.longitude,
                mode: 'meeting',
              ),
              AppMapStation(
                id: 'meeting-station',
                nameArabic: metroStationDisplayName(
                  context,
                  meetingPoint.suggestion.station.name.of(context.langCode),
                  fallbackName: meetingPoint.suggestion.station.name.of('en'),
                ),
                nameLatin: meetingPoint.suggestion.station.name.of(
                  context.langCode,
                ),
                latitude: meetingPoint.suggestion.station.latitude,
                longitude: meetingPoint.suggestion.station.longitude,
                mode: 'meeting',
              ),
            ],
            if (_firstMeetingLocation case final firstLocation?)
              AppMapStation(
                id: 'selected-point-a',
                nameArabic: l10n.meetingPointMapFirst,
                nameLatin: l10n.meetingPointMapFirst,
                latitude: firstLocation.latitude,
                longitude: firstLocation.longitude,
                mode: 'meeting',
              ),
            if (_secondMeetingLocation case final secondLocation?)
              AppMapStation(
                id: 'selected-point-b',
                nameArabic: l10n.meetingPointMapSecond,
                nameLatin: l10n.meetingPointMapSecond,
                latitude: secondLocation.latitude,
                longitude: secondLocation.longitude,
                mode: 'meeting',
              ),
          ],
          routes: [
            for (final segment in journeySegments)
              if (segment.length > 1)
                AppMapRoute(coordinates: segment, mode: 'journey'),
            for (final line in visibleLines)
              AppMapRoute(
                coordinates: line.shape!,
                mode: _mapModeKey(line.transportType),
              ),
            if (_firstMeetingLocation case final firstLocation?)
              if (_secondMeetingLocation case final secondLocation?)
                AppMapRoute(
                  coordinates: [
                    [firstLocation.latitude, firstLocation.longitude],
                    [secondLocation.latitude, secondLocation.longitude],
                  ],
                  mode: 'meeting',
                ),
          ],
          onTap: (latitude, longitude) =>
              _onMapTap(LatLng(latitude, longitude)),
          onFallbackChanged: _onMapFallbackChanged,
          onError: _onMapError,
        ),
      ),
    );

    if (_mapFullScreen) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: mapWidget),
          PositionedDirectional(
            top: 16,
            start: 16,
            child: _MapControls(
              onZoomIn: () => AppMapControllerStore.instance.zoomBy(1),
              onZoomOut: () => AppMapControllerStore.instance.zoomBy(-1),
              onMyLocation: _centerOnUserLocation,
              onFullscreen: () => setState(() => _mapFullScreen = false),
              isFullScreen: true,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        if (widget.selectLocation)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.manualLocationHint,
              style: context.text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  l10n.mapRegion,
                  style: context.text.titleSmall?.copyWith(
                    color: isDark
                        ? AppColors.textOnScaffoldDark
                        : AppColors.textOnScaffoldLight,
                  ),
                ),
              ),
              InkWell(
                onTap: () => unawaited(
                  _showRegionPicker(
                    regions: regions
                        .where((item) => item != defaultRegion)
                        .toList(growable: false),
                    stationCounts: stationCounts,
                    selectedRegion: region,
                    stations: stations,
                  ),
                ),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.card,
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.fieldBorder,
                      width: isDark ? 1 : 1.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_regionDisplayName(context, region)} · '
                          '${l10n.mapStationCount(stationCounts[region] ?? 0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.listRowSubtitle(
                            color: isDark
                                ? AppColors.textOnScaffoldDark
                                : AppColors.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.expand_more,
                        color: isDark
                            ? AppColors.textOnScaffoldDark
                            : AppColors.text,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.mapModes,
              style: context.text.titleSmall?.copyWith(
                color: isDark
                    ? AppColors.textOnScaffoldDark
                    : AppColors.textOnScaffoldLight,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8,
              children: [
                for (final filter in _MapTypeFilter.values)
                  _MapModeChip(
                    key: ValueKey('map-filter-${filter.name}'),
                    label: filter.label(l10n),
                    icon: filter.icon,
                    color: filter.color,
                    selected: _selectedFilter == filter,
                    onTap: () => setState(() => _selectedFilter = filter),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final infoStyle = AppTextStyles.caption(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.bodyOnScaffoldDark
                    : context.colors.onSurfaceVariant,
              );
              return Wrap(
                children: [
                  SizedBox(
                    width: constraints.maxWidth,
                    child: Text(
                      '${l10n.mapStationCount(visibleStations.length)}'
                      '${visibleLines.isEmpty ? '' : ' · ${l10n.mapLineCount(visibleLines.length)}'}',
                      style: infoStyle,
                      softWrap: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (visibleStations.isNotEmpty &&
            (_selectedFilter == _MapTypeFilter.monorail ||
                _selectedFilter == _MapTypeFilter.brt))
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.mapPartialStationsNotice(visibleStations.length),
                style: context.text.bodySmall,
              ),
            ),
          ),
        if (visibleLines.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final line in visibleLines)
                  Consumer(
                    builder: (context, ref, _) {
                      final isFavorite = ref
                          .watch(favoritesProvider)
                          .lineIds
                          .contains(line.id);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          chipAnimationStyle:
                              MotionTokens.noAnimationChipStyle,
                          avatar: MotionIconSwitcher(
                            icon: isFavorite ? Icons.star : Icons.star_border,
                            state: isFavorite,
                            size: 18,
                          ),
                          label: Text(line.name(context.langCode)),
                          onPressed: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleLine(line.id),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        if (!widget.selectLocation)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _MapStationCard(
                maxHeight: _mapStationCardExpanded ? 200 : 60,
                expanded: _mapStationCardExpanded,
                onToggle: () => setState(
                  () => _mapStationCardExpanded = !_mapStationCardExpanded,
                ),
              ),
            ),
          ),
        if (_firstMeetingLocation case final firstLocation?)
          if (_secondMeetingLocation case final secondLocation?)
            _MapComparisonCard(
              firstLocation: firstLocation,
              secondLocation: secondLocation,
              distanceLabel: _distanceLabel,
              walkingSpeedKmh: ref.watch(settingsProvider).walkingSpeedKmh,
            ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, _) {
              return Stack(
                children: [
                  Positioned.fill(child: mapWidget),
                  if (isOffline ||
                      _mapStyleUnavailable ||
                      visibleStations.isEmpty)
                    PositionedDirectional(
                      top: AppSpacing.sm,
                      start: AppSpacing.sm,
                      end: AppSpacing.sm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOffline || _mapStyleUnavailable)
                            BorderedCard(
                              padding: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.layers_outlined,
                                      color: context.colors.onSurface,
                                      size: 18,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        isOffline
                                            ? l10n.mapOfflineNotice
                                            : l10n.mapTilesError,
                                        maxLines: 2,
                                        style: context.text.bodySmall,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    AppButton.secondary(
                                      onPressed: _retryMap,
                                      child: Text(l10n.mapReload),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (visibleStations.isEmpty) ...[
                            if (isOffline || _mapStyleUnavailable)
                              const SizedBox(height: AppSpacing.xs),
                            BorderedCard(
                              padding: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                child: Text(
                                  l10n.mapNoStationsForType(
                                    _selectedFilter.label(l10n),
                                    _regionDisplayName(context, region),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (alertStation != null)
                    PositionedDirectional(
                      top:
                          isOffline ||
                              _mapStyleUnavailable ||
                              visibleStations.isEmpty
                          ? 112
                          : AppSpacing.sm,
                      start: AppSpacing.sm,
                      end: AppSpacing.sm,
                      child: BorderedCard(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        borderColor: const Color(0xFFD32F2F),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFD32F2F),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.crowdStationAlert(
                                      stationDisplayName(
                                        context,
                                        alertStation.nameAr,
                                      ),
                                    ),
                                    style: context.text.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    betterRatedStation == null
                                        ? l10n.crowdNoBetterStation
                                        : l10n.crowdBetterStation(
                                            stationDisplayName(
                                              context,
                                              betterRatedStation.nameAr,
                                            ),
                                            NearestStationService.distanceMeters(
                                              alertStation.lat,
                                              alertStation.lng,
                                              betterRatedStation.lat,
                                              betterRatedStation.lng,
                                            ).round().toString(),
                                          ),
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!widget.selectLocation)
                    PositionedDirectional(
                      bottom: 16,
                      end: 16,
                      child: AppButton.primary(
                        onPressed: _startMeetingSelection,
                        height: 48,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(24),
                        ),
                        icon: Icons.swap_horiz,
                        child: Text(
                          l10n.mapMeetingPointButton,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    bottom: 16,
                    start: 16,
                    child: _MapControls(
                      onZoomIn: () => AppMapControllerStore.instance.zoomBy(1),
                      onZoomOut: () =>
                          AppMapControllerStore.instance.zoomBy(-1),
                      onMyLocation: _centerOnUserLocation,
                      onFullscreen: () => setState(() => _mapFullScreen = true),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(
          height: 56,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 16),
                child: Text(
                  l10n.mapLegend,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    spacing: 16,
                    children: [
                      for (final filter in _MapTypeFilter.values.skip(1))
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: filter.color,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox(width: 10, height: 10),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              filter.label(l10n),
                              style: context.text.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.textOnScaffoldDark
                                    : AppColors.textOnScaffoldLight,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isOffline
                    ? context.l10n.mapOfflineRoadNotice
                    : l10n.mapAutoCacheDescription,
                style: context.text.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textOnScaffoldDark
                      : AppColors.textOnScaffoldLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapStationCard extends StatelessWidget {
  const _MapStationCard({
    required this.onToggle,
    required this.maxHeight,
    required this.expanded,
  });

  final VoidCallback onToggle;
  final double maxHeight;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const ValueKey<String>('map-station-card-frame'),
      child: BorderedCard(
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        borderWidth: 1,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.74,
            minHeight: expanded ? 0 : 60,
            maxHeight: expanded ? maxHeight : 60,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.mapStationPromptTitle,
                        style: AppTextStyles.cardTitle(
                          color: context.colors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onToggle,
                      icon: Icon(
                        expanded ? Icons.expand_more : Icons.expand_less,
                      ),
                    ),
                  ],
                ),
                Text(
                  l10n.mapStationPromptSubtitle,
                  style: AppTextStyles.listRowSubtitle(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dot(context.colors.primary),
                    const SizedBox(width: 12),
                    _dot(context.colors.primary),
                    const SizedBox(width: 12),
                    _dot(
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : AppColors.textOnCard,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: context.colors.onSurface),
                const SizedBox(height: 12),
                Text(
                  l10n.crowdRatingLegend,
                  style: AppTextStyles.caption(color: context.colors.onSurface),
                ),
                _legendItem(context, const Color(0xFF2E7D32), l10n.crowdGood),
                _legendItem(
                  context,
                  const Color(0xFFFBC02D),
                  l10n.crowdModerate,
                ),
                _legendItem(context, const Color(0xFFD32F2F), l10n.crowdBad),
                const SizedBox(height: 8),
                Divider(height: 1, color: context.colors.onSurface),
                const SizedBox(height: 8),
                _legendItem(
                  context,
                  context.colors.primary,
                  l10n.mapSourceOfficial,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: const SizedBox(width: 8, height: 8),
  );

  Widget _legendItem(BuildContext context, Color color, String label) => Row(
    children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          label,
          style: AppTextStyles.caption(color: context.colors.onSurface),
          maxLines: 2,
          softWrap: true,
        ),
      ),
    ],
  );
}

class _MapModeChip extends StatelessWidget {
  const _MapModeChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FilterChip(
      chipAnimationStyle: MotionTokens.noAnimationChipStyle,
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      avatar: Icon(
        selected ? Icons.check : icon,
        size: 18,
        color: isDark ? Colors.white : color,
      ),
      label: Text(label, maxLines: 1),
      backgroundColor: context.colors.surface,
      selectedColor: color.withValues(alpha: 0.14),
      side: BorderSide(color: selected ? color : context.colors.outlineVariant),
    );
  }
}

String _mapModeKey(TransportType type) => switch (type) {
  TransportType.metro => 'metro',
  TransportType.train => 'train',
  TransportType.monorail => 'monorail',
  TransportType.electricTrain => 'electric_train',
  TransportType.lrt => 'electric_train',
  TransportType.brt => 'brt',
  TransportType.cta => 'bus',
  TransportType.tram => 'tram',
  TransportType.bus => 'bus',
  TransportType.ferry => 'ferry',
};

class _MapComparisonCard extends StatelessWidget {
  const _MapComparisonCard({
    required this.firstLocation,
    required this.secondLocation,
    required this.distanceLabel,
    required this.walkingSpeedKmh,
  });

  final LatLng firstLocation;
  final LatLng secondLocation;
  final String Function(double meters, AppLocalizations l10n) distanceLabel;
  final double walkingSpeedKmh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final distanceMeters = NearestStationService.distanceMeters(
      firstLocation.latitude,
      firstLocation.longitude,
      secondLocation.latitude,
      secondLocation.longitude,
    );
    final safeWalkingSpeed = walkingSpeedKmh > 0 ? walkingSpeedKmh : 5.0;
    final walkingMinutes = (distanceMeters / 1000 / safeWalkingSpeed * 60)
        .ceil();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: BorderedCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Text(l10n.mapCompareDistance(distanceLabel(distanceMeters, l10n))),
            Text(l10n.mapCompareWalkingTime(walkingMinutes)),
            Text(l10n.mapComparePrice(l10n.priceNotAvailable)),
          ],
        ),
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  const _MapControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onMyLocation,
    required this.onFullscreen,
    this.isFullScreen = false,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onMyLocation;
  final VoidCallback onFullscreen;
  final bool isFullScreen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: context.colors.surface,
      elevation: 3,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MapControlButton(
            tooltip: l10n.mapZoomIn,
            icon: Icons.add,
            onPressed: onZoomIn,
          ),
          _MapControlButton(
            tooltip: l10n.mapZoomOut,
            icon: Icons.remove,
            onPressed: onZoomOut,
          ),
          _MapControlButton(
            tooltip: l10n.nearestStationButton,
            icon: Icons.my_location,
            onPressed: onMyLocation,
          ),
          _MapControlButton(
            tooltip: isFullScreen ? l10n.mapExitFullscreen : l10n.mapFullscreen,
            icon: isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
            onPressed: onFullscreen,
          ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    onPressed: onPressed,
    icon: Icon(icon, color: context.colors.onSurface),
  );
}
