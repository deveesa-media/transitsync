import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/app_config.dart';
import '../../core/models/enums.dart';
import '../../core/models/network.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/location_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/location_service.dart';
import '../../core/services/meeting_point_service.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/services/trip_safety_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MeetingPointScreen extends ConsumerStatefulWidget {
  const MeetingPointScreen({super.key});

  @override
  ConsumerState<MeetingPointScreen> createState() => _MeetingPointScreenState();
}

class _MeetingPointScreenState extends ConsumerState<MeetingPointScreen> {
  final _service = const MeetingPointService();
  final _codeController = TextEditingController();
  final _whatsApp = const WhatsAppMessageLauncher();
  final _nearestStationService = NearestStationService();
  LatLng? _firstLocation;
  LatLng? _secondLocation;
  String? _selectedStationId;
  LocationIssue? _locationIssue;
  bool _loadingLocation = true;
  DateTime _departureTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_useCurrentLocation());
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _selectOnMap({required bool first}) async {
    final location = await context.push<LatLng>('/map?pick=true');
    if (!mounted || location == null) return;
    setState(() {
      if (first) {
        _firstLocation = location;
      } else {
        _secondLocation = location;
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationIssue = null;
    });
    try {
      final location = await ref
          .read(locationServiceProvider)
          .currentLocation();
      if (!mounted) return;
      setState(() {
        _firstLocation = location;
        _selectedStationId = null;
        _locationIssue = null;
      });
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      setState(() => _locationIssue = error.issue);
      final l10n = context.l10n;
      final message = switch (error.issue) {
        LocationIssue.permissionDenied => l10n.locationDenied,
        LocationIssue.serviceDisabled => l10n.locationServicesDisabled,
        LocationIssue.positionUnavailable => l10n.locationPositionUnavailable,
      };
      _showMessage(message);
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _openLocationSettings() async {
    try {
      final opened = _locationIssue == LocationIssue.serviceDisabled
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
      if (!opened && mounted) {
        _showMessage(context.l10n.locationDenied);
      }
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Opening location settings failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.locationDenied);
    }
  }

  List<Station> _meetingPointStations(List<Station> stations) {
    const aliases = [
      ['maghagha', 'maghagheh', 'مغاغة'],
      ['ishnin', 'إشنين', 'اشنين'],
      ['aba al waqf', 'ابا الوقف', 'أبا الوقف'],
    ];
    final result = <Station>[];
    for (final names in aliases) {
      final station = stations.where((candidate) {
        final searchable =
            '${candidate.id} ${candidate.name.values.values.join(' ')}'
                .toLowerCase();
        return names.any((name) => searchable.contains(name.toLowerCase()));
      }).firstOrNull;
      if (station != null && !result.any((item) => item.id == station.id)) {
        result.add(station);
      }
    }
    return result;
  }

  Station? _nearestStation(List<Station> stations, LatLng? origin) {
    if (origin == null) return null;
    final validStations = stations.where(
      (station) =>
          station.hasCoordinates &&
          station.latitude >= -90 &&
          station.latitude <= 90 &&
          station.longitude >= -180 &&
          station.longitude <= 180,
    );
    final nearest = _nearestStationService.findNearest(
      stations: validStations,
      origin: origin,
      walkingSpeedKmh: 5,
      maxWalkingDistanceMeters: AppConfig.nearbyStationCoverageWarningMeters,
      limit: 1,
    );
    return nearest.firstOrNull?.station;
  }

  Future<void> _selectMeetingStation(Station station) async {
    setState(() => _selectedStationId = station.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        AppMapControllerStore.instance.moveTo(
          latitude: station.latitude,
          longitude: station.longitude,
          zoom: 13,
        ),
      );
    });
  }

  void _applyLocationCode() {
    try {
      final location = _service.decodeLocationCode(_codeController.text);
      setState(() => _secondLocation = location);
    } on FormatException {
      _showMessage(context.l10n.meetingPointCodeInvalid);
    } on ArgumentError {
      _showMessage(context.l10n.meetingPointCodeInvalid);
    }
  }

  Future<void> _shareLocationCode(LatLng? location) async {
    if (location == null) return;
    final code = _service.encodeLocationCode(location);
    try {
      await SharePlus.instance.share(
        ShareParams(title: context.l10n.meetingPointTitle, text: code),
      );
    } on PlatformException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    }
  }

  Future<void> _chooseDepartureTime() async {
    final now = DateTime.now();
    final date = await showDialog<DateTime>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) => DatePickerDialog(
        initialDate: _departureTime,
        firstDate: DateTime(now.year, now.month, now.day),
        lastDate: DateTime(now.year + 2),
      ),
    );
    if (date == null || !mounted) return;
    final time = await showDialog<TimeOfDay>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) =>
          TimePickerDialog(initialTime: TimeOfDay.fromDateTime(_departureTime)),
    );
    if (time == null || !mounted) return;
    setState(
      () => _departureTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _formatDateTime(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(value);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
    return '$date · $time';
  }

  String _coordinates(LatLng? location) {
    if (location == null) return context.l10n.meetingPointLocationNotSet;
    return '${location.latitude.toStringAsFixed(5)}, '
        '${location.longitude.toStringAsFixed(5)}';
  }

  String _stationName(Station station) => stationDisplayName(
    context,
    station.name.of(context.langCode),
    fallbackName: station.name.of('en'),
  );

  String _shareText(BuildContext context, MeetingPointSuggestion suggestion) {
    final arrival = _formatDateTime(context, suggestion.latestArrival);
    return context.l10n.meetingPointShareText(
      _stationName(suggestion.station),
      arrival,
    );
  }

  Future<void> _openWhatsApp(MeetingPointSuggestion suggestion) async {
    final message = _shareText(context, suggestion);
    var opened = false;
    try {
      opened = await _whatsApp.open(message: message);
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.meetingPointWhatsAppUnavailable),
        action: SnackBarAction(
          label: context.l10n.meetingPointCopySuggestion,
          onPressed: () => _copyMessage(message),
        ),
      ),
    );
  }

  Future<void> _copyMessage(String message) async {
    try {
      await Clipboard.setData(ClipboardData(text: message));
      if (mounted) _showMessage(context.l10n.meetingPointCopySuccess);
    } on PlatformException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.meetingPointCopyFailure);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final stations = ref.watch(stationsProvider);
    final connectivity = ref.watch(connectivityProvider);
    final stationItems = stations.asData?.value ?? const <Station>[];
    final meetingStations = _meetingPointStations(stationItems);
    final selectedStation = meetingStations
        .where((station) => station.id == _selectedStationId)
        .firstOrNull;
    final nearestStation = _nearestStation(stationItems, _firstLocation);
    final mapStation = selectedStation ?? nearestStation;
    final mapCenter = selectedStation == null
        ? _firstLocation
        : LatLng(selectedStation.latitude, selectedStation.longitude);
    final mapLabel =
        mapStation?.name.of(context.langCode) ?? _coordinates(_firstLocation);

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.meetingPointTitle)),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildMeetingMap(
                mapCenter: mapCenter,
                mapStation: mapStation,
                mapLabel: mapLabel,
                isOffline: connectivity.asData?.value == false,
              ),
              Text(
                context.l10n.meetingPointPrompt,
                style: context.text.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (stations.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (stations.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(stationsProvider),
                  child: Text(l10n.retry),
                )
              else if (meetingStations.isEmpty)
                Text(l10n.meetingPointStationsUnavailable)
              else
                for (final station in meetingStations)
                  BorderedCard(
                    onTap: () => _selectMeetingStation(station),
                    borderColor: _selectedStationId == station.id
                        ? context.colors.primary
                        : null,
                    borderWidth: _selectedStationId == station.id ? 2 : 1.5,
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        ModeIcon(
                          mode: station.modes.firstOrNull ?? TransitMode.train,
                          size: 32,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StationNameLabel(
                            name: station.name.of(context.langCode),
                            fallbackName: station.name.of('en'),
                          ),
                        ),
                        if (_selectedStationId == station.id)
                          Icon(
                            Icons.check_circle,
                            color: context.colors.primary,
                          ),
                      ],
                    ),
                  ),
              if (_selectedStationId != null)
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.l10n.meetingPointLinkCopied),
                      ),
                    );
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: Text(context.l10n.meetingPointShareAction),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.meetingPointIntro, style: context.text.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _LocationCard(
                title: l10n.meetingPointFirst,
                coordinates: _coordinates(_firstLocation),
                actions: [
                  OutlinedButton.icon(
                    onPressed: _useCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: Text(l10n.meetingPointMyLocation),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _selectOnMap(first: true),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.meetingPointSelectMap),
                  ),
                  if (_firstLocation != null)
                    TextButton.icon(
                      onPressed: () => _shareLocationCode(_firstLocation),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.meetingPointCodeShare),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _LocationCard(
                title: l10n.meetingPointSecond,
                coordinates: _coordinates(_secondLocation),
                actions: [
                  OutlinedButton.icon(
                    onPressed: () => _selectOnMap(first: false),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.meetingPointSelectMap),
                  ),
                ],
                extra: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    AppFieldShadow(
                      child: SizedBox(
                        height: 52,
                        child: TextField(
                          controller: _codeController,
                          style: appTextFieldStyle(context),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.all(16),
                            labelText: l10n.meetingPointCodeLabel,
                            hintText: l10n.meetingPointCodeHint,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _applyLocationCode(),
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton(
                        onPressed: _applyLocationCode,
                        child: Text(l10n.meetingPointCodeApply),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              BorderedCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.meetingPointDeparture,
                            style: context.text.titleMedium,
                          ),
                          Text(
                            _formatDateTime(context, _departureTime),
                            style: context.text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _chooseDepartureTime,
                      child: Text(l10n.meetingPointChooseDeparture),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildSuggestions(stations, settings.walkingSpeedKmh),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeetingMap({
    required LatLng? mapCenter,
    required Station? mapStation,
    required String mapLabel,
    required bool isOffline,
  }) {
    final l10n = context.l10n;
    final selectedStations = mapStation == null
        ? const <AppMapStation>[]
        : [
            AppMapStation(
              id: mapStation.id,
              nameArabic: mapStation.name.of(context.langCode),
              nameLatin: mapStation.name.of(context.langCode),
              latitude: mapStation.latitude,
              longitude: mapStation.longitude,
              mode: mapStation.modes.isEmpty
                  ? 'train'
                  : mapStation.modes.first.name,
            ),
          ];
    return BorderedCard(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 180,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (mapCenter == null)
                ColoredBox(
                  color: context.colors.surface,
                  child: Center(
                    child: _loadingLocation
                        ? const CircularProgressIndicator()
                        : Text(
                            _locationIssue == LocationIssue.serviceDisabled
                                ? l10n.locationServicesDisabled
                                : _locationIssue == null
                                ? l10n.meetingPointLocationNotSet
                                : l10n.locationDenied,
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                  ),
                )
              else
                AppMap(
                  initialLatitude: mapCenter.latitude,
                  initialLongitude: mapCenter.longitude,
                  initialZoom: 13,
                  stations: selectedStations,
                  languageCode: context.langCode,
                  isOffline: isOffline,
                ),
              PositionedDirectional(
                top: AppSpacing.sm,
                start: AppSpacing.sm,
                end: AppSpacing.sm,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: context.colors.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            mapLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                        if (_locationIssue != null)
                          IconButton(
                            tooltip: l10n.meetingPointMyLocation,
                            onPressed: _openLocationSettings,
                            icon: Icon(
                              Icons.settings_outlined,
                              color: context.colors.onSurface,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (mapCenter == null && _locationIssue != null)
                PositionedDirectional(
                  bottom: AppSpacing.xs,
                  end: AppSpacing.sm,
                  child: TextButton(
                    onPressed: _useCurrentLocation,
                    child: Text(l10n.meetingPointMyLocation),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(
    AsyncValue<List<Station>> stations,
    double walkingSpeedKmh,
  ) {
    final l10n = context.l10n;
    return stations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(error.toString(), style: context.text.bodyMedium),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => ref.invalidate(stationsProvider),
              child: Text(l10n.retry),
            ),
          ),
        ],
      ),
      data: (items) {
        final first = _firstLocation;
        final second = _secondLocation;
        if (first == null || second == null) {
          return BorderedCard(child: Text(l10n.meetingPointMissingBoth));
        }
        final suggestions = _service.findSuggestions(
          stations: items,
          firstLocation: first,
          secondLocation: second,
          walkingSpeedKmh: walkingSpeedKmh,
          departureTime: _departureTime,
          limit: AppConfig.meetingPointSuggestionLimit,
        );
        if (suggestions.isEmpty) {
          return BorderedCard(child: Text(l10n.meetingPointNoStations));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(l10n.meetingPointApproximate, style: context.text.titleMedium),
            Text(l10n.meetingPointWalkOnly, style: context.text.bodyMedium),
            for (var index = 0; index < suggestions.length; index++)
              _SuggestionCard(
                index: index + 1,
                suggestion: suggestions[index],
                departureTime: _departureTime,
                onShowMap: () => context.push<void>(
                  '/map',
                  extra: MeetingPointMapData(
                    firstLocation: first,
                    secondLocation: second,
                    suggestion: suggestions[index],
                  ),
                ),
                onShareWhatsApp: () => _openWhatsApp(suggestions[index]),
                onCopyMessage: () =>
                    _copyMessage(_shareText(context, suggestions[index])),
              ),
          ],
        );
      },
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.coordinates,
    required this.actions,
    this.extra,
  });

  final String title;
  final String coordinates;
  final List<Widget> actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: context.text.titleMedium),
        SelectableText(coordinates, style: context.text.bodyMedium),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: actions,
        ),
        ?extra,
      ],
    ),
  );
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.index,
    required this.suggestion,
    required this.departureTime,
    required this.onShowMap,
    required this.onShareWhatsApp,
    required this.onCopyMessage,
  });

  final int index;
  final MeetingPointSuggestion suggestion;
  final DateTime departureTime;
  final VoidCallback onShowMap;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onCopyMessage;

  String _formatDateTime(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(value);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final differsByDate =
        suggestion.firstArrival.year != departureTime.year ||
        suggestion.firstArrival.month != departureTime.month ||
        suggestion.firstArrival.day != departureTime.day ||
        suggestion.secondArrival.year != departureTime.year ||
        suggestion.secondArrival.month != departureTime.month ||
        suggestion.secondArrival.day != departureTime.day;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onPrimary,
                child: Text('$index', style: context.text.titleMedium),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StationNameLabel(
                  name: suggestion.station.name.of(context.langCode),
                  fallbackName: suggestion.station.name.of('en'),
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DataSourceBadge(source: suggestion.station.source.json),
              Text(
                l10n.meetingPointArrivalFirst(
                  _formatDateTime(context, suggestion.firstArrival),
                ),
                style: context.text.bodyMedium,
              ),
              Text(
                l10n.meetingPointArrivalSecond(
                  _formatDateTime(context, suggestion.secondArrival),
                ),
                style: context.text.bodyMedium,
              ),
            ],
          ),
          Text(
            l10n.meetingPointWaiting(suggestion.waitingDifferenceMinutes),
            style: context.text.bodyMedium,
          ),
          if (differsByDate)
            Text(
              l10n.meetingPointLatest(
                _formatDateTime(context, suggestion.latestArrival),
              ),
              style: context.text.bodyMedium,
            ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: onShowMap,
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.showStationOnMap),
              ),
              OutlinedButton.icon(
                onPressed: onShareWhatsApp,
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.meetingPointShareSuggestion),
              ),
              TextButton.icon(
                onPressed: onCopyMessage,
                icon: const Icon(Icons.copy_outlined),
                label: Text(l10n.meetingPointCopySuggestion),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
