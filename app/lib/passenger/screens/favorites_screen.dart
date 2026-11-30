import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/local_transit_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/backend_trip_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final favorites = ref.watch(favoritesProvider);
    final trips = favorites.trips;
    final isEmpty =
        trips.isEmpty &&
        favorites.stationIds.isEmpty &&
        favorites.lineIds.isEmpty;

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.favoritesTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BorderedCard(
                          child: Text(
                            context.langCode == 'ar'
                                ? 'مفيش مفضلات لسه'
                                : 'No favorites yet',
                            style: context.text.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton.icon(
                          onPressed: () => context.push('/nearby'),
                          icon: const Icon(Icons.explore_outlined),
                          label: Text(
                            context.langCode == 'ar'
                                ? 'استكشف المحطات'
                                : 'Explore stations',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    for (final id in favorites.stationIds)
                      ListTile(
                        leading: const Icon(Icons.train_outlined),
                        title: Text(id),
                        trailing: IconButton(
                          tooltip: l10n.deleteItem,
                          onPressed: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleStation(id),
                          icon: const Icon(Icons.star),
                        ),
                      ),
                    for (final id in favorites.lineIds)
                      ListTile(
                        leading: const Icon(Icons.route_outlined),
                        title: Text(id),
                        trailing: IconButton(
                          tooltip: l10n.deleteItem,
                          onPressed: () =>
                              ref.read(favoritesProvider.notifier).toggleLine(id),
                          icon: const Icon(Icons.star),
                        ),
                      ),
                    for (final trip in trips) ...[
                      BackendTripCard(trip: trip),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
