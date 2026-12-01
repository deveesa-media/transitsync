import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/preferred_place.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/motion/app_motion_scope.dart';
import '../../ai/honest_features.dart';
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

enum _HomeLineLabel { sharaElKheimaToElAteeb, dahlauToNewMarket }

const _fallbackHomeLines = <_HomeLineCardData>[
  _HomeLineCardData(
    id: 'eg-metro-m2',
    label: _HomeLineLabel.sharaElKheimaToElAteeb,
    stationCount: 20,
    transportType: TransportType.metro,
    focusStationId: 'eg-metro-shubra',
  ),
  _HomeLineCardData(
    id: 'eg-metro-m1',
    label: _HomeLineLabel.dahlauToNewMarket,
    stationCount: 35,
    transportType: TransportType.metro,
    focusStationId: 'eg-metro-helwan',
  ),
];

const _fallbackHomeStations = <TransitStation>[
  TransitStation(
    id: 'osm-node-520514974',
    nameAr: 'مغاغة',
    nameEn: 'Maghagheh',
    city: 'Minya',
    governorate: 'المنيا',
    lastUpdated: '2026-11-24',
    country: 'EG',
    lat: 28.649551,
    lng: 30.838576,
    types: [TransportType.train],
    source: DataSource.osm,
  ),
  TransitStation(
    id: 'osm-node-768585071',
    nameAr: 'محطة إشنين',
    nameEn: 'Ishnin Halt',
    city: 'Minya',
    governorate: 'المنيا',
    lastUpdated: '2026-11-24',
    country: 'EG',
    lat: 28.61377,
    lng: 30.824583,
    types: [TransportType.train],
    source: DataSource.osm,
  ),
  TransitStation(
    id: 'osm-node-2718667239',
    nameAr: 'محطة أبا الوقف',
    nameEn: 'Aba al Waqf',
    city: 'Minya',
    governorate: 'المنيا',
    lastUpdated: '2026-11-24',
    country: 'EG',
    lat: 28.583218,
    lng: 30.814825,
    types: [TransportType.train],
    source: DataSource.osm,
  ),
  TransitStation(
    id: 'osm-node-2718667236',
    nameAr: 'الفنت',
    nameEn: 'Al Fant',
    city: 'Beni Suef',
    governorate: 'بني سويف',
    lastUpdated: '2026-11-24',
    country: 'EG',
    lat: 28.748032,
    lng: 30.868204,
    types: [TransportType.train],
    source: DataSource.osm,
  ),
  TransitStation(
    id: 'osm-node-1060253795',
    nameAr: 'بنى مزار',
    nameEn: 'Beni Mazar',
    city: 'Minya',
    governorate: 'المنيا',
    lastUpdated: '2026-11-24',
    country: 'EG',
    lat: 28.495126,
    lng: 30.806382,
    types: [TransportType.train],
    source: DataSource.osm,
  ),
];

class _HomeLineCardData {
  const _HomeLineCardData({
    required this.id,
    required this.label,
    required this.stationCount,
    required this.transportType,
    required this.focusStationId,
  });

  final String id;
  final _HomeLineLabel label;
  final int stationCount;
  final TransportType transportType;
  final String focusStationId;
}

List<_HomeLineCardData> _homeLineCardData(List<TransitLine> lines) {
  return _fallbackHomeLines
      .map((fallback) {
        final line = _matchingLine(lines, fallback.stationCount);
        return _HomeLineCardData(
          id: line?.id ?? fallback.id,
          label: fallback.label,
          stationCount: line?.stationIds.length ?? fallback.stationCount,
          transportType: line?.transportType ?? fallback.transportType,
          focusStationId: line != null && line.stationIds.isNotEmpty
              ? line.stationIds.first
              : fallback.focusStationId,
        );
      })
      .toList(growable: false);
}

TransitLine? _matchingLine(List<TransitLine> lines, int stationCount) {
  for (final line in lines) {
    if (line.stationIds.length == stationCount) return line;
  }
  return null;
}

