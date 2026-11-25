import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/option_tile.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/place_picker_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialFrom});

  final PlaceSelection? initialFrom;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  PlaceSelection? _from;
  PlaceSelection? _to;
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

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
  });

  Future<void> _search() async {
    final from = _from;
    final to = _to;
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
            fromName: from.station.name.of(context.langCode),
            toName: to.station.name.of(context.langCode),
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
      },
    );
    unawaited(context.push(uri.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final minute = _minuteOfDay;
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
                  value: _from?.station.name.of(lang),
                  subtitle: _from?.governorate.name.of(lang),
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: true),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton.filledTonal(
                  tooltip: l10n.swapPlaces,
                  iconSize: 28,
                  onPressed: _swap,
                  icon: const Icon(Icons.swap_vert),
                ),
              ),
              Reveal(
                delay: const Duration(milliseconds: 100),
                child: _PlaceField(
                  label: l10n.toLabel,
                  icon: Icons.flag,
                  value: _to?.station.name.of(lang),
                  subtitle: _to?.governorate.name.of(lang),
                  hint: l10n.chooseStation,
                  onTap: () => _pick(isFrom: false),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Reveal(
                delay: const Duration(milliseconds: 200),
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
              const SizedBox(height: AppSpacing.xl),
              Reveal(
                delay: const Duration(milliseconds: 300),
                child: BigButton(
                  label: l10n.searchTrips,
                  icon: Icons.search,
                  onPressed: () => unawaited(_search()),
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
                    value ?? hint,
                    style: context.text.titleMedium?.copyWith(
                      color: hasValue ? null : muted,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: context.text.bodyMedium?.copyWith(color: muted),
                    ),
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
