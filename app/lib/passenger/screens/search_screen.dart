import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/option_tile.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/place_picker_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialFrom, this.initialToStationId});

  final PlaceSelection? initialFrom;
  final String? initialToStationId;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  PlaceSelection? _from;
  PlaceSelection? _to;
  bool _destinationOverridden = false;
  bool _safeTripMode = false;
  int? _minuteOfDay; // null = leave now

  @override
  void initState() {
    super.initState();
    _from = widget.initialFrom;
  }

  Future<void> _pick({required bool isFrom}) async {
    final selection = await showModalBottomSheet<PlaceSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const PlacePickerSheet(),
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
              context,
              from.station.name.of(context.langCode),
            ),
            toName: stationDisplayName(
              context,
              to.station.name.of(context.langCode),
            ),
            usedAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    final uri = Uri(
      path: '/results',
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
      appBar: TransitAppBar(title: Text(l10n.whereTo)),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Reveal(
                child: _PlaceField(
                  label: l10n.fromLabel,
                  icon: Icons.trip_origin,
                  value: from?.station.name.of(lang),
                  subtitle: from?.governorate.name.of(lang),
                  englishOnly:
                      lang == 'ar' &&
                      from != null &&
                      !from.station.name.values.containsKey('ar'),
                  source: from?.station.source.json,
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: true),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton.filledTonal(
                  tooltip: l10n.swapPlaces,
                  iconSize: 28,
                  onPressed: () => _swap(from, to),
                  icon: const Icon(Icons.swap_vert),
                ),
              ),
              Reveal(
                delay: MotionTokens.staggerDelay(1),
                child: _PlaceField(
                  label: l10n.toLabel,
                  icon: Icons.flag,
                  value: to?.station.name.of(lang),
                  subtitle: to?.governorate.name.of(lang),
                  englishOnly:
                      lang == 'ar' &&
                      to != null &&
                      !to.station.name.values.containsKey('ar'),
                  source: to?.station.source.json,
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: false),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Reveal(
                delay: MotionTokens.staggerDelay(2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(l10n.leaveAt, style: context.text.headlineSmall),
                    OptionTile(
                      label: l10n.leaveNow,
                      icon: Icons.bolt,
                      selected: minute == null,
                      onTap: () => setState(() => _minuteOfDay = null),
                    ),
                    OptionTile(
                      label: minute == null
                          ? l10n.chooseTime
                          : '${l10n.chooseTime}: ${formatClock(minute)}',
                      icon: Icons.schedule,
                      selected: minute != null,
                      onTap: _pickTime,
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.safeTripMode),
                subtitle: Text(l10n.safeTripModeHint),
                value: _safeTripMode,
                onChanged: (value) => setState(() => _safeTripMode = value),
              ),
              const SizedBox(height: AppSpacing.xl),
              Reveal(
                delay: MotionTokens.staggerDelay(3),
                child: BigButton(
                  label: l10n.searchTrips,
                  icon: Icons.search,
                  onPressed: () => unawaited(_search(from, to)),
                ),
              ),
            ],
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
    this.subtitle,
    this.source,
    this.englishOnly = false,
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final String? subtitle;
  final String? source;
  final bool englishOnly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    final muted = context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      label: label,
      child: BorderedCard(
        onTap: onTap,
        hardShadow: true,
        child: Row(
          spacing: 12,
          children: [
            Icon(icon, size: 28),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.text.bodyMedium?.copyWith(color: muted),
                  ),
                  Text(
                    hasValue ? stationDisplayName(context, value!) : hint,
                    style: context.text.titleMedium?.copyWith(
                      color: hasValue ? null : muted,
                    ),
                  ),
                  if (hasValue && englishOnly)
                    Text(
                      context.l10n.stationEnglishOnly,
                      style: context.text.labelSmall?.copyWith(color: muted),
                    ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: context.text.bodyMedium?.copyWith(color: muted),
                    ),
                  if (source != null) DataSourceBadge(source: source!),
                ],
              ),
            ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}