String _homeLineTitle(BuildContext context, _HomeLineLabel label) =>
    switch (label) {
      _HomeLineLabel.sharaElKheimaToElAteeb =>
        context.l10n.homeLineSharaElKheimaToElAteeb,
      _HomeLineLabel.dahlauToNewMarket =>
        context.l10n.homeLineDahlauToNewMarket,
    };

String _homeStationName(BuildContext context, TransitStation station) =>
    switch (station.id) {
      'osm-node-520514974' => 'مغاغة',
      'osm-node-768585071' => 'محطة إشنين',
      'osm-node-2718667239' => 'محطة أبا الوقف',
      'osm-node-2718667236' => 'الفنت',
      'osm-node-1060253795' => 'بني مزار',
      _ => stationDisplayName(context, station.nameAr),
    };

String _homeStationCity(BuildContext context, TransitStation station) =>
    station.governorate.trim().isNotEmpty
    ? station.governorate
    : context.l10n.stationWithoutName;

String _localizedNumber(BuildContext context, int value) {
  final formatted = NumberFormat.decimalPattern(context.langCode).format(value);
  return context.localizeDigits(formatted);
}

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
      backgroundColor: isDark ? AppColors.cardDark : null,
      body: AppMotionScope(
        staggerStep: const Duration(milliseconds: 60),
        staggerLimit: 6,
        child: SafeArea(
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
                          lines: _homeLineCardData(localDataset.lines),
                          onTap: (line) => context.push(
                            Uri(
                              path: '/map',
                              queryParameters: {'station': line.focusStationId},
                            ).toString(),
                          ),
                          emptyMessage: l10n.homeNoLinesAvailable,
                          emptyActionLabel: l10n.exploreMap,
                          onEmptyPressed: () => context.push('/map'),
                          showRetry: localDataset.lines.isEmpty,
                        ),
                        loading: () => _HomeLineCards(
                          lines: _fallbackHomeLines,
                          onTap: (line) => context.push(
                            Uri(
                              path: '/map',
                              queryParameters: {'station': line.focusStationId},
                            ).toString(),
                          ),
                          emptyMessage: l10n.homeNoLinesAvailable,
                          emptyActionLabel: l10n.exploreMap,
                          onEmptyPressed: () => context.push('/map'),
                        ),
                        error: (error, stackTrace) => _HomeLineCards(
                          lines: _fallbackHomeLines,
                          onTap: (line) => context.push(
                            Uri(
                              path: '/map',
                              queryParameters: {'station': line.focusStationId},
                            ).toString(),
                          ),
                          emptyMessage: l10n.errorBody,
                          emptyActionLabel: l10n.retry,
                          onEmptyPressed: () =>
                              ref.invalidate(localTransitDatasetProvider),
                          showRetry: true,
                        ),
                      ),
                    ],
                  ),
                  _Section(
                    title: l10n.homeNearestTitle,
                    children: [
                      nearestStationsState.when(
                        data: (stations) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            _HomeStationCards(
                              stations: stations.isEmpty
                                  ? _fallbackHomeStations
                                  : stations,
                              onStationTap: (station) => context.push(
                                Uri(
                                  path: '/map',
                                  queryParameters: {'station': station.id},
                                ).toString(),
                              ),
                              emptyMessage: l10n.mapNoStations,
                              emptyActionLabel: l10n.retry,
                              onEmptyPressed: () =>
                                  ref.invalidate(localTransitDatasetProvider),
                              showRetry: stations.isEmpty,
                            ),
                            if (stations.isNotEmpty)
                              _OperationalPressureCard(
                                key: const ValueKey(
                                  'home-operational-pressure',
                                ),
                                stationName: metroStationDisplayName(
                                  context,
                                  stations.first.nameAr,
                                ),
                              ),
                          ],
                        ),
                        loading: () => _HomeStationCards(
                          stations: _fallbackHomeStations,
                          onStationTap: (station) => context.push(
                            Uri(
                              path: '/map',
                              queryParameters: {'station': station.id},
                            ).toString(),
                          ),
                          emptyMessage: l10n.mapNoStations,
                          emptyActionLabel: l10n.retry,
                          onEmptyPressed: () =>
                              ref.invalidate(localTransitDatasetProvider),
                        ),
                        error: (error, stackTrace) => _HomeStationCards(
                          stations: _fallbackHomeStations,
                          onStationTap: (station) => context.push(
                            Uri(
                              path: '/map',
                              queryParameters: {'station': station.id},
                            ).toString(),
                          ),
                          emptyMessage: l10n.errorBody,
                          emptyActionLabel: l10n.retry,
                          onEmptyPressed: () =>
                              ref.invalidate(localTransitDatasetProvider),
                          showRetry: true,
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
                            color:
                                Theme.of(context).brightness == Brightness.dark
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
                  const _Section(
                    title: 'Delay & Carbon Estimate',
                    children: [
                      _TrainDelayHomeCard(),
                      _CarbonEstimateCard(),
                      _OsmCoverageCard(),
                    ],
                  ),
                  _Section(
                    title: l10n.recentTripsTitle,
                    trailing: TextButton(
                      style: _homeActionButtonStyle(context),
                      onPressed: () => context.push('/search'),
                      child: _homeActionLabel(context, l10n.whereTo),
                    ),
                    children: [
                      if (recent.isEmpty)
                        Text(
                          l10n.emptyRecentTrips,
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.mutedOnScaffoldDark
                                : AppColors.mutedOnCard,
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.sm,
                          children: [
                            for (final trip in recent.take(3))
                              _RecentTripCard(
                                trip: trip,
                                fromSource: dataset
                                    ?.station(trip.fromId)
                                    ?.source
                                    .json,
                                toSource: dataset
                                    ?.station(trip.toId)
                                    ?.source
                                    .json,
                                unavailable:
                                    dataset != null &&
                                    (dataset.station(trip.fromId) == null ||
                                        dataset.station(trip.toId) == null),
                                onTap:
                                    dataset != null &&
                                        (dataset.station(trip.fromId) == null ||
                                            dataset.station(trip.toId) == null)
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
                      OutlinedButton.icon(
                        key: const ValueKey('home-rate-trip'),
                        style: _homeActionButtonStyle(context),
                        onPressed: () => context.push('/settings/feedback'),
                        icon: const Icon(Icons.rate_review_outlined),
                        label: _homeActionLabel(context, l10n.feedbackOpenForm),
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
                    style: _homeActionButtonStyle(context),
                    onPressed: () => context.push('/map'),
                    icon: const Icon(Icons.map_outlined),
                    label: _homeActionLabel(context, l10n.exploreMap),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('home-meeting-point'),
                    style: _homeActionButtonStyle(context),
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const MeetingPointScreen(),
                          ),
                        ),
                    icon: const Icon(Icons.people_outline),
                    label: _homeActionLabel(context, l10n.meetingPointTitle),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('home-my-impact'),
                    style: _homeActionButtonStyle(context),
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const MyImpactScreen(),
                          ),
                        ),
                    icon: const Icon(Icons.eco_outlined),
                    label: _homeActionLabel(context, l10n.carbonImpactTitle),
                  ),
                  OutlinedButton.icon(
                    style: _homeActionButtonStyle(context),
                    onPressed: () => context.push('/fake-call'),
                    icon: const Icon(Icons.call_outlined),
                    label: _homeActionLabel(context, l10n.fakeCallButton),
                  ),
                  OutlinedButton.icon(
                    style: _homeActionButtonStyle(context),
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings_outlined),
                    label: _homeActionLabel(context, l10n.settings),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _openSaved(BuildContext context, String label) => TextButton(
    style: _homeActionButtonStyle(context),
    onPressed: () => context.push('/saved'),
    child: _homeActionLabel(context, label),
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.max,
    children: [
      const LogoMark(showName: false, size: 40),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          'TransitSync',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.onBackground
                : AppColors.textOnScaffoldLight,
            fontSize: 20,
            fontWeight: FontWeight.bold,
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

class _HomeLineCards extends StatelessWidget {
  const _HomeLineCards({
    required this.lines,
    required this.onTap,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyPressed,
    this.showRetry = false,
  });

  final List<_HomeLineCardData> lines;
  final ValueChanged<_HomeLineCardData> onTap;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyPressed;
  final bool showRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: lines.length,
            itemBuilder: (context, index) {
              return SizedBox(
                width: 160,
                height: 110,
                child: _HomeLineCard(
                  line: lines[index],
                  onTap: () => onTap(lines[index]),
                ),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(width: 8),
          ),
        ),
        if (showRetry) ...[
          const SizedBox(height: 12),
          _EmptyHomeSection(
            message: emptyMessage,
            actionLabel: emptyActionLabel,
            onPressed: onEmptyPressed,
            actionKey: const ValueKey('home-lines-empty-action'),
          ),
        ],
      ],
    );
  }
}

class _HomeStationCards extends StatelessWidget {
  const _HomeStationCards({
    required this.stations,
    required this.onStationTap,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyPressed,
    this.showRetry = false,
  });

  final List<TransitStation> stations;
  final ValueChanged<TransitStation> onStationTap;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyPressed;
  final bool showRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final station in stations)
          _HomeStationCard(
            station: station,
            onTap: () => onStationTap(station),
          ),
        if (showRetry)
          _EmptyHomeSection(
            message: emptyMessage,
            actionLabel: emptyActionLabel,
            onPressed: onEmptyPressed,
            actionKey: const ValueKey('home-nearest-empty-action'),
          ),
      ],
    );
  }
}

