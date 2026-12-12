import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/data/egypt_governorates.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_transit_data.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/preferred_place.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/providers/transport_mode_settings_provider.dart';
import '../../core/motion/app_motion_scope.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/logo_mark.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transport_mode_filter_chips.dart';
import '../../theme/app_theme.dart';
import 'meeting_point_screen.dart';
import 'my_impact_screen.dart';

class _HomeLineCardData {
  const _HomeLineCardData({
    required this.id,
    required this.title,
    required this.stationCount,
    required this.transportType,
    required this.focusStationId,
  });

  final String id;
  final String title;
  final int stationCount;
  final TransportType transportType;
  final String focusStationId;
}

List<_HomeLineCardData> _homeLineCardData(
  List<TransitLine> lines,
  String languageCode,
  String Function(String) formatTrainNumber,
) {
  return lines
      .where((line) => line.stationIds.length >= 2)
      .map(
        (line) => _HomeLineCardData(
          id: line.id,
          title: line.id.startsWith('enr-train-')
              ? formatTrainNumber(line.code ?? '')
              : _localizedHomeLineName(line, languageCode),
          stationCount: line.stationIds.length,
          transportType: line.transportType,
          focusStationId: line.stationIds.first,
        ),
      )
      .toList(growable: false);
}

String _localizedHomeLineName(TransitLine line, String languageCode) {
  final name = LocalizedText({'ar': line.nameAr, 'en': line.nameEn})
      .of(languageCode);
  if (languageCode != 'ar' && RegExp(r'[\u0600-\u06ff]').hasMatch(name)) {
    return LocalizedText({'ar': name}).of(languageCode);
  }
  return name;
}

String _homeStationName(BuildContext context, TransitStation station) =>
    stationDisplayName(context, station.nameAr, fallbackName: station.nameEn);

List<TransitStation> _uniqueHomeStationsForDisplay(
  BuildContext context,
  Iterable<TransitStation> stations,
) {
  final seen = <String>{};
  final uniqueStations = <TransitStation>[];
  for (final station in stations) {
    final name = _homeStationName(context, station);
    if (!isUsableStationName(name)) continue;
    final key = stationNameGovernorateKey(
      name,
      _homeStationGovernorateKey(station),
    );
    if (seen.add(key)) uniqueStations.add(station);
  }
  return List.unmodifiable(uniqueStations);
}

int _uniqueHomeStationCount(Iterable<TransitStation> stations) {
  final seen = <String>{};
  for (final station in stations) {
    final rawName = station.nameAr.trim().isNotEmpty
        ? station.nameAr
        : station.nameEn;
    final name = isUsableStationName(rawName) ? rawName : station.id;
    seen.add(
      stationNameGovernorateKey(name, _homeStationGovernorateKey(station)),
    );
  }
  return seen.length;
}

String _homeStationGovernorateKey(TransitStation station) {
  final governorateName = station.governorate.trim().isNotEmpty
      ? station.governorate
      : station.city;
  final normalizedGovernorate = normalizeArabic(governorateName);
  final governorate = egyptGovernorates
      .where(
        (item) => [item.id, item.name.of('ar'), item.name.of('en')].any(
          (candidate) => normalizeArabic(candidate) == normalizedGovernorate,
        ),
      )
      .firstOrNull;
  return governorate?.id ?? normalizedGovernorate;
}

String? _homeStationCity(BuildContext context, TransitStation station) {
  final city = context.langCode == 'ar' ? station.governorate : station.city;
  if (city.trim().isEmpty) return null;
  final demoCity = governorateTextDisplayName(
    context,
    city,
    governorateId: station.governorate,
  );
  if (demoCity != city) return demoCity;
  return stationDisplayName(context, city, fallbackName: city);
}

TransitStation? _nearestTrainStation(List<TransitStation> stations) {
  for (final station in stations) {
    if (station.types.contains(TransportType.train)) return station;
  }
  return null;
}

bool _matchesHomeTransportFilter(TransitStation station, TransitMode? filter) {
  if (filter == null) return true;
  return switch (filter) {
    TransitMode.train => station.types.contains(TransportType.train),
    TransitMode.metro =>
      station.types.contains(TransportType.metro) ||
          station.types.contains(TransportType.bus),
    TransitMode.brt => station.types.contains(TransportType.brt),
    TransitMode.monorail => station.types.contains(TransportType.monorail),
    TransitMode.electricTrain =>
      station.types.contains(TransportType.lrt) ||
          station.types.contains(TransportType.electricTrain),
    TransitMode.tram || TransitMode.ferry => false,
    TransitMode.bus =>
      station.types.contains(TransportType.metro) ||
          station.types.contains(TransportType.bus),
    TransitMode.walk => false,
  };
}

