import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../firestore_admin_provider.dart';
import '../widgets/admin_page.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(firestoreAdminStationsProvider);
    final lines = ref.watch(firestoreAdminLinesProvider);
    final l10n = context.l10n;

    return AdminPage(
      title: l10n.navOverview,
      children: [
        Text(
          l10n.adminStationsLabel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        stations.when(
          data: (items) => Text('${items.length}'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(
            'Could not load stations: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.navLines, style: Theme.of(context).textTheme.titleLarge),
        lines.when(
          data: (items) => items.isEmpty
              ? Text(l10n.navLines)
              : Column(
                  children: [
                    for (final line in items)
                      BorderedCard(
                        key: ValueKey<String>('overview_line_${line.id}'),
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(line.name),
                          subtitle: Text(line.mode),
                          trailing: Text(
                            stations.asData?.value
                                    .where(
                                      (station) =>
                                          station.lineId == line.id ||
                                          station.lineIds?.contains(line.id) ==
                                              true,
                                    )
                                    .length
                                    .toString() ??
                                '-',
                          ),
                        ),
                      ),
                  ],
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(
            'Could not load lines: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    );
  }
}
