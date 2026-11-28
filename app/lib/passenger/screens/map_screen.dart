import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/motion/motion_icon_switcher.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/network.dart';
import '../../core/data/egypt_governorates.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/meeting_point_service.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/theme/app_button.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';
import '../widgets/place_picker_sheet.dart';

enum _MapTypeFilter { all, metro, train, monorail, electricTrain, brt, tram }

const _supportedMapTypes = {
  TransportType.metro,
  TransportType.train,
  TransportType.monorail,
  TransportType.electricTrain,
  TransportType.brt,
  TransportType.tram,
};

extension on _MapTypeFilter {
  TransportType? get transportType => switch (this) {
    _MapTypeFilter.all => null,
    _MapTypeFilter.metro => TransportType.metro,
    _MapTypeFilter.train => TransportType.train,
    _MapTypeFilter.monorail => TransportType.monorail,
    _MapTypeFilter.electricTrain => TransportType.electricTrain,
    _MapTypeFilter.brt => TransportType.brt,
    _MapTypeFilter.tram => TransportType.tram,
  };

  String label(AppLocalizations l10n) => switch (this) {
    _MapTypeFilter.all => l10n.modeAll,
    _MapTypeFilter.metro => l10n.mapFilterMetro,
    _MapTypeFilter.train => l10n.mapFilterTrain,
    _MapTypeFilter.monorail => l10n.mapFilterMonorail,
    _MapTypeFilter.electricTrain => l10n.mapFilterElectricTrain,
    _MapTypeFilter.brt => l10n.mapFilterBrt,
    _MapTypeFilter.tram => l10n.mapFilterTram,
  };

  IconData get icon => switch (this) {
    _MapTypeFilter.all => Icons.select_all,
    _MapTypeFilter.metro => Icons.directions_subway,
    _MapTypeFilter.train => Icons.train_outlined,
    _MapTypeFilter.monorail => Icons.directions_railway,
    _MapTypeFilter.electricTrain => Icons.electric_bolt_outlined,
    _MapTypeFilter.brt => Icons.directions_bus_outlined,
    _MapTypeFilter.tram => Icons.tram,
  };

