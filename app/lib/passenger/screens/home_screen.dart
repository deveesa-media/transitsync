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
import '../../theme/app_theme.dart';
import 'meeting_point_screen.dart';
import 'my_impact_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _searchToPlace(BuildContext context, PreferredPlace place) {
    context.push(
      Uri(path: '/search', queryParameters: {'to': place.stationId}).toString(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final places = ref.watch(placesProvider);
    final routes = ref.watch(savedRoutesProvider);
    final recent = ref.watch(recentTripsProvider);
    final favorites = ref.watch(favoritesProvider);
    final datasetState = ref.watch(transitDatasetProvider);
    final localDatasetState = ref.watch(localTransitDatasetProvider);
    final nearestStationsState = ref.watch(homeNearestStationsProvider);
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
      backgroundColor: isDark ? AppColors.scaffoldDark : null,
      body: SafeArea(
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const _HomeHeader(),
                SizedBox(
                  height: 52,
                  child: BorderedCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onTap: () => context.push('/search'),
                    child: Row(
                      spacing: 12,
                      children: [
                        const Icon(Icons.search, color: AppColors.primary),
                        Expanded(
                          child: Text(
                            l10n.homeGreeting,
                            style: context.text.titleLarge?.copyWith(
                              color: _homeCardTitleColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _HomeSearchButtons(
                  onChooseFrom: () => context.push('/search'),
                  onChooseTo: () => context.push('/search'),
                ),
                SizedBox(
                  height: 48,
                  child: BorderedCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    onTap: () => context.push('/nearby'),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.near_me_outlined,
                          color: _homeCardTitleColor(context),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.nearestStationButton,
                          style: TextStyle(
                            color: _homeCardTitleColor(context),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _Section(
                  title: l10n.homeLinesTitle,
                  children: [
                    localDatasetState.when(
                      data: (localDataset) => _HomeLineCards(
                        lines: localDataset.lines,
                        onTap: () => context.push('/map'),
                        emptyMessage: l10n.homeNoLinesAvailable,
                        emptyActionLabel: l10n.exploreMap,
                        onEmptyPressed: () => context.push('/map'),
                      ),
                      loading: () => const _HomeLoading(),
                      error: (error, stackTrace) => _HomeLineCards(
                        lines: const [],
                        onTap: () => context.push('/map'),
                        emptyMessage: l10n.errorBody,
                        emptyActionLabel: l10n.retry,
                        onEmptyPressed: () =>
                            ref.invalidate(localTransitDatasetProvider),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: l10n.homeNearestTitle,
                  children: [
                    nearestStationsState.when(
                      data: (stations) => _HomeStationCards(
                        stations: stations,
                        onStationTap: (station) => context.push(
                          Uri(
                            path: '/map',
                            queryParameters: {'station': station.id},
                          ).toString(),
                        ),
                        emptyMessage: l10n.mapNoStations,
                        emptyActionLabel: l10n.retry,
                        onEmptyPressed: () =>
                            ref.invalidate(homeNearestStationsProvider),
                      ),
                      loading: () => const _HomeLoading(),
                      error: (error, stackTrace) => _HomeStationCards(
                        stations: const [],
                        onStationTap: (station) => context.push(
                          Uri(
                            path: '/map',
                            queryParameters: {'station': station.id},
                          ).toString(),
                        ),
                        emptyMessage: l10n.errorBody,
                        emptyActionLabel: l10n.retry,
                        onEmptyPressed: () =>
                            ref.invalidate(homeNearestStationsProvider),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: l10n.savedPlacesTitle,
                  trailing: _openSaved(context, l10n.savedItemsTitle),
                  children: [
                    if (quickPlaces.isEmpty)
                      Text(
                        l10n.emptySavedPlaces,
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.mutedOnScaffoldDark
                              : AppColors.mutedOnCard,
                        ),
                      )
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
                  trailing: TextButton(
                    onPressed: () => context.push('/search'),
                    child: Text(l10n.whereTo),
                  ),
                  children: [
                    if (recent.isEmpty)
                      Text(
                        l10n.emptyRecentTrips,
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.mutedOnScaffoldDark
                              : AppColors.mutedOnCard,
                        ),
                      )
                    else
                      AsyncView<TransitDataset>(
                        value: datasetState,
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
                                          path: '/search/results',
                                          queryParameters: {
                                            'from': trip.fromId,
                                            'to': trip.toId,
                                          },
                                        ).toString(),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    OutlinedButton.icon(
                      key: const ValueKey('home-rate-trip'),
                      onPressed: () => context.push('/settings/feedback'),
                      icon: const Icon(Icons.rate_review_outlined),
                      label: Text(l10n.feedbackOpenForm),
                    ),
                  ],
                ),
                _Section(
                  title: l10n.favoritesTitle,
                  children: [
                    if (favorites.stationIds.isEmpty &&
                        favorites.lineIds.isEmpty)
                      _EmptyHomeSection(
                        message: l10n.emptyFavorites,
                        actionLabel: l10n.exploreMap,
                        onPressed: () => context.push('/map'),
                      )
                    else
                      AsyncView<TransitDataset>(
                        value: datasetState,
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
                  children: [
                    if (routes.isEmpty)
                      _EmptyHomeSection(
                        message: l10n.emptySavedRoutes,
                        actionLabel: l10n.whereTo,
                        onPressed: () => context.push('/search'),
                      )
                    else
                      for (final route in routes.take(3))
                        _SavedRouteCard(
                          route: route,
                          unavailable:
                              dataset != null &&
                              (dataset.station(route.fromId) == null ||
                                  dataset.station(route.toId) == null),
                          onTap: () => context.push(
                            '/search/trip/${Uri.encodeComponent(route.trip.id)}',
                            extra: route,
                          ),
                        ),
                  ],
                ),
                OutlinedButton.icon(
                  key: const ValueKey('home-explore-map'),
                  onPressed: () => context.push('/map'),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.exploreMap),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('home-meeting-point'),
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const MeetingPointScreen(),
                        ),
                      ),
                  icon: const Icon(Icons.people_outline),
                  label: Text(l10n.meetingPointTitle),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('home-my-impact'),
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const MyImpactScreen(),
                        ),
                      ),
                  icon: const Icon(Icons.eco_outlined),
                  label: Text(l10n.carbonImpactTitle),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/fake-call'),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(l10n.fakeCallButton),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const LogoMark(showName: false, size: 40),
      const SizedBox(width: 12),
      Flexible(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'TransitSync',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppColors.tealColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _HomeSearchButtons extends StatelessWidget {
  const _HomeSearchButtons({
    required this.onChooseFrom,
    required this.onChooseTo,
  });

  final VoidCallback onChooseFrom;
  final VoidCallback onChooseTo;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 56,
          child: BorderedCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: onChooseFrom,
            child: Center(
              child: Text(
                context.l10n.homeFromPrompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _homeCardTitleColor(context),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: SizedBox(
          height: 56,
          child: BorderedCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: onChooseTo,
            child: Center(
              child: Text(
                context.l10n.homeToPrompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _homeCardTitleColor(context),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}

class _HomeLineCards extends StatelessWidget {
  const _HomeLineCards({
    required this.lines,
    required this.onTap,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyPressed,
  });

  final List<TransitLine> lines;
  final VoidCallback onTap;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyPressed;

  @override
  Widget build(BuildContext context) {
    final itemCount = lines.isEmpty ? 2 : lines.length + 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (lines.isEmpty) {
                return _HomeNoDataCard(
                  key: ValueKey('home-line-empty-$index'),
                  width: 160,
                  height: 110,
                );
              }
              if (index == 0) {
                return _HomeFeaturedLineCard(
                  key: const ValueKey('home-featured-line-dahlaou'),
                  title: 'Dahlaou - New Market',
                  stationCount: '35 stations',
                  onTap: onTap,
                );
              }
              if (index == 1) {
                return _HomeFeaturedLineCard(
                  key: const ValueKey('home-featured-line-shara'),
                  title: 'Shara El Kheima - El Ateeb',
                  stationCount: '20 stations',
                  onTap: onTap,
                );
              }
              return SizedBox(
                width: 160,
                height: 110,
                child: _HomeLineCard(line: lines[index - 2], onTap: onTap),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(width: 8),
          ),
        ),
        if (lines.isEmpty) ...[
          const SizedBox(height: 12),
          _EmptyHomeSection(
            message: emptyMessage,
            actionLabel: emptyActionLabel,
            onPressed: onEmptyPressed,
          ),
        ],
      ],
    );
  }
}

class _HomeFeaturedLineCard extends StatelessWidget {
  const _HomeFeaturedLineCard({
    super.key,
    required this.title,
    required this.stationCount,
    required this.onTap,
  });

  final String title;
  final String stationCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 160,
    height: 110,
    child: BorderedCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _homeCardTitleColor(context),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stationCount,
            style: TextStyle(
              color: _homeCardSubtitleColor(context),
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}

class _HomeStationCards extends StatelessWidget {
  const _HomeStationCards({
    required this.stations,
    required this.onStationTap,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyPressed,
  });

  final List<TransitStation> stations;
  final ValueChanged<TransitStation> onStationTap;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyPressed;

  @override
  Widget build(BuildContext context) {
    final itemCount = stations.length < 4 ? 4 : stations.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (var index = 0; index < itemCount; index++)
          if (index < stations.length)
            _HomeStationCard(
              station: stations[index],
              onTap: () => onStationTap(stations[index]),
            )
          else
            _HomeNoDataCard(
              key: ValueKey('home-nearest-empty-$index'),
              height: 54,
            ),
        if (stations.isEmpty)
          _EmptyHomeSection(
            message: emptyMessage,
            actionLabel: emptyActionLabel,
            onPressed: onEmptyPressed,
          ),
      ],
    );
  }
}

class _HomeNoDataCard extends StatelessWidget {
  const _HomeNoDataCard({super.key, this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: BorderedCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: Text(
            context.l10n.noData,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _homeCardTitleColor(context),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHomeSection extends StatelessWidget {
  const _EmptyHomeSection({
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        message,
        style: context.text.bodyMedium?.copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.mutedOnScaffoldDark
              : AppColors.mutedOnCard,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 12),
      TextButton(onPressed: onPressed, child: Text(actionLabel)),
    ],
  );
}

class _HomeLineCard extends StatelessWidget {
  const _HomeLineCard({required this.line, required this.onTap});

  final TransitLine line;
  final VoidCallback onTap;

  Color get _color => switch (line.transportType) {
    TransportType.metro => const Color(0xFFE53935),
    TransportType.train => AppColors.primary,
    TransportType.monorail => const Color(0xFF7E57C2),
    TransportType.electricTrain => const Color(0xFF2E7D32),
    TransportType.brt => const Color(0xFF1976D2),
    TransportType.tram => const Color(0xFFFBC02D),
    TransportType.bus => AppColors.primary,
    TransportType.microbus => AppColors.tealColor,
    TransportType.ferry => Colors.cyan,
  };

  @override
  Widget build(BuildContext context) {
    final nameParts = line.name(context.langCode).split(':');
    final lineTitle = nameParts.first.trim();
    final routeName = nameParts.length > 1
        ? nameParts.skip(1).join(':').trim()
        : '';
    return SizedBox(
      width: 160,
      height: 110,
      child: BorderedCard(
        key: ValueKey('home-line-${line.id}'),
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    lineTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _homeCardTitleColor(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
            if (routeName.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                routeName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _homeCardBodyColor(context),
                  fontSize: 14,
                  height: 1.25,
                ),
              ),
            ],
            const SizedBox(height: 2),
            Text(
              context.l10n.mapStationCount(line.stationIds.length),
              style: TextStyle(
                color: _homeCardSubtitleColor(context),
                fontSize: 14,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeStationCard extends StatelessWidget {
  const _HomeStationCard({required this.station, required this.onTap});

  final TransitStation station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    width: double.infinity,
    child: BorderedCard(
      key: ValueKey('home-nearest-${station.id}'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.train_outlined, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  station.nameAr,
                  style: TextStyle(
                    color: _homeCardTitleColor(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 0),
                Text(
                  station.nameEn,
                  style: TextStyle(
                    color: _homeCardSubtitleColor(context),
                    fontSize: 14,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 20,
            color: _homeCardTitleColor(context),
          ),
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).colorScheme.onSurface
                        : AppColors.tealColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (trailing != null) const SizedBox(width: 12),
              ?trailing,
            ],
          ),
          ...children,
        ],
      ),
    );
  }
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
                Text(
                  label,
                  style: context.text.titleMedium?.copyWith(
                    color: _homeCardTitleColor(context),
                  ),
                ),
                Text(
                  unavailable
                      ? context.l10n.savedItemUnavailable
                      : place.nameFor(context.langCode),
                  style: context.text.bodyMedium?.copyWith(
                    color: _homeCardSubtitleColor(context),
                  ),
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
                style: context.text.titleMedium?.copyWith(
                  color: _homeCardTitleColor(context),
                ),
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
                    name: station.nameAr,
                    englishName: station.nameEn,
                    englishOnly: false,
                    style: context.text.titleMedium?.copyWith(
                      color: _homeCardTitleColor(context),
                    ),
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
                    style: context.text.titleMedium?.copyWith(
                      color: _homeCardTitleColor(context),
                    ),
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
        ? Text(
            l10n.emptyFavorites,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.mutedOnScaffoldDark
                  : AppColors.mutedOnCard,
            ),
          )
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
                style: context.text.titleMedium?.copyWith(
                  color: _homeCardTitleColor(context),
                ),
              ),
              if (unavailable)
                Text(
                  context.l10n.savedItemUnavailable,
                  style: context.text.bodySmall?.copyWith(
                    color: _homeCardSubtitleColor(context),
                  ),
                ),
            ],
          ),
        ),
        DataSourceBadge(source: route.source),
      ],
    ),
  );
}

Color _homeCardTitleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.textOnCardDark
    : AppColors.textOnCard;

Color _homeCardBodyColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.bodyOnScaffoldDark
    : AppColors.textOnCard;

Color _homeCardSubtitleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.mutedOnCardDark
    : AppColors.mutedOnCard;
