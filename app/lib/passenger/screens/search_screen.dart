import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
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
  int? _minuteOfDay; // null = leave now
  String? _selectedFilter;

  String stationDisplayName(dynamic station) {
    if (station == null) return '';
    if (station is String) return station;
    if (station is Map) {
      return (station['name'] ?? station['stationName'] ?? '').toString();
    }
    try {
      return (station.name ?? '').toString();
    } catch (_) {
      return station.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    _from = widget.initialFrom;
    if (widget.initialSavedPlace != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applySavedPlace());
    }
  }

  void _applySavedPlace() {
    final selection = widget.initialSavedPlace;
    if (selection == null || !mounted) return;
    final stations = ref
        .read(stationsProvider)
        .maybeWhen(data: (value) => value, orElse: () => null);
    final governorates = ref
        .read(governoratesProvider)
        .maybeWhen(data: (value) => value, orElse: () => null);
    if (stations == null || governorates == null || stations.isEmpty) return;
    Station? nearest;
    var nearestDistance = double.infinity;
    for (final station in stations) {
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
  }

  Future<void> _pick({required bool isFrom}) async {
    final selection = await showModalBottomSheet<PlaceSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          appSurfaceContent(context, const PlacePickerSheet()),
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
    await ref
        .read(recentTripsProvider.notifier)
        .add(
          RecentTrip(
            fromId: from.station.id,
            toId: to.station.id,
            fromName: stationDisplayName(
              from.station.name.of(context.langCode),
            ),
            toName: stationDisplayName(to.station.name.of(context.langCode)),
            usedAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    final uri = Uri(
      path: '/search/results',
      queryParameters: {
        'from': from.station.id,
        'to': to.station.id,
        if (_minuteOfDay != null) 'at': '$_minuteOfDay',
        if (_safeTripMode) 'safe': 'true',
      },
    );
    unawaited(context.push(uri.toString()));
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
        .where((station) => station.id == widget.initialToStationId)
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
                  value: from?.station.name.of(lang),
                  arabicName: from?.station.name.values['ar'],
                  englishName: from?.station.name.values['en'],
                  subtitle: from?.governorate.name.of(lang),
                  englishOnly:
                      lang == 'ar' &&
                      from != null &&
                      !from.station.name.values.containsKey('ar'),
                  source: from?.station.source.json,
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: true),
                ),
                const SizedBox(height: 12),
                _PlaceField(
                  label: l10n.toLabel,
                  icon: Icons.flag,
                  value: to?.station.name.of(lang),
                  arabicName: to?.station.name.values['ar'],
                  englishName: to?.station.name.values['en'],
                  subtitle: to?.governorate.name.of(lang),
                  englishOnly:
                      lang == 'ar' &&
                      to != null &&
                      !to.station.name.values.containsKey('ar'),
                  source: to?.station.source.json,
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: false),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton.filledTonal(
                    tooltip: l10n.swapPlaces,
                    iconSize: 28,
                    onPressed: () => _swap(from, to),
                    icon: const Icon(Icons.swap_vert),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: BorderedCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.leaveAt,
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textOnCardDark
                                : AppColors.textOnCard,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 44,
                              child: TextButton.icon(
                                onPressed: () =>
                                    setState(() => _minuteOfDay = null),
                                icon: const Icon(Icons.bolt),
                                label: Text(l10n.leaveNow),
                                style: TextButton.styleFrom(
                                  fixedSize: const Size(120, 44),
                                  minimumSize: const Size(120, 44),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: _pickTime,
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  minute == null
                                      ? l10n.chooseTime
                                      : formatClock(minute),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: OutlinedButton.styleFrom(
                                  fixedSize: const Size(120, 44),
                                  minimumSize: const Size(120, 44),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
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
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final filter in [
                              l10n.modeAll,
                              l10n.mapFilterMetro,
                              l10n.mapFilterTrain,
                              l10n.mapFilterMonorail,
                              l10n.mapFilterElectricTrain,
                              l10n.mapFilterBrt,
                              l10n.mapFilterTram,
                            ])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(filter),
                                  selected: filter == l10n.modeAll
                                      ? _selectedFilter == null
                                      : _selectedFilter == filter,
                                  onSelected: (_) => setState(() {
                                    _selectedFilter = filter == l10n.modeAll
                                        ? null
                                        : filter;
                                  }),
                                ),
                              ),
                          ],
                        ),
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

class _PlaceField extends StatelessWidget {
  const _PlaceField({
    required this.label,
    required this.icon,
    required this.hint,
    required this.onTap,
    this.value,
    this.arabicName,
    this.englishName,
    this.subtitle,
    this.source,
    this.englishOnly = false,
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final String? arabicName;
  final String? englishName;
  final String? subtitle;
  final String? source;
  final bool englishOnly;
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
      child: Tooltip(
        message: [?subtitle, ?source].join(' · '),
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
      ),
    );
  }
}