  Color get color => switch (this) {
    _MapTypeFilter.all => AppColors.primary,
    _MapTypeFilter.metro => const Color(0xFFE53935),
    _MapTypeFilter.train => AppColors.primary,
    _MapTypeFilter.monorail => const Color(0xFF7E57C2),
    _MapTypeFilter.electricTrain => const Color(0xFF2E7D32),
    _MapTypeFilter.brt => const Color(0xFF1976D2),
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
  });

  final bool selectLocation;
  final String? focusStationId;
  final MeetingPointMapData? meetingPoint;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String? _region;
  int _mapRetryGeneration = 0;
  bool _mapStyleUnavailable = false;
  bool _mapStationCardExpanded = false;
  bool _mapFullScreen = false;
  bool _meetingSelectionActive = false;
  LatLng? _firstMeetingLocation;
  LatLng? _secondMeetingLocation;
  final MeetingPointService _meetingPointService = const MeetingPointService();
  _MapTypeFilter _selectedFilter = _MapTypeFilter.all;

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
    if (context.langCode != 'ar') return city;
    return egyptGovernorates
            .where(
              (governorate) => governorate.name.values.values.any(
                (name) => name.toLowerCase() == city.toLowerCase(),
              ),
            )
            .firstOrNull
            ?.name
            .of('ar') ??
        city;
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
        SnackBar(content: Text(context.l10n.safeTripLocationUnavailable)),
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
    if (region == 'EG|Maghagha') {
      return station.country == 'EG' &&
          (station.nameEn.toLowerCase().contains('maghagha') ||
              (station.lat - 28.65).abs() < 0.04 &&
                  (station.lng - 30.84).abs() < 0.04);
    }
    final parts = region.split('|');
    return station.country == parts.first &&
        station.city == parts.skip(1).join('|');
  }

  LatLng _regionCenter(String region, List<TransitStation> stations) {
    if (region == 'EG|Egypt') return const LatLng(26.82, 30.80);
    final city = region.split('|').skip(1).join('|').toLowerCase();
    if (city == 'cairo') return const LatLng(30.04, 31.23);
    if (city == 'alexandria') return const LatLng(31.20, 29.92);
    if (city == 'maghagha') return const LatLng(28.65, 30.84);
    final cityStations = stations
        .where((station) => _matchesRegion(station, region))
        .toList(growable: false);
    if (cityStations.isEmpty) return const LatLng(26.82, 30.80);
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

  Future<void> _onMapTap(LatLng point) async {
    if (widget.selectLocation) {
      context.pop(point);
      return;
    }
    if (!_meetingSelectionActive) return;
    final first = _firstMeetingLocation;
    if (first == null) {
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
    late final List<MeetingPointSuggestion> suggestions;
    try {
      final stations = await ref.read(localNearbyStationsProvider.future);
      final selectedType = _selectedFilter.transportType;
      final candidates = stations.where(
        (station) => station.modes.any(
          (mode) => selectedType == null
              ? _supportedMapTypes.any((type) => type.name == mode.name)
              : mode.name == selectedType.name,
        ),
      );
      suggestions = _meetingPointService.findSuggestions(
        stations: candidates,
        firstLocation: first,
        secondLocation: point,
        walkingSpeedKmh: ref.read(settingsProvider).walkingSpeedKmh,
        departureTime: DateTime.now(),
        limit: 1,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Finding a meeting station failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _firstMeetingLocation = null;
        _secondMeetingLocation = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapMeetingPointError)),
      );
      return;
    }
    if (!mounted) return;
    if (suggestions.isEmpty) {
      setState(() {
        _firstMeetingLocation = null;
        _secondMeetingLocation = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.meetingPointNoStations)),
      );
      return;
    }
    final suggestion = suggestions.first;
    final firstDistance = NearestStationService.distanceMeters(
      first.latitude,
      first.longitude,
      suggestion.station.latitude,
      suggestion.station.longitude,
    );
    final secondDistance = NearestStationService.distanceMeters(
      point.latitude,
      point.longitude,
      suggestion.station.latitude,
      suggestion.station.longitude,
    );
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                stationDisplayName(
                  sheetContext,
                  suggestion.station.name.of(context.langCode),
                ),
                style: AppTextStyles.cardTitle(color: context.colors.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                '${sheetContext.l10n.mapMeetingPointDistanceFirst(_distanceLabel(firstDistance, sheetContext.l10n))}\n'
                '${sheetContext.l10n.mapMeetingPointDistanceSecond(_distanceLabel(secondDistance, sheetContext.l10n))}',
                style: AppTextStyles.listRowSubtitle(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(_startTripFromMeeting(suggestion.station));
                  },
                  child: Text(sheetContext.l10n.mapStartTrip),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _firstMeetingLocation = null;
        _secondMeetingLocation = null;
      });
    }
  }

  Future<void> _startTripFromMeeting(Station station) async {
    final governorates = await ref.read(governoratesProvider.future);
    final governorate = governorates
        .where((item) => item.id == station.governorateId)
        .firstOrNull;
    if (!mounted) return;
    if (governorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.stationRegionUnavailable)),
      );
      return;
    }
    unawaited(
      context.push(
        '/search',
        extra: PlaceSelection(governorate: governorate, station: station),
      ),
    );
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
              title: Text(l10n.mapTitle),
              actions: [
                IconButton(
                  tooltip: l10n.nearestStationButton,
                  onPressed: () => unawaited(context.push('/nearby')),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).cardColor,
                    foregroundColor: context.colors.onSurface,
                  ),
                  icon: const Icon(Icons.near_me_outlined),
                ),
              ],
            ),
      body: SafeArea(
        top: false,
        child: ref
            .watch(localTransitDatasetProvider)
            .when(
              data: (dataset) =>
                  _buildMap(context, dataset, isOffline: isOffline),
              loading: () =>
                  _buildMapWithoutStations(context, isOffline: isOffline),
              error: (error, stackTrace) => _buildMapWithoutStations(
                context,
                isOffline: isOffline,
                dataError: error,
              ),
            ),
      ),
    );
  }

  Widget _buildMapWithoutStations(
    BuildContext context, {
    required bool isOffline,
    Object? dataError,
  }) {
    final l10n = context.l10n;
    return Stack(
      children: [
        _mapFrame(
          RepaintBoundary(
            child: AppMap(
              key: ValueKey('map:$_mapRetryGeneration'),
              initialLatitude: 28.65,
              initialLongitude: 30.84,
              initialZoom: 13,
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
                  child: dataError == null
                      ? Text(
                          _mapStyleUnavailable
                              ? l10n.mapTilesError
                              : l10n.loading,
                          style: AppTextStyles.cardBody(
                            color: context.colors.onSurface,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.mapNoStations,
                              style: AppTextStyles.cardBody(
                                color: context.colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dataError.toString(),
                              style: AppTextStyles.caption(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                ),
                if (dataError != null || _mapStyleUnavailable)
                  const SizedBox(width: 12),
                if (dataError != null || _mapStyleUnavailable)
                  AppButton.secondary(
                    onPressed: _mapStyleUnavailable
                        ? _retryMap
                        : () => ref.invalidate(localTransitDatasetProvider),
                    child: Text(l10n.retry),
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
    final userPosition = ref.watch(
      nearbyStationsProvider.select((state) => state.position),
    );
    final stations = dataset.stations
        .where((station) => station.types.any(_supportedMapTypes.contains))
        .toList(growable: false);
    if (stations.isEmpty) {
      return _buildMapWithoutStations(
        context,
        isOffline: isOffline,
        dataError: StateError(l10n.mapNoStations),
      );
    }
    final regionSet =
        stations.map((station) => '${station.country}|${station.city}').toSet()
          ..add('EG|Egypt');
    if (stations.any(
      (station) =>
          station.nameEn.toLowerCase().contains('maghag') ||
          (station.lat - 28.65).abs() < 0.04 &&
              (station.lng - 30.84).abs() < 0.04,
    )) {
      regionSet.add('EG|Maghagha');
    }
    final regions = regionSet.toList()..sort();
    if (regions.isEmpty) {
      return _buildMapWithoutStations(
        context,
        isOffline: isOffline,
        dataError: StateError(l10n.mapNoStations),
      );
    }
    const defaultRegion = 'EG|Egypt';
    final focusCandidate = dataset.stations
        .where((station) => station.id == widget.focusStationId)
        .firstOrNull;
    final focusRegion = focusCandidate == null
        ? null
        : '${focusCandidate.country}|${focusCandidate.city}';
    final region = regions.contains(_region)
        ? _region!
        : focusRegion != null && regions.contains(focusRegion)
        ? focusRegion
        : defaultRegion;
    final parts = region.split('|');
    final country = parts.first;
    final city = parts.skip(1).join('|');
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
    final cityLineRoutes = dataset.lines
        .where(
          (line) =>
              line.country == country &&
              (region == 'EG|Egypt' || line.city == city) &&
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
    final center = focusedStation == null
        ? _regionCenter(region, regionStations)
        : LatLng(focusedStation.lat, focusedStation.lng);
    final mapWidget = _mapFrame(
      RepaintBoundary(
        child: AppMap(
          key: ValueKey('map:$_mapRetryGeneration'),
          initialLatitude: widget.meetingPoint == null
              ? center.latitude
              : (widget.meetingPoint!.firstLocation.latitude +
                        widget.meetingPoint!.secondLocation.latitude) /
                    2,
          initialLongitude: widget.meetingPoint == null
              ? center.longitude
              : (widget.meetingPoint!.firstLocation.longitude +
                        widget.meetingPoint!.secondLocation.longitude) /
                    2,
          initialZoom: widget.meetingPoint != null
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
              AppMapStation(
                id: station.id,
                nameArabic: station.nameAr,
                nameLatin: station.nameEn,
                latitude: station.lat,
                longitude: station.lng,
                mode: _mapModeKey(
                  station.types.firstOrNull ?? TransportType.train,
                ),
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
                nameLatin: 'Point A',
                latitude: meetingPoint.firstLocation.latitude,
                longitude: meetingPoint.firstLocation.longitude,
                mode: 'meeting',
              ),
              AppMapStation(
                id: 'meeting-second',
                nameArabic: l10n.meetingPointMapSecond,
                nameLatin: 'Point B',
                latitude: meetingPoint.secondLocation.latitude,
                longitude: meetingPoint.secondLocation.longitude,
                mode: 'meeting',
              ),
              AppMapStation(
                id: 'meeting-station',
                nameArabic: meetingPoint.suggestion.station.name.of('ar'),
                nameLatin: meetingPoint.suggestion.station.name.of('en'),
                latitude: meetingPoint.suggestion.station.latitude,
                longitude: meetingPoint.suggestion.station.longitude,
                mode: 'meeting',
              ),
            ],
            if (_firstMeetingLocation case final firstLocation?)
              AppMapStation(
                id: 'selected-point-a',
                nameArabic: l10n.meetingPointMapFirst,
                nameLatin: 'Point A',
                latitude: firstLocation.latitude,
                longitude: firstLocation.longitude,
                mode: 'meeting',
              ),
            if (_secondMeetingLocation case final secondLocation?)
              AppMapStation(
                id: 'selected-point-b',
                nameArabic: l10n.meetingPointMapSecond,
                nameLatin: 'Point B',
                latitude: secondLocation.latitude,
                longitude: secondLocation.longitude,
                mode: 'meeting',
              ),
          ],
          routes: [
            for (final line in visibleLines)
              AppMapRoute(
                coordinates: line.shape!,
                mode: _mapModeKey(line.transportType),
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
                    regions: regions,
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
        if ((_selectedFilter == _MapTypeFilter.monorail ||
                _selectedFilter == _MapTypeFilter.brt) &&
            visibleStations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.mapPartialStationsNotice(visibleStations.length),
                style: AppTextStyles.caption(
                  color: context.colors.onSurfaceVariant,
                ),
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
                  SizedBox(
                    width: constraints.maxWidth,
                    child: Text(
                      l10n.mapOsmAttribution,
                      style: infoStyle,
                      softWrap: true,
                    ),
                  ),
                ],
              );
            },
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
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showStationCard =
                  !widget.selectLocation && constraints.maxHeight >= 180;
              final expandedCardBottom = constraints.maxHeight >= 400
                  ? 170.0
                  : 16.0;
              final stationCardMaxHeight =
                  (constraints.maxHeight - expandedCardBottom - 60)
                      .clamp(0.0, 280.0)
                      .toDouble();
              final meetingButtonBottom = _mapStationCardExpanded
                  ? expandedCardBottom + stationCardMaxHeight + 12
                  : 100.0;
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
                  if (showStationCard)
                    PositionedDirectional(
                      bottom: _mapStationCardExpanded ? expandedCardBottom : 16,
                      start: 16,
                      end: 16,
                      child: _MapStationCard(
                        maxHeight: stationCardMaxHeight,
                        expanded: _mapStationCardExpanded,
                        onToggle: () => setState(
                          () => _mapStationCardExpanded =
                              !_mapStationCardExpanded,
                        ),
                      ),
                    ),
                  if (!widget.selectLocation)
                    Positioned(
                      bottom: meetingButtonBottom,
                      right: 16,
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
                    bottom: widget.selectLocation ? 16 : 88,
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
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: BorderedCard(
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        borderColor: Colors.white,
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
                _legendItem(
                  context,
                  _sourceColor(context, DataSource.official),
                  _sourceLabel(l10n, DataSource.official),
                ),
                _legendItem(
                  context,
                  _sourceColor(context, DataSource.osm),
                  _sourceLabel(l10n, DataSource.osm),
                ),
                _legendItem(
                  context,
                  _sourceColor(context, DataSource.openData),
                  _sourceLabel(l10n, DataSource.openData),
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
  TransportType.brt => 'brt',
  TransportType.tram => 'tram',
  TransportType.bus => 'bus',
  TransportType.microbus => 'microbus',
  TransportType.ferry => 'ferry',
};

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

String _sourceLabel(AppLocalizations l10n, DataSource source) =>
    switch (source) {
      DataSource.official => l10n.mapSourceOfficial,
      DataSource.openData => l10n.mapSourceOpenData,
      DataSource.osm => l10n.mapSourceOsm,
    };

Color _sourceColor(BuildContext context, DataSource source) => switch (source) {
  DataSource.official => context.colors.primary,
  DataSource.openData => context.colors.primary,
  DataSource.osm => context.colors.primary,
};
