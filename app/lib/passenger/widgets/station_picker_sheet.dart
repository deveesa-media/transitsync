import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/station_name_label.dart';

/// Bottom sheet with every station in one simple list.
class StationPickerSheet extends ConsumerStatefulWidget {
  const StationPickerSheet({super.key});

  @override
  ConsumerState<StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends ConsumerState<StationPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lang = context.langCode;
    final normalized = _query.trim().toLowerCase();
    return LayoutBuilder(
      builder: (context, constraints) {
        final desiredHeight = MediaQuery.sizeOf(context).height * 0.7;
        final height = constraints.hasBoundedHeight
            ? desiredHeight.clamp(0.0, constraints.maxHeight).toDouble()
            : desiredHeight;
        return SizedBox(
          height: height,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: appInputDecoration(
                    context,
                    context.l10n.searchHint,
                  ).copyWith(prefixIcon: const Icon(Icons.search)),
                ),
              ),
              Expanded(
                child: AsyncView<List<Station>>(
                  value: ref.watch(stationsProvider),
                  onRetry: () => ref.invalidate(stationsProvider),
                  builder: (allStations) {
                    final stations =
                        allStations
                            .where(
                              (station) =>
                                  normalized.isEmpty ||
                                  station.name.values.values.any(
                                    (name) =>
                                        name.toLowerCase().contains(normalized),
                                  ),
                            )
                            .toList()
                          ..sort(
                            (a, b) =>
                                a.name.of(lang).compareTo(b.name.of(lang)),
                          );
                    return ListView.separated(
                      itemCount: stations.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        return ListTile(
                          minTileHeight: 64,
                          leading: const Icon(Icons.place_outlined),
                          title: StationNameLabel(
                            name: station.name.of(lang),
                            englishOnly:
                                lang == 'ar' &&
                                !station.name.values.containsKey('ar'),
                            style: context.text.titleMedium,
                          ),
                          onTap: () => Navigator.of(context).pop(station),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
