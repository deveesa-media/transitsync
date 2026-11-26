import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/preferred_place.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/logo_mark.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _searchToPlace(BuildContext context, PreferredPlace place) {
    context.push(
      Uri(path: '/search', queryParameters: {'to': place.stationId}).toString(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final places = ref.watch(placesProvider);
    final routes = ref.watch(savedRoutesProvider);
    final recent = ref.watch(recentTripsProvider);
    final favorites = ref.watch(favoritesProvider);
    final datasetState = ref.watch(transitDatasetProvider);
    final dataset = switch (datasetState) {
      AsyncData(:final value) => value,
      _ => null,
    };

    final quickPlaces = <({String label, PreferredPlace place, IconData icon})>[
      if (settings.homePlace != null)
        (
          label: l10n.homePlace,
          place: settings.homePlace!,
          icon: Icons.home_outlined,
        ),
      if (settings.workPlace != null)
        (
          label: l10n.workPlace,
          place: settings.workPlace!,
          icon: Icons.work_outline,
        ),
      for (final place in places.take(3))
        (label: place.name, place: place.place, icon: Icons.place_outlined),
    ];

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LogoMark(),
                ),
                BorderedCard(
                  color: context.colors.primary,
                  hardShadow: true,
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Icon(
                        Icons.route,
                        size: 44,
                        color: context.colors.onPrimary,
                      ),
                      Expanded(
                        child: Text(
                          l10n.homeGreeting,
                          style: context.text.headlineMedium?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.search),
                  label: Text(l10n.whereTo),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/nearby'),
                  icon: const Icon(Icons.near_me_outlined),
                  label: Text(l10n.nearestStationButton),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/meeting-point'),
                  icon: const Icon(Icons.people_outline),
                  label: Text(l10n.meetingPointTitle),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/map'),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.exploreMap),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/impact'),
                  icon: const Icon(Icons.eco_outlined),
                  label: Text(l10n.carbonImpactTitle),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/fake-call'),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(l10n.fakeCallButton),
                ),
                _Section(
                  title: l10n.savedPlacesTitle,
                  trailing: _openSaved(context, l10n.savedItemsTitle),
                  children: [
                    if (quickPlaces.isEmpty)
                      Text(l10n.emptySavedPlaces)
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth >= 600
                              ? (constraints.maxWidth - AppSpacing.md) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.md,
                            children: [
                              for (final quickPlace in quickPlaces)
                                SizedBox(
                                  width: width,
                                  child: _QuickPlaceCard(
                                    label: quickPlace.label,
                                    place: quickPlace.place,
                                    icon: quickPlace.icon,
                                    unavailable:
                                        dataset != null &&
                                        dataset.station(
                                              quickPlace.place.stationId,
                                            ) ==
                                            null,
                                    onTap:
                                        dataset != null &&
                                            dataset.station(
                                                  quickPlace.place.stationId,
                                                ) ==
                                                null
                                        ? null
                                        : () => _searchToPlace(
                                            context,
                                            quickPlace.place,
                                          ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                _Section(
                  title: l10n.recentTripsTitle,
                  trailing: _openSaved(context, l10n.savedItemsTitle),
                  children: [
                    if (recent.isEmpty)
                      Text(l10n.emptyRecentTrips)
                    else
                      AsyncView<TransitDataset>(
                        value: ref.watch(transitDatasetProvider),
                        onRetry: () => ref.invalidate(transitDatasetProvider),
                        builder: (dataset) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.sm,
                          children: [
                            for (final trip in recent.take(3))
                              _RecentTripCard(
                                trip: trip,
                                fromSource: dataset
                                    .station(trip.fromId)
                                    ?.source
                                    .json,
                                toSource: dataset
                                    .station(trip.toId)
                                    ?.source
                                    .json,
                                unavailable:
                                    dataset.station(trip.fromId) == null ||
                                    dataset.station(trip.toId) == null,
                                onTap:
                                    dataset.station(trip.fromId) == null ||
                                        dataset.station(trip.toId) == null
                                    ? null
                                    : () => context.push(
                                        Uri(
                                          path: '/results',
                                          queryParameters: {
                                            'from': trip.fromId,
                                            'to': trip.toId,
                                          },
                                        ).toString(),
                                      ),
                              ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/feedback'),
                          icon: const Icon(Icons.rate_review_outlined),
                          label: Text(l10n.feedbackOpenForm),
                        ),
                      ),
                  ],
                ),
                _Section(
                  title: l10n.favoritesTitle,
                  trailing: _openSaved(context, l10n.savedItemsTitle),
                  children: [
                    if (favorites.stationIds.isEmpty &&
                        favorites.lineIds.isEmpty)
                      Text(l10n.emptyFavorites)
                    else
                      AsyncView<TransitDataset>(
                        value: ref.watch(transitDatasetProvider),
                        onRetry: () => ref.invalidate(transitDatasetProvider),
                        builder: (dataset) => _FavoriteCards(
                          dataset: dataset,
                          stationIds: favorites.stationIds,
                          lineIds: favorites.lineIds,
                        ),
                      ),
                  ],
                ),
                _Section(
                  title: l10n.savedRoutesTitle,
                  trailing: _openSaved(context, l10n.savedItemsTitle),
                  children: [
                    if (routes.isEmpty)
                      Text(l10n.emptySavedRoutes)
                    else
                      for (final route in routes.take(3))
                        _SavedRouteCard(
                          route: route,
                          unavailable:
                              dataset != null &&
                              (dataset.station(route.fromId) == null ||
                                  dataset.station(route.toId) == null),
                          onTap: () => context.push(
                            '/trip/${Uri.encodeComponent(route.trip.id)}',
                            extra: route,
                          ),
                        ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(l10n.settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _openSaved(BuildContext context, String label) =>
      TextButton(onPressed: () => context.push('/saved'), child: Text(label));
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Row(
        children: [
          Expanded(child: Text(title, style: context.text.titleLarge)),
          ?trailing,
        ],
      ),
      ...children,
    ],
  );
}

class _QuickPlaceCard extends StatelessWidget {
  const _QuickPlaceCard({
    required this.label,
    required this.place,
    required this.icon,
    required this.unavailable,
    required this.onTap,
  });

  final String label;
  final PreferredPlace place;
  final IconData icon;
  final bool unavailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '$label, ${place.nameFor(context.langCode)}'
        '${unavailable ? ', ${context.l10n.savedItemUnavailable}' : ''}',
    child: BorderedCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Icon(icon, size: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                Text(
                  unavailable
                      ? context.l10n.savedItemUnavailable
                      : place.nameFor(context.langCode),
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          DataSourceBadge(source: place.source.json),
        ],
      ),
    ),
  );
}

class _RecentTripCard extends StatelessWidget {
  const _RecentTripCard({
    required this.trip,
    required this.fromSource,
    required this.toSource,
    required this.unavailable,
    required this.onTap,
  });

  final RecentTrip trip;
  final String? fromSource;
  final String? toSource;
  final bool unavailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => BorderedCard(
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        const Icon(Icons.history),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                '${trip.fromName} → ${trip.toName}',
                style: context.text.titleMedium,
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  if (unavailable)
                    Text(
                      context.l10n.savedItemUnavailable,
                      style: context.text.bodySmall,
                    ),
                  DataSourceBadge(source: fromSource ?? 'unknown'),
                  DataSourceBadge(source: toSource ?? 'unknown'),
                ],
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}

class _FavoriteCards extends StatelessWidget {
  const _FavoriteCards({
    required this.dataset,
    required this.stationIds,
    required this.lineIds,
  });

  final TransitDataset dataset;
  final Set<String> stationIds;
  final Set<String> lineIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children = <Widget>[
      for (final id in stationIds.take(4))
        if (dataset.station(id) case final station?)
          BorderedCard(
            onTap: () => context.push(
              Uri(
                path: '/map',
                queryParameters: {'station': station.id},
              ).toString(),
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                const Icon(Icons.place_outlined),
                Expanded(
                  child: StationNameLabel(
                    name: station.name(context.langCode),
                    englishOnly:
                        context.langCode == 'ar' && station.nameAr.isEmpty,
                    style: context.text.titleMedium,
                  ),
                ),
                DataSourceBadge(source: station.source.json),
              ],
            ),
          )
        else
          BorderedCard(
            child: Row(
              spacing: AppSpacing.md,
              children: [
                const Icon(Icons.place_outlined),
                Expanded(child: Text(l10n.savedItemUnavailable)),
              ],
            ),
          ),
      for (final id in lineIds.take(4))
        if (dataset.line(id) case final line?)
          BorderedCard(
            onTap: () => context.push('/map'),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                const Icon(Icons.route_outlined),
                Expanded(
                  child: Text(
                    line.name(context.langCode),
                    style: context.text.titleMedium,
                  ),
                ),
                DataSourceBadge(source: line.source.json),
              ],
            ),
          )
        else
          BorderedCard(
            child: Row(
              spacing: AppSpacing.md,
              children: [
                const Icon(Icons.route_outlined),
                Expanded(child: Text(l10n.savedItemUnavailable)),
              ],
            ),
          ),
    ];
    return children.isEmpty
        ? Text(l10n.emptyFavorites)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: children,
          );
  }
}

class _SavedRouteCard extends StatelessWidget {
  const _SavedRouteCard({
    required this.route,
    required this.unavailable,
    required this.onTap,
  });

  final SavedRoute route;
  final bool unavailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BorderedCard(
    onTap: onTap,
    child: Row(
      spacing: AppSpacing.md,
      children: [
        const Icon(Icons.bookmark_outline),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${route.fromName} → ${route.toName}',
                style: context.text.titleMedium,
              ),
              if (unavailable)
                Text(
                  context.l10n.savedItemUnavailable,
                  style: context.text.bodySmall,
                ),
            ],
          ),
        ),
        DataSourceBadge(source: route.source),
      ],
    ),
  );
}