class _EmptyHomeSection extends StatelessWidget {
  const _EmptyHomeSection({
    required this.message,
    required this.actionLabel,
    required this.onPressed,
    this.actionKey,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onPressed;
  final Key? actionKey;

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
      TextButton(
        key: actionKey,
        style: _homeActionButtonStyle(context),
        onPressed: onPressed,
        child: _homeActionLabel(context, actionLabel),
      ),
    ],
  );
}

class _HomeLineCard extends StatelessWidget {
  const _HomeLineCard({required this.line, required this.onTap});

  final _HomeLineCardData line;
  final VoidCallback onTap;

  IconData get _transportIcon => switch (line.transportType) {
    TransportType.metro => Icons.directions_subway,
    TransportType.train => Icons.train,
    TransportType.monorail ||
    TransportType.electricTrain ||
    TransportType.tram => Icons.tram,
    TransportType.brt ||
    TransportType.bus ||
    TransportType.microbus => Icons.directions_bus,
    TransportType.ferry => Icons.directions_boat,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 160,
      height: 110,
      child: BorderedCard(
        key: ValueKey('home-line-${line.id}'),
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: isDark ? AppColors.cardDark : AppColors.card,
        borderColor: isDark ? AppColors.borderDark : AppColors.fieldBorder,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(_transportIcon, color: AppColors.appOrange, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _homeLineTitle(context, line.label),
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
            const SizedBox(height: 8),
            Text(
              context.l10n.homeLineStationCount(
                _localizedNumber(context, line.stationCount),
              ),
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 66,
      child: BorderedCard(
        key: ValueKey('home-nearest-${station.id}'),
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: isDark ? AppColors.cardDark : AppColors.card,
        borderColor: isDark ? AppColors.borderDark : AppColors.fieldBorder,
        onTap: onTap,
        child: Row(
          children: [
            const Icon(Icons.train, color: AppColors.appOrange, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _homeStationName(context, station),
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textOnCardDark
                          : AppColors.textOnCard,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _homeStationCity(context, station),
                    style: TextStyle(
                      color: _homeCardSubtitleColor(context),
                      fontSize: 12,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: _homeCardSubtitleColor(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationalPressureCard extends StatefulWidget {
  const _OperationalPressureCard({super.key, required this.stationName});

  final String stationName;

  @override
  State<_OperationalPressureCard> createState() =>
      _OperationalPressureCardState();
}

class _OperationalPressureCardState extends State<_OperationalPressureCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    return BorderedCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.insights_outlined, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.homeOperationalPressureTitle,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.stationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textColor),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('home-operational-pressure-toggle'),
                tooltip: _expanded ? 'إخفاء التفاصيل' : 'عرض التفاصيل',
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ),
            ],
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            const Text('[AI تجريبي] · قائم على قواعد'),
            const SizedBox(height: 4),
            const Text(
              'التوقع غير متاح حتى تتوفر مواعيد موثقة وتقارير فعلية حديثة.',
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push('/ai-chat'),
                icon: const Icon(Icons.assistant_outlined),
                label: const Text('استعلم عن رحلة موثقة'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrainDelayHomeCard extends StatefulWidget {
  const _TrainDelayHomeCard();

  @override
  State<_TrainDelayHomeCard> createState() => _TrainDelayHomeCardState();
}

class _TrainDelayHomeCardState extends State<_TrainDelayHomeCard> {
  int _delayMinutes = 15;

  @override
  Widget build(BuildContext context) {
    const options = [5, 10, 15, 30];
    final now = DateTime.now();
    final scheduled = now.add(const Duration(minutes: 20));
    final scenario = evaluateTrainDelayScenario(
      scheduledDeparture: scheduled,
      now: now,
      walkingMinutes: 18,
      delayMinutes: _delayMinutes,
    );
    final leave = TimeOfDay.fromDateTime(scenario.leaveAt).format(context);
    final next = TimeOfDay.fromDateTime(
      scheduled.add(Duration(minutes: 20 + _delayMinutes)),
    ).format(context);
    return BorderedCard(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'What if train is 15 min late?',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Slider(
              value: options.indexOf(_delayMinutes).toDouble(),
              min: 0,
              max: 3,
              divisions: 3,
              label: '$_delayMinutes min',
              onChanged: (value) {
                setState(() => _delayMinutes = options[value.round()]);
              },
            ),
            Text(
              'لو القطر اتأخر $_delayMinutes دقيقة، اطلع من البيت الساعة $leave',
            ),
            Text('هتلحق ولا لأ؟ ${scenario.canReach ? 'Yes' : 'No'}'),
            Text('البديل: القطر اللي بعده الساعة $next'),
          ],
        ),
      ),
    );
  }
}

class _CarbonEstimateCard extends StatelessWidget {
  const _CarbonEstimateCard();

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Carbon Estimate',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text('—'),
            Text('Add distance to estimate'),
            SizedBox(height: 4),
            Text(
              'Estimate, based on DEFRA factors',
              style: TextStyle(fontSize: 11),
            ),
            Text('Source: DEFRA 2024, IPCC', style: TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _OsmCoverageCard extends StatelessWidget {
  const _OsmCoverageCard();

  @override
  Widget build(BuildContext context) {
    return BorderedCard(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '7.4% of governorates have < 5 stations in OpenStreetMap',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'This is why we use passenger reports + local data, not only maps.',
            ),
          ],
        ),
      ),
    );
  }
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
                  if (fromSource != null) DataSourceBadge(source: fromSource!),
                  if (toSource != null) DataSourceBadge(source: toSource!),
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

ButtonStyle _homeActionButtonStyle(BuildContext context) {
  final color = _homeCardTitleColor(context);
  return ButtonStyle(
    foregroundColor: WidgetStatePropertyAll(color),
    textStyle: WidgetStatePropertyAll(
      Theme.of(context).textTheme.labelLarge!.copyWith(color: color),
    ),
  );
}

Widget _homeActionLabel(BuildContext context, String label) =>
    Text(label, style: TextStyle(color: _homeCardTitleColor(context)));

Color _homeCardSubtitleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.mutedOnCardDark
    : AppColors.mutedOnCard;
