import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../data/real_stations.dart';
import '../admin_strings.dart';
import '../stations_provider.dart';
import '../widgets/admin_page.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(adminStationsProvider);
    final strings = AdminStrings.of(context);
    return AdminPage(
      title: strings.overview,
      children: [
        stations.when(
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.train_outlined,
                      label: strings.realStationCount(items.length),
                      value: '${items.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.people_outline,
                      label: strings.users,
                      value: '0',
                    ),
                  ),
                ],
              ),
              Text(
                strings.linesSection,
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              for (final line in realMetroLines)
                BorderedCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.train_outlined),
                    title: Text(strings.lineName(line.id)),
                    trailing: Text(
                      strings.stationCount(
                        items
                            .where((station) => station.lineId == line.id)
                            .length,
                      ),
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(strings.couldNotLoadStationData),
        ),
      ],
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  const _OverviewStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => BorderedCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Icon(icon, color: context.colors.primary),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
        Text(
          value,
          style: context.text.headlineSmall?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
      ],
    ),
  );
}
