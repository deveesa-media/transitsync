import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/network.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/option_tile.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/station_picker_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Station? _from;
  Station? _to;
  int? _minuteOfDay; // null = leave now

  Future<void> _pick({required bool isFrom}) async {
    final station = await showModalBottomSheet<Station>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const StationPickerSheet(),
    );
    if (station == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = station;
      } else {
        _to = station;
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

  void _search() {
    final from = _from;
    final to = _to;
    if (from == null || to == null || from.id == to.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.chooseBothPlaces)),
      );
      return;
    }
    final uri = Uri(
      path: '/results',
      queryParameters: {
        'from': from.id,
        'to': to.id,
        if (_minuteOfDay != null) 'at': '$_minuteOfDay',
      },
    );
    context.push(uri.toString());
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
              _PlaceField(
                label: l10n.fromLabel,
                icon: Icons.trip_origin,
                value: _from?.name.of(lang),
                hint: l10n.chooseStation,
                onTap: () => _pick(isFrom: true),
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
              _PlaceField(
                label: l10n.toLabel,
                icon: Icons.flag,
                value: _to?.name.of(lang),
                hint: l10n.chooseStation,
                onTap: () => _pick(isFrom: false),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.leaveAt, style: context.text.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              OptionTile(
                label: l10n.leaveNow,
                icon: Icons.bolt,
                selected: minute == null,
                onTap: () => setState(() => _minuteOfDay = null),
              ),
              const SizedBox(height: AppSpacing.sm),
              OptionTile(
                label: minute == null
                    ? l10n.chooseTime
                    : '${l10n.chooseTime}: ${formatClock(minute)}',
                icon: Icons.schedule,
                selected: minute != null,
                onTap: _pickTime,
              ),
              const SizedBox(height: AppSpacing.xl),
              BigButton(
                label: l10n.searchTrips,
                icon: Icons.search,
                onPressed: _search,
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
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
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
                    style: context.text.bodyMedium
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  Text(
                    value ?? hint,
                    style: context.text.titleMedium?.copyWith(
                      color: hasValue ? null : context.colors.onSurfaceVariant,
                    ),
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