IconData _homeTransportIcon(TransportType type) => switch (type) {
  _ => type.transitMode.icon,
};

String _localizedNumber(BuildContext context, int value) {
  final formatted = NumberFormat.decimalPattern(context.langCode).format(value);
  return context.localizeDigits(formatted);
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(nearbyStationsProvider).position != null) {
        return;
      }
      unawaited(ref.read(nearbyStationsProvider.notifier).locate());
    });
  }

  void _searchToPlace(BuildContext context, PreferredPlace place) {
    context.push(
      Uri(path: '/search', queryParameters: {'to': place.stationId}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
    final nearby = ref.watch(nearbyStationsProvider);
    final dataset = switch (datasetState) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final stationCountDataset = dataset ?? localDatasetState.asData?.value;
    final stationCount = stationCountDataset == null
        ? 0
        : _uniqueHomeStationCount(stationCountDataset.stations);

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: isDark ? AppColors.tealColor : AppColors.background,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.navigationHome,
        child: Scaffold(
          backgroundColor: isDark ? AppColors.scaffoldDark : null,
          body: AppMotionScope(
            staggerStep: const Duration(milliseconds: 60),
            staggerLimit: 6,
            child: SafeArea(
              child: ContentWidth(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      const _HomeHeader(),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          l10n.mapStationCount(stationCount),
                          key: const ValueKey<String>(
                            'home-final-station-count',
                          ),
                          style: context.text.bodySmall?.copyWith(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.mutedOnScaffoldDark
                                : AppColors.mutedOnCard,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.searchTrips,
                        onTap: () => context.push('/search'),
                        child: ExcludeSemantics(
                          child: SizedBox(
                            height: 52,
                            child: BorderedCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              onTap: () => context.push('/search'),
                              child: Row(
                                spacing: 12,
                                children: [
                                  const Icon(
                                    Icons.search,
                                    color: AppColors.primary,
                                  ),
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
                      SizedBox(
                        height: 48,
                        child: BorderedCard(
                          margin: EdgeInsets.zero,
                          padding: EdgeInsets.zero,
                          onTap: () => context.push('/urban-transit'),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_subway_outlined,
                                color: _homeCardTitleColor(context),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.homeUrbanTransitButton,
                                style: TextStyle(
                                  color: _homeCardTitleColor(context),
                                  fontSize: 15,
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
                              lines: _homeLineCardData(
                                localDataset.lines,
                                context.langCode,
                                l10n.trainNumberLabel,
                              ),
                              onTap: (line) => context.push(
                                Uri(
                                  path: '/map',
                                  queryParameters: {
                                    'station': line.focusStationId,
                                  },
                                ).toString(),
                              ),
                              emptyMessage: l10n.homeNoLinesAvailable,
                              emptyActionLabel: l10n.exploreMap,
                              onEmptyPressed: () => context.push('/map'),
                              showRetry: localDataset.lines.isEmpty,
                            ),
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stackTrace) {
                              return _HomeLineCards(
                                lines: _homeLineCardData(
                                  dataset?.lines ?? const <TransitLine>[],
                                  context.langCode,
                                  l10n.trainNumberLabel,
                                ),
                                onTap: (_) => context.push('/map'),
                                emptyMessage: l10n.homeNoLinesAvailable,
                                emptyActionLabel: l10n.exploreMap,
                                onEmptyPressed: () => context.push('/map'),
                                showRetry: false,
                              );
                            },
                          ),
                        ],
                      ),
                      _Section(
                        title: l10n.homeNearestTitle,
                        children: [
                          nearestStationsState.when(
                            data: (stations) {
                              final displayableStations =
                                  _uniqueHomeStationsForDisplay(
                                    context,
                                    stations,
                                  );
                              final operationalStation =
                                  _nearestTrainStation(displayableStations) ??
                                  (displayableStations.isEmpty
                                      ? null
                                      : displayableStations.first);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 12,
                                children: [
                                  _HomeStationCards(
                                    stations: displayableStations,
                                    onStationTap: (station) => context.push(
                                      Uri(
                                        path: '/map',
                                        queryParameters: {
                                          'station': station.id,
                                        },
                                      ).toString(),
                                    ),
                                    emptyMessage: nearby.position == null
                                        ? l10n.safeTripLocationUnavailable
                                        : l10n.mapNoStations,
                                    emptyActionLabel: l10n.retry,
                                    onEmptyPressed: () {
                                      if (nearby.position == null) {
                                        unawaited(
                                          ref
                                              .read(
                                                nearbyStationsProvider.notifier,
                                              )
                                              .locate(),
                                        );
                                      } else {
                                        ref.invalidate(
                                          localTransitDatasetProvider,
                                        );
                                      }
                                    },
                                    showRetry: stations.isEmpty,
                                  ),
                                  if (operationalStation != null)
                                    _OperationalPressureCard(
                                      key: const ValueKey(
                                        'home-operational-pressure',
                                      ),
                                      stationName: metroStationDisplayName(
                                        context,
                                        operationalStation.nameAr,
                                        fallbackName: operationalStation.nameEn,
                                      ),
                                    ),
                                ],
                              );
                            },
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stackTrace) {
                              return _HomeStationCards(
                                stations:
                                    localDatasetState.asData?.value.stations ??
                                    dataset?.stations ??
                                    const <TransitStation>[],
                                onStationTap: (_) => context.push('/map'),
                                emptyMessage: nearby.position == null
                                    ? l10n.safeTripLocationUnavailable
                                    : l10n.mapNoStations,
                                emptyActionLabel: l10n.retry,
                                onEmptyPressed: () {
                                  if (nearby.position == null) {
                                    unawaited(
                                      ref
                                          .read(nearbyStationsProvider.notifier)
                                          .locate(),
                                    );
                                  } else {
                                    ref.invalidate(homeNearestStationsProvider);
                                  }
                                },
                                showRetry: true,
                              );
                            },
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
                                    Theme.of(context).brightness ==
                                        Brightness.dark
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
                                                        quickPlace
                                                            .place
                                                            .stationId,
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
                                    Theme.of(context).brightness ==
                                        Brightness.dark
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
                                    dataset: dataset,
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
                                            (dataset.station(trip.fromId) ==
                                                    null ||
                                                dataset.station(trip.toId) ==
                                                    null)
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
                            label: _homeActionLabel(
                              context,
                              l10n.feedbackOpenForm,
                            ),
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
                              onRetry: () =>
                                  ref.invalidate(transitDatasetProvider),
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
                                dataset: dataset,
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
                            Navigator.of(
                              context,
                              rootNavigator: true,
                            ).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const MeetingPointScreen(),
                              ),
                            ),
                        icon: const Icon(Icons.people_outline),
                        label: _homeActionLabel(
                          context,
                          l10n.meetingPointTitle,
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('home-my-impact'),
                        style: _homeActionButtonStyle(context),
                        onPressed: () =>
                            Navigator.of(
                              context,
                              rootNavigator: true,
                            ).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyImpactScreen(),
                              ),
                            ),
                        icon: const Icon(Icons.eco_outlined),
                        label: _homeActionLabel(
                          context,
                          l10n.carbonImpactTitle,
                        ),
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
          context.l10n.appName,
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
        if (lines.isNotEmpty)
          SizedBox(
            height: 56,
            child: ListView.separated(
              key: const ValueKey<String>('home-lines-horizontal-list'),
              scrollDirection: Axis.horizontal,
              itemCount: lines.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) => SizedBox(
                width: 188,
                child: _HomeLineCard(
                  line: lines[index],
                  onTap: () => onTap(lines[index]),
                ),
              ),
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

class _HomeStationCards extends ConsumerStatefulWidget {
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
  ConsumerState<_HomeStationCards> createState() => _HomeStationCardsState();
}

class _HomeStationCardsState extends ConsumerState<_HomeStationCards> {
  TransitMode? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final modeSettingsState = ref.watch(passengerTransportModeSettingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stations = _uniqueHomeStationsForDisplay(context, widget.stations)
        .where(
          (station) => _matchesHomeTransportFilter(station, _selectedFilter),
        )
        .take(5)
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        BorderedCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(AppSpacing.xs),
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderColor: isDark ? AppColors.borderDark : AppColors.outlineLight,
          borderWidth: 1,
          child: TransportModeFilterChips(
            keyPrefix: 'home-mode-filter',
            selectedMode: _selectedFilter,
            themeAwareStyle: true,
            onSelected: (mode) => setState(() => _selectedFilter = mode),
          ),
        ),
        modeSettingsState.when(
          data: (settings) {
            final timestamps = settings
                .map((item) => item.lastUpdated)
                .whereType<DateTime>()
                .toList(growable: false);
            final latestUpdate = timestamps.isEmpty
                ? null
                : timestamps.reduce(
                    (latest, item) => item.isAfter(latest) ? item : latest,
                  );
            final formattedDate = latestUpdate == null
                ? null
                : context.localizeDigits(
                    DateFormat(
                      'd MMMM y',
                      context.langCode,
                    ).format(latestUpdate.toLocal()),
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                if (formattedDate != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      context.l10n.transportLastUpdated(formattedDate),
                      maxLines: 2,
                      softWrap: true,
                      textAlign: TextAlign.start,
                      style: context.text.bodySmall?.copyWith(
                        color: _homeCardSubtitleColor(context),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      context.l10n.transportPricesUpdated(formattedDate),
                      maxLines: 2,
                      softWrap: true,
                      textAlign: TextAlign.start,
                      style: context.text.bodySmall?.copyWith(
                        color: _homeCardSubtitleColor(context),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stackTrace) {
            return Text(
              context.l10n.priceNotAvailable,
              style: context.text.bodyMedium?.copyWith(
                color: _homeCardSubtitleColor(context),
              ),
            );
          },
        ),
        for (final station in stations)
          _HomeStationCard(
            station: station,
            onTap: () => widget.onStationTap(station),
          ),
        if (stations.isEmpty && !widget.showRetry)
          Text(widget.emptyMessage, style: context.text.bodyMedium),
        if (widget.showRetry)
          _EmptyHomeSection(
            message: widget.emptyMessage,
            actionLabel: widget.emptyActionLabel,
            onPressed: widget.onEmptyPressed,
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

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: BorderedCard(
        key: ValueKey('home-line-${line.id}'),
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardDark
            : Colors.white,
        borderColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.borderDark
            : AppColors.fieldBorder,
        borderWidth: 1,
        onTap: onTap,
        child: Row(
          children: [
            if (line.transportType.transitMode == TransitMode.train)
              const ModeIcon(mode: TransitMode.train, size: 32)
            else
              Icon(
                _homeTransportIcon(line.transportType),
                color: AppColors.primary,
                size: 20,
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                line.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _homeCardTitleColor(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              context.l10n.homeLineStationCount(
                _localizedNumber(context, line.stationCount),
              ),
              style: TextStyle(
                color: _homeCardSubtitleColor(context),
                fontSize: 12,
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
    final city = _homeStationCity(context, station);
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
            if (station.types.isEmpty ||
                station.types.first.transitMode == TransitMode.train)
              const ModeIcon(mode: TransitMode.train, size: 36)
            else
              Icon(
                _homeTransportIcon(station.types.first),
                color: AppColors.primary,
                size: 22,
              ),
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
                  if (city != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      city,
                      style: TextStyle(
                        color: _homeCardSubtitleColor(context),
                        fontSize: 12,
                        height: 1.2,
                      ),
                    ),
                  ],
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
                tooltip: _expanded
                    ? context.l10n.homeHideDetails
                    : context.l10n.homeShowDetails,
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ),
            ],
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Text(context.l10n.homeOperationalPressureUnavailable),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push('/ai-chat'),
                icon: const Icon(Icons.assistant_outlined),
                label: Text(context.l10n.homeConsultVerifiedTrip),
              ),
            ),
          ],
        ],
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
    required this.dataset,
    required this.fromSource,
    required this.toSource,
    required this.unavailable,
    required this.onTap,
  });

  final RecentTrip trip;
  final TransitDataset? dataset;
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
                '${_homeSavedRouteStationName(context, dataset, trip.fromId, trip.fromName)} → '
                '${_homeSavedRouteStationName(context, dataset, trip.toId, trip.toName)}',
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
                    fallbackName: station.nameEn,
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
                    _localizedHomeLineName(line, context.langCode),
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
    required this.dataset,
    required this.unavailable,
    required this.onTap,
  });

  final SavedRoute route;
  final TransitDataset? dataset;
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
                '${_homeSavedRouteStationName(context, dataset, route.fromId, route.fromName)} → '
                '${_homeSavedRouteStationName(context, dataset, route.toId, route.toName)}',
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

String _homeSavedRouteStationName(
  BuildContext context,
  TransitDataset? dataset,
  String stationId,
  String fallbackName,
) {
  final station = dataset?.station(stationId);
  if (station != null) {
    return stationDisplayName(
      context,
      station.nameAr,
      fallbackName: station.nameEn,
    );
  }
  final name = LocalizedText({'ar': fallbackName}).of(context.langCode);
  if (context.langCode != 'ar' && RegExp(r'[\u0600-\u06ff]').hasMatch(name)) {
    return LocalizedText({'ar': name}).of(context.langCode);
  }
  return name;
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
