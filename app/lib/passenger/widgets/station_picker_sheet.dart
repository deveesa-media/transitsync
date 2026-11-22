import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';

/// Bottom sheet with every station in one simple list.
class StationPickerSheet extends ConsumerWidget {
  const StationPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = context.langCode;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: AsyncView<List<Station>>(
        value: ref.watch(stationsProvider),
        onRetry: () => ref.invalidate(stationsProvider),
        builder: (stations) => ListView.separated(
          itemCount: stations.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final station = stations[index];
            return ListTile(
              minTileHeight: 64,
              leading: const Icon(Icons.place_outlined),
              title: Text(
                station.name.of(lang),
                style: context.text.titleMedium,
              ),
              onTap: () => Navigator.of(context).pop(station),
            );
          },
        ),
      ),
    );
  }
}
