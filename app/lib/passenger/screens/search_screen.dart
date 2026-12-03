import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/governorate.dart';
import '../../core/models/enums.dart';
import '../../core/models/network.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/metro_station_utils.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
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
  bool _destinationOverridden = false;
  bool _safeTripMode = false;
  TransitMode _selectedMode = TransitMode.metro;
  bool _showAllModes = true;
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
    final selection = await showModalBottomSheet<PlaceSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => appSurfaceContent(
        context,
        PlacePickerSheet(
          planTripRegionsOnly: true,
          selectedMode: _showAllModes ? null : _selectedMode,
        ),
      ),
    );
    if (selection == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = selection;
      } else {
        _to = selection;
      }
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    setState(() => _minuteOfDay = time.hour * 60 + time.minute);
  }

  void _swap(PlaceSelection? from, PlaceSelection? to) => setState(() {
    _destinationOverridden = true;
    _from = to;
    _to = from;
  });

  Future<void> _search(PlaceSelection? from, PlaceSelection? to) async {
    if (from == null || to == null || from.station.id == to.station.id) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.chooseBothPlaces)));
      return;
    }
    final selectedMode = _showAllModes
        ? from.station.modes.where(to.station.modes.contains).firstOrNull
        : _selectedMode;
    if (selectedMode == null ||
        !from.station.modes.contains(selectedMode) ||
        !to.station.modes.contains(selectedMode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.searchSharedTransportChooseTwo)),
      );
      return;
    }
    late final String fromCode;
    late final String toCode;
    if (selectedMode == TransitMode.metro) {
      try {
        fromCode = await _metroTripCode(from.station);
        toCode = await _metroTripCode(to.station);
      } on Exception catch (error, stackTrace) {
        debugPrint('Preparing trip station codes failed: $error\n$stackTrace');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.searchMetroStationCodesFailure)),
        );
        return;
      }
    } else {
      fromCode = from.station.id;
      toCode = to.station.id;
    }
    if (!mounted) return;
    final fromName = metroStationDisplayName(
      context,
      from.station.name.of(context.langCode),
    );
    final toName = metroStationDisplayName(
      context,
      to.station.name.of(context.langCode),
    );
    await ref
        .read(recentTripsProvider.notifier)
        .add(
          RecentTrip(
            fromId: from.station.id,
            toId: to.station.id,
            fromName: fromName,
            toName: toName,
            usedAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    final uri = Uri(
      path: '/search/results',
      queryParameters: {
        'from': fromCode,
        'to': toCode,
        'mode': selectedMode.name,
        if (_minuteOfDay != null) 'at': '$_minuteOfDay',
        if (_safeTripMode) 'safe': 'true',
      },
    );
    unawaited(context.push(uri.toString()));
  }

  Future<String> _metroTripCode(Station station) async {
    if (!station.isMetro) {
      throw const FormatException(
        'Only metro stations can be used in trip search',
      );
    }
    final gtfsStations = await ref.read(gtfsMetroStationsProvider.future);
    final match = matchGtfsMetroStation(station, gtfsStations);
    if (match == null) {
      throw const FormatException(
        'Metro station is not included in the local GTFS data',
      );
    }
    return match.id;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final lang = context.langCode;
    final minute = _minuteOfDay;
    final stations = switch (ref.watch(stationsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Station>[],
    };
    final governorates = switch (ref.watch(governoratesProvider)) {
      AsyncData(:final value) => value,
      _ => const <Governorate>[],
    };
    final destinationStation = stations
        .where(
          (station) =>
              station.id == widget.initialToStationId && station.isMetro,
        )
        .firstOrNull;
    final destinationGovernorate = destinationStation == null
        ? null
        : governorates
              .where((item) => item.id == destinationStation.governorateId)
              .firstOrNull;
    final from = _from;
    final to =
        _to ??
        (_destinationOverridden ||
                destinationStation == null ||
                destinationGovernorate == null
            ? null
            : PlaceSelection(
                governorate: destinationGovernorate,
                station: destinationStation,
              ));
    return Scaffold(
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
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 22),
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
                      : stationDisplayName(context, from.station.name.of(lang)),
                  subtitle: _governorateSubtitle(from, lang),
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: true),
                ),
                const SizedBox(height: 12),
                _PlaceField(
                  label: l10n.toLabel,
                  icon: Icons.flag,
                  value: to == null
                      ? null
                      : stationDisplayName(context, to.station.name.of(lang)),
                  subtitle: _governorateSubtitle(to, lang),
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: false),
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
                              OutlinedButton.icon(
                                onPressed: _pickTime,
                                icon: const Icon(Icons.schedule, size: 16),
                                label: Text(
                                  minute == null
                                      ? l10n.chooseTime
                                      : formatClock(minute),
                                  maxLines: 1,
                                  overflow: TextOverflow.visible,
                                  softWrap: false,
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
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
                const SizedBox(height: 12),
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Text(
                        l10n.mapModes,
                        style: context.text.titleMedium?.copyWith(
                          color: isDark
                              ? AppColors.textOnCardDark
                              : AppColors.textOnCard,
                        ),
                      ),
                      Wrap(
                        textDirection: Directionality.of(context),
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            avatar: const Icon(Icons.apps, size: 18),
                            label: Text(l10n.modeAll),
                            selected: _showAllModes,
                            showCheckmark: false,
                            onSelected: (selected) {
                              if (!selected) return;
                              setState(() {
                                _showAllModes = true;
                                _from = null;
                                _to = null;
                                _destinationOverridden = true;
                              });
                            },
                          ),
                          for (final mode in const [
                            TransitMode.train,
                            TransitMode.metro,
                            TransitMode.monorail,
                            TransitMode.brt,
                            TransitMode.electricTrain,
                          ])
                            ChoiceChip(
                              key: ValueKey('search-mode-${mode.name}'),
                              avatar: Icon(mode.icon, size: 18),
                              label: Text(switch (mode) {
                                TransitMode.train => l10n.mapFilterTrain,
                                TransitMode.metro => l10n.mapFilterMetro,
                                _ => mode.label(l10n),
                              }),
                              selected: !_showAllModes && _selectedMode == mode,
                              showCheckmark: false,
                              onSelected: (selected) {
                                if (!selected) return;
                                setState(() {
                                  _showAllModes = false;
                                  _selectedMode = mode;
                                  _from = null;
                                  _to = null;
                                  _destinationOverridden = true;
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                BigButton(
                  label: l10n.searchTrips,
                  icon: Icons.search,
                  onPressed: () => unawaited(_search(from, to)),
                ),
                const SizedBox(height: 12),
                BorderedCard(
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
                    onChanged: (value) => setState(() => _safeTripMode = value),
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
    );
  }
}

String? _governorateSubtitle(PlaceSelection? selection, String languageCode) {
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
      : selection.governorate.name.of(languageCode);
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
    this.value,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final String? subtitle;
  final VoidCallback onTap;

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
              Icon(Icons.expand_more, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
