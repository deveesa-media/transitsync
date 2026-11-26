import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/models/preferred_place.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';

/// What the passenger picked: a place and the governorate it belongs to.
class PlaceSelection {
  const PlaceSelection({required this.governorate, required this.station});

  final Governorate governorate;
  final Station station;
}

Future<PreferredPlace?> showPreferredPlacePicker(BuildContext context) async {
  final selection = await showModalBottomSheet<PlaceSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const PlacePickerSheet(),
  );
  return selection == null
      ? null
      : PreferredPlace.fromStation(selection.station);
}

/// Two steps in one sheet: choose the governorate (27, searchable in any
/// language), then choose a place inside it.
class PlacePickerSheet extends ConsumerStatefulWidget {
  const PlacePickerSheet({super.key});

  @override
  ConsumerState<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<PlacePickerSheet> {
  Governorate? _governorate;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.8;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final governorate = _governorate;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: height,
        child: governorate == null
            ? _GovernorateStep(
                query: _query,
                onQueryChanged: (value) => setState(() => _query = value),
                onPicked: (value) => setState(() {
                  _governorate = value;
                  _query = '';
                }),
              )
            : _StationStep(
                governorate: governorate,
                query: _query,
                onQueryChanged: (value) => setState(() => _query = value),
                onBack: () => setState(() {
                  _governorate = null;
                  _query = '';
                }),
              ),
      ),
    );
  }
}

class _GovernorateStep extends ConsumerWidget {
  const _GovernorateStep({
    required this.query,
    required this.onQueryChanged,
    required this.onPicked,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<Governorate> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final normalized = query.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Text(l10n.chooseGovernorate, style: context.text.headlineSmall),
              TextField(
                onChanged: onQueryChanged,
                decoration: appInputDecoration(
                  context,
                  l10n.searchHint,
                ).copyWith(prefixIcon: const Icon(Icons.search)),
              ),
            ],
          ),
        ),
        Expanded(
          child: AsyncView<List<Governorate>>(
            value: ref.watch(governoratesProvider),
            onRetry: () => ref.invalidate(governoratesProvider),
            builder: (all) {
              // Search in every language, so "Tanta" and "طنطا" both work.
              final matches = normalized.isEmpty
                  ? all
                  : all
                        .where(
                          (g) => g.name.values.values.any(
                            (name) => name.toLowerCase().contains(normalized),
                          ),
                        )
                        .toList();
              return ListView.separated(
                itemCount: matches.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final item = matches[index];
                  return ListTile(
                    minTileHeight: 60,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    title: Text(
                      item.name.of(lang),
                      style: context.text.titleMedium,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onPicked(item),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StationStep extends ConsumerWidget {
  const _StationStep({
    required this.governorate,
    required this.query,
    required this.onQueryChanged,
    required this.onBack,
  });

  final Governorate governorate;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final normalized = query.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              IconButton(
                tooltip: l10n.chooseGovernorate,
                iconSize: 28,
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  l10n.placesIn(governorate.name.of(lang)),
                  style: context.text.headlineSmall,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: TextField(
            onChanged: onQueryChanged,
            decoration: appInputDecoration(
              context,
              l10n.searchHint,
            ).copyWith(prefixIcon: const Icon(Icons.search)),
          ),
        ),
        Expanded(
          child: AsyncView<List<Station>>(
            value: ref.watch(stationsProvider),
            onRetry: () => ref.invalidate(stationsProvider),
            builder: (all) {
              // Search in every language, then list A to Z in the app language.
              final stations =
                  all
                      .where((s) => s.governorateId == governorate.id)
                      .where(
                        (s) =>
                            normalized.isEmpty ||
                            s.name.values.values.any(
                              (name) => name.toLowerCase().contains(normalized),
                            ),
                      )
                      .toList()
                    ..sort(
                      (a, b) => a.name.of(lang).compareTo(b.name.of(lang)),
                    );
              return ListView.separated(
                itemCount: stations.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final station = stations[index];
                  final onMetro = station.metroLines.isNotEmpty;
                  return ListTile(
                    minTileHeight: 60,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    leading: Icon(
                      onMetro ? Icons.directions_subway : Icons.place_outlined,
                    ),
                    title: StationNameLabel(
                      name: station.name.of(lang),
                      englishOnly:
                          lang == 'ar' &&
                          !station.name.values.containsKey('ar'),
                      style: context.text.titleMedium,
                    ),
                    subtitle: onMetro
                        ? Text(
                            '${TransitMode.metro.label(l10n)} · '
                            '${station.metroLines.join(' · ')}',
                          )
                        : null,
                    trailing: DataSourceBadge(source: station.source.json),
                    onTap: () => Navigator.of(context).pop(
                      PlaceSelection(
                        governorate: governorate,
                        station: station,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
