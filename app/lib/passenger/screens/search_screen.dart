import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/enums.dart';
import '../../core/models/local_transit_data.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/models/trip.dart';
import '../../core/data/plan_trip_regions.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/journey_planner_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/utils/metro_station_utils.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transport_mode_filter_chips.dart';
import '../../theme/app_theme.dart';
import '../../models/saved_place.dart';
import '../widgets/place_picker_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.initialFrom,
    this.initialToStationId,
    this.initialSavedPlace,
  });

  final PlaceSelection? initialFrom;
  final String? initialToStationId;
  final SavedPlaceSearchSelection? initialSavedPlace;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  PlaceSelection? _from;
  PlaceSelection? _to;
  Set<TransitMode>? _selectedModes;
  bool _destinationOverridden = false;
  bool _safeTripMode = false;
  int? _minuteOfDay; // null = leave now

  @override
  void initState() {
    super.initState();
    _from = widget.initialFrom;
    if (widget.initialSavedPlace != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_applySavedPlace()),
      );
    }
  }

  Future<void> _applySavedPlace() async {
    final selection = widget.initialSavedPlace;
    if (selection == null || !mounted) return;
    try {
      final stations = await ref.read(metroStationsProvider.future);
      final governorates = await ref.read(governoratesProvider.future);
      if (!mounted || stations.isEmpty) return;
      Station? nearest;
      var nearestDistance = double.infinity;
      for (final station in stations) {
        if (!station.hasCoordinates) continue;
        if (station.latitude == 0 && station.longitude == 0) continue;
        final distance =
            (station.latitude - selection.place.lat).abs() +
            (station.longitude - selection.place.lng).abs();
        if (distance < nearestDistance) {
          nearestDistance = distance;
          nearest = station;
        }
      }
      if (nearest == null) return;
      final governorate = governorates
          .where((item) => item.id == nearest!.governorateId)
          .firstOrNull;
      if (governorate == null) return;
      final placeSelection = PlaceSelection(
        governorate: governorate,
        station: nearest,
      );
      setState(() {
        if (selection.isFrom) {
          _from = placeSelection;
        } else {
          _to = placeSelection;
        }
      });
    } on Exception catch (error, stackTrace) {
      debugPrint('Loading a saved metro place failed: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.searchNearestMetroFailure)),
      );
    }
  }

  Future<void> _pick({required bool isFrom}) async {
    final errorMessage = context.l10n.errorBody;
    final otherStation = isFrom
        ? _destinationSelection(
            ref.read(passengerFinalStationsProvider).asData?.value ??
                ref.read(stationsProvider).asData?.value ??
                const <Station>[],
            ref.read(governoratesProvider).asData?.value ?? const [],
          )?.station
        : _from?.station;
    Set<String>? allowedStationIds;
    if (otherStation != null) {
      try {
        final region = planTripRegionForGovernorateId(
          otherStation.governorateId,
        );
        if (region != null && region.transitDatasetAssetPath != null) {
          final regionalPlanner = await ref.read(
            regionalJourneyPlannerProvider(region.governorate.id).future,
          );
          allowedStationIds = {
            for (final candidate in regionalPlanner.dataset.stations)
              if (regionalPlanner
                  .findParetoRoutes(
                    TripQuery(
                      fromId: isFrom ? candidate.id : otherStation.id,
                      toId: isFrom ? otherStation.id : candidate.id,
                    ),
                  )
                  .isNotEmpty)
                candidate.id,
          };
        } else {
          final pairs = await ref.read(finalTripStationPairsProvider.future);
          allowedStationIds = {
            for (final pair in pairs)
              if (isFrom
                  ? pair.toId == otherStation.id
                  : pair.fromId == otherStation.id)
                isFrom ? pair.fromId : pair.toId,
          };
        }
      } on Object catch (error, stackTrace) {
        debugPrint('Loading trip destinations failed: $error\n$stackTrace');
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
        return;
      }
    }
    if (!mounted) return;
    final selection = await showModalBottomSheet<PlaceSelection>(
      context: context,
      sheetAnimationStyle: AnimationStyle.noAnimation,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => appSurfaceContent(
        context,
        PlacePickerSheet(
          planTripRegionsOnly: true,
          selectedModes: _selectedModes,
          allowedStationIds: allowedStationIds,
          emptyStationMessage: allowedStationIds == null
              ? null
              : isFrom
              ? context.l10n.searchNoOriginsToStation
              : context.l10n.searchNoTripsFromStation,
        ),
      ),
    );
    if (selection == null || !mounted) return;
    final region = planTripRegionForGovernorateId(selection.governorate.id);
    if (region != null && region.transitDatasetAssetPath != null) {
      try {
        await ref.read(
          regionalJourneyPlannerProvider(region.governorate.id).future,
        );
      } on Object catch (error, stackTrace) {
        debugPrint(
          'Loading ${region.governorate.id} transit data failed: '
          '$error\n$stackTrace',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.errorBody)));
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      if (isFrom) {
        _from = selection;
      } else {
        _to = selection;
      }
    });
  }

  Future<void> _pickTime() async {
    final time = await showDialog<TimeOfDay>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) => TimePickerDialog(initialTime: TimeOfDay.now()),
    );
    if (time == null || !mounted) return;
    setState(() => _minuteOfDay = time.hour * 60 + time.minute);
  }

  void _swap(PlaceSelection? from, PlaceSelection? to) => setState(() {
    _destinationOverridden = true;
    _from = to;
    _to = from;
  });

  PlaceSelection? _destinationSelection(
    List<Station> stations,
    List<Governorate> governorates,
  ) {
    if (_to != null || _destinationOverridden) return _to;
    final station = stations
        .where((item) => item.id == widget.initialToStationId)
        .firstOrNull;
    if (station == null) return null;
    final governorate = governorates
        .where((item) => item.id == station.governorateId)
        .firstOrNull;
    if (governorate == null) return null;
    return PlaceSelection(governorate: governorate, station: station);
  }

  Future<void> _search() async {
    final from = _from;
    final stations =
        ref.read(passengerFinalStationsProvider).asData?.value ??
        ref.read(stationsProvider).asData?.value ??
        const <Station>[];
    final to = _destinationSelection(
      stations,
      ref.read(governoratesProvider).asData?.value ?? const [],
    );
    final fromStation = from?.station;
    final toStation = to?.station;
    debugPrint(
      'Trip search validation: '
      'fromStation=${fromStation == null ? 'null' : '${fromStation.id} ${fromStation.modes}'}, '
      'toStation=${toStation == null ? 'null' : '${toStation.id} ${toStation.modes}'}',
    );

    if (fromStation == null ||
        toStation == null ||
        fromStation.id == toStation.id) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.chooseBothPlaces)));
      return;
    }
    if (!mounted) return;
    final fromName = metroStationDisplayName(
      context,
      fromStation.name.of(context.langCode),
      fallbackName: fromStation.name.of('en'),
    );
    final toName = metroStationDisplayName(
      context,
      toStation.name.of(context.langCode),
      fallbackName: toStation.name.of('en'),
    );
    await ref
        .read(recentTripsProvider.notifier)
        .add(
          RecentTrip(
            fromId: fromStation.id,
            toId: toStation.id,
            fromName: fromName,
            toName: toName,
            usedAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    final regionId = from?.governorate.id;
    final selectedRegionId =
        regionId != null &&
            regionId == to?.governorate.id &&
            planTripRegionById(regionId)?.transitDatasetAssetPath != null
        ? regionId
        : null;
    final queryParameters = <String, String>{
      'from': fromStation.id,
      'to': toStation.id,
      if (_minuteOfDay != null) 'at': '$_minuteOfDay',
      if (_safeTripMode) 'safe': 'true',
    };
    if (selectedRegionId != null) {
      queryParameters['region'] = selectedRegionId;
    }
    final uri = Uri(path: '/search/results', queryParameters: queryParameters);
    unawaited(context.push(uri.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final minute = _minuteOfDay;
    final liveStations = ref.watch(passengerFinalStationsProvider);
    final stations = liveStations.asData?.value ?? const <Station>[];
    final governorates = switch (ref.watch(governoratesProvider)) {
      AsyncData(:final value) => value,
      _ => const <Governorate>[],
    };
    final from = _from;
    final to = _destinationSelection(stations, governorates);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.whereTo,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.whereTo,
            style: AppTextStyles.appBarTitle(color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: AppColors.tealColor,
          foregroundColor: Colors.white,
          toolbarHeight: kToolbarHeight + 8,
          leading: IconButton(
            tooltip: l10n.navigationBack,
            onPressed: () => Navigator.pop(context),
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              fixedSize: const Size(40, 40),
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              padding: EdgeInsets.zero,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ContentWidth(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PlaceField(
                    label: l10n.fromLabel,
                    icon: Icons.trip_origin,
                    value: from == null
                        ? null
                        : stationDisplayName(
                            context,
                            from.station.name.of(lang),
                          ),
                    subtitle: _governorateSubtitle(context, from),
                    hint: l10n.chooseStation,
                    onTap: () => _pick(isFrom: true),
                    onClear: _from == null
                        ? null
                        : () => setState(() => _from = null),
                    clearTooltip: l10n.clearSelection,
                  ),
                  const SizedBox(height: 12),
                  _PlaceField(
                    label: l10n.toLabel,
                    icon: Icons.flag,
                    value: to == null
                        ? null
                        : stationDisplayName(context, to.station.name.of(lang)),
                    subtitle: _governorateSubtitle(context, to),
                    hint: l10n.chooseStation,
                    onTap: () => _pick(isFrom: false),
                    onClear: to == null
                        ? null
                        : () => setState(() {
                            _destinationOverridden = true;
                            _to = null;
                          }),
                    clearTooltip: l10n.clearSelection,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 72,
                          child: BorderedCard(
                            margin: EdgeInsets.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            color: isDark ? AppColors.cardDark : AppColors.card,
                            borderColor: isDark
                                ? AppColors.borderDark
                                : AppColors.fieldBorder,
                            borderWidth: 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.leaveAt,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.textOnCardDark
                                        : AppColors.textOnCard,
                                    fontSize: 12,
                                    height: 1,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  height: 34,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                        color: isDark
                                            ? AppColors.borderDark
                                            : AppColors.fieldBorder,
                                      ),
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: _pickTime,
                                    child: Directionality(
                                      textDirection: TextDirection.rtl,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.schedule, size: 16),
                                          const SizedBox(width: 8),
                                          Text(
                                            minute == null
                                                ? l10n.chooseTime
                                                : formatClock(minute),
                                            softWrap: false,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: l10n.swapPlaces,
                        iconSize: 28,
                        onPressed: () => _swap(from, to),
                        icon: const Icon(Icons.swap_vert),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BorderedCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    color: isDark ? AppColors.cardDark : AppColors.card,
                    borderColor: isDark
                        ? AppColors.borderDark
                        : AppColors.fieldBorder,
                    borderWidth: 1,
                    child: TransportModeFilterChips(
                      keyPrefix: 'search-mode',
                      selectedMode: _selectedModes?.singleOrNull,
                      themeAwareStyle: true,
                      modes: const [
                        TransitMode.train,
                        TransitMode.metro,
                        TransitMode.brt,
                        TransitMode.monorail,
                        TransitMode.electricTrain,
                        TransitMode.tram,
                        TransitMode.bus,
                        TransitMode.ferry,
                      ],
                      onSelected: (mode) => setState(
                        () => _selectedModes = mode == null ? null : {mode},
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    button: true,
                    label: l10n.searchTrips,
                    onTap: () => unawaited(_search()),
                    child: ExcludeSemantics(
                      child: BigButton(
                        label: l10n.searchTrips,
                        icon: Icons.search,
                        iconSize: 16,
                        onPressed: () => unawaited(_search()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BorderedCard(
                    color: isDark ? AppColors.cardDark : AppColors.card,
                    borderColor: isDark
                        ? AppColors.borderDark
                        : AppColors.fieldBorder,
                    borderWidth: 1,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.safeTripMode,
                        style: context.text.bodyLarge?.copyWith(
                          color: isDark
                              ? AppColors.textOnCardDark
                              : AppColors.textOnCard,
                        ),
                      ),
                      subtitle: Text(
                        l10n.safeTripModeHint,
                        style: context.text.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.mutedOnCardDark
                              : AppColors.mutedOnCard,
                        ),
                      ),
                      value: _safeTripMode,
                      onChanged: (value) =>
                          setState(() => _safeTripMode = value),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push('/fake-call'),
                    icon: const Icon(Icons.phone),
                    label: Text(l10n.fakeCallEmergencyButton),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _governorateSubtitle(BuildContext context, PlaceSelection? selection) {
  if (selection == null) return null;
  final stationName = _placeNameKey(
    cleanMetroStationName(
      selection.station.name.values['ar'] ?? selection.station.name.of('ar'),
    ),
  );
  final governorateNames = selection.governorate.name.values.values
      .map(_placeNameKey)
      .toSet();
  return stationName.isNotEmpty && governorateNames.contains(stationName)
      ? null
      : governorateDisplayName(context, selection.governorate);
}

String _placeNameKey(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');

class _PlaceField extends StatelessWidget {
  const _PlaceField({
    required this.label,
    required this.icon,
    required this.hint,
    required this.onTap,
    required this.clearTooltip,
    this.onClear,
    this.value,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final String? subtitle;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final String clearTooltip;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final hintColor = isDark ? AppColors.hintDark : AppColors.hintLight;
    return Semantics(
      button: true,
      label: label,
      hint: subtitle,
      child: SizedBox(
        height: 60,
        child: BorderedCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          color: isDark ? AppColors.cardDark : AppColors.card,
          borderColor: hasValue
              ? AppColors.primary
              : isDark
              ? AppColors.borderDark
              : AppColors.fieldBorder,
          borderWidth: hasValue ? 2 : 1,
          onTap: onTap,
          child: Row(
            children: [
              Icon(icon, size: 22, color: foreground),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(color: foreground, fontSize: 16),
                    ),
                    Text(
                      hasValue ? value! : hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: hasValue ? foreground : hintColor,
                        fontSize: 16,
                        fontWeight: hasValue
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  key: ValueKey(
                    label == context.l10n.fromLabel
                        ? 'search-clear-from'
                        : 'search-clear-to',
                  ),
                  tooltip: clearTooltip,
                  onPressed: onClear,
                  icon: const Icon(Icons.clear),
                )
              else
                Icon(Icons.expand_more, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
