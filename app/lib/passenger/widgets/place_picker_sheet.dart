import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/egypt_governorates.dart';
import '../../core/models/enums.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/models/preferred_place.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/data/plan_trip_regions.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/utils/metro_station_utils.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/app_list_row.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/station_name_label.dart';
import '../../theme/app_theme.dart';

/// What the passenger picked: a place and the governorate it belongs to.
class PlaceSelection {
  const PlaceSelection({required this.governorate, required this.station});

  final Governorate governorate;
  final Station station;
}

Future<PreferredPlace?> showPreferredPlacePicker(BuildContext context) async {
  final selection = await showModalBottomSheet<PlaceSelection>(
    context: context,
    sheetAnimationStyle: AnimationStyle.noAnimation,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        appSurfaceContent(sheetContext, const PlacePickerSheet()),
  );
  return selection == null
      ? null
      : PreferredPlace.fromStation(selection.station);
}

/// Choose a governorate or one of the trip-planning regions, then a station.
class PlacePickerSheet extends ConsumerStatefulWidget {
  const PlacePickerSheet({
    super.key,
    this.metroOnly = false,
    this.planTripRegionsOnly = false,
    this.selectedMode,
    this.selectedModes,
    this.allowedStationIds,
    this.emptyStationMessage,
  });

  final bool metroOnly;
  final bool planTripRegionsOnly;
  final TransitMode? selectedMode;
  final Set<TransitMode>? selectedModes;
  final Set<String>? allowedStationIds;
  final String? emptyStationMessage;

  @override
  ConsumerState<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<PlacePickerSheet> {
  Governorate? _governorate;
  String _query = '';

  Widget _whiteTextTheme(Widget child) {
    final theme = Theme.of(context);
    if (theme.brightness != Brightness.dark) return child;
    return Theme(
      data: theme.copyWith(
        brightness: Brightness.dark,
        colorScheme: theme.colorScheme.copyWith(
          brightness: Brightness.dark,
          onSurface: Colors.white,
          onSurfaceVariant: Colors.white70,
          onPrimary: Colors.white,
          onPrimaryContainer: Colors.white,
        ),
        textTheme: theme.textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        iconTheme: theme.iconTheme.copyWith(color: Colors.white),
        filledButtonTheme: const FilledButtonThemeData(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
        ),
        textButtonTheme: const TextButtonThemeData(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
        ),
        outlinedButtonTheme: const OutlinedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.9;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final governorate = _governorate;
    return _whiteTextTheme(
      Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: height,
          child: widget.planTripRegionsOnly
              ? _AllFinalStationsStep(
                  query: _query,
                  allowedStationIds: widget.allowedStationIds,
                  emptyMessage: widget.emptyStationMessage,
                  onQueryChanged: (value) => setState(() => _query = value),
                  onPicked: (selection) => Navigator.of(context).pop(selection),
                )
              : governorate == null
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
                  metroOnly: widget.metroOnly,
                  planTripRegionsOnly: widget.planTripRegionsOnly,
                  selectedModes:
                      widget.selectedModes ??
                      (widget.selectedMode == null
                          ? null
                          : {widget.selectedMode!}),
                  onQueryChanged: (value) => setState(() => _query = value),
                  onBack: () => setState(() {
                    _governorate = null;
                    _query = '';
                  }),
                ),
        ),
      ),
    );
  }
}

class _AllFinalStationsStep extends ConsumerWidget {
  const _AllFinalStationsStep({
    required this.query,
    required this.allowedStationIds,
    required this.emptyMessage,
    required this.onQueryChanged,
    required this.onPicked,
  });

  final String query;
  final Set<String>? allowedStationIds;
  final String? emptyMessage;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<PlaceSelection> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalizedQuery = normalizeArabic(query);
    final l10n = context.l10n;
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
              Text(
                l10n.stationCountryName,
                style: context.text.headlineSmall?.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.textOnScaffoldDark
                      : AppColors.textOnScaffoldLight,
                ),
              ),
              AppFieldShadow(
                child: TextField(
                  style: appTextFieldStyle(context),
                  onChanged: onQueryChanged,
                  decoration:
                      appInputDecoration(
                        context,
                        l10n.stationSearchHint,
                      ).copyWith(
                        prefixIcon: const Icon(Icons.search),
                        labelStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        floatingLabelStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        hintStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        prefixIconColor: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: AsyncView<List<Station>>(
            value: ref.watch(planTripStationsProvider),
            onRetry: () => ref.invalidate(planTripStationsProvider),
            errorBuilder: (context, error, stackTrace) =>
                _StationsConnectionError(
                  onRetry: () => ref.invalidate(planTripStationsProvider),
                ),
            builder: (allStations) {
              final stations = <({Station station, Governorate governorate})>[];
              final stationKeys = <String>{};
              for (final station in allStations) {
                if (allowedStationIds != null &&
                    !allowedStationIds!.contains(station.id)) {
                  continue;
                }
                final governorate = egyptGovernorates
                    .where((item) => item.id == station.governorateId)
                    .firstOrNull;
                if (governorate == null) {
                  continue;
                }
                final displayName = stationDisplayName(
                  context,
                  station.name.of(context.langCode),
                  fallbackName: station.name.of('en'),
                );
                if (!isUsableStationName(displayName)) continue;
                if (normalizedQuery.isNotEmpty &&
                    !_matchesNormalizedQuery([
                      ...station.name.values.values,
                      station.name.of('ar'),
                      station.name.of('en'),
                      station.governorateId,
                      ...governorate.name.values.values,
                    ], normalizedQuery)) {
                  continue;
                }
                if (!stationKeys.add(
                  stationNameGovernorateKey(displayName, governorate.id),
                )) {
                  continue;
                }
                stations.add((station: station, governorate: governorate));
              }
              stations.sort(
                (first, second) => normalizeArabic(first.station.name.of('ar'))
                    .compareTo(normalizeArabic(second.station.name.of('ar'))),
              );

              return Column(
                children: [
                  Expanded(
                    child: stations.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: BorderedCard(
                                child: Text(
                                  allowedStationIds?.isEmpty == true
                                      ? emptyMessage ?? l10n.mapNoStations
                                      : l10n.mapNoStations,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            itemCount: stations.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final station = stations[index].station;
                              final governorate = stations[index].governorate;
                              return AppListRow(
                                title: stationDisplayName(
                                  context,
                                  station.name.of(context.langCode),
                                  fallbackName: station.name.of('en'),
                                ),
                                subtitle: governorateDisplayName(
                                  context,
                                  governorate,
                                ),
                                mode:
                                    station.modes.firstOrNull ??
                                    TransitMode.train,
                                margin: EdgeInsets.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                onTap: () => onPicked(
                                  PlaceSelection(
                                    governorate: governorate,
                                    station: station,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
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
    final normalized = normalizeArabic(query);
    void retryStations() => ref.invalidate(stationsProvider);
    return AsyncView<List<Governorate>>(
      value: ref.watch(governoratesProvider),
      onRetry: retryStations,
      errorBuilder: (context, error, stackTrace) =>
          _StationsConnectionError(onRetry: retryStations),
      builder: (availableGovernorates) {
        final governorateChoices = [
          ...availableGovernorates.where((item) => item.id == 'minya'),
          ...availableGovernorates.where((item) => item.id != 'minya'),
        ];
        final matches = governorateChoices
            .where(
              (region) =>
                  normalized.isEmpty ||
                  _matchesNormalizedQuery([
                    ...region.name.values.values,
                    region.id,
                  ], normalized),
            )
            .toList(growable: false);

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
                  Text(
                    l10n.chooseGovernorate,
                    style: context.text.headlineSmall,
                  ),
                  AppFieldShadow(
                    child: TextField(
                      style: appTextFieldStyle(context),
                      onChanged: onQueryChanged,
                      decoration: appInputDecoration(context, l10n.searchHint)
                          .copyWith(
                            prefixIcon: const Icon(Icons.search),
                            labelStyle: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            floatingLabelStyle: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            hintStyle: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            prefixIconColor: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildGovernorates(context, matches, onPicked)),
          ],
        );
      },
    );
  }
}

Widget _buildGovernorates(
  BuildContext context,
  List<Governorate> matches,
  ValueChanged<Governorate> onPicked,
) {
  if (matches.isEmpty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: BorderedCard(
          child: Text(
            context.l10n.noDataForGovernorate,
            style: AppTextStyles.cardTitle(color: context.colors.onSurface),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
  return ListView.separated(
    itemCount: matches.length,
    separatorBuilder: (context, index) => const Divider(),
    itemBuilder: (context, index) {
      final item = matches[index];
      return AppListRow(
        title: governorateDisplayName(context, item),
        icon: Icons.location_city_outlined,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        textColor: context.colors.onSurface,
        subtitleTextColor: context.colors.onSurfaceVariant,
        onTap: () => onPicked(item),
      );
    },
  );
}

class _StationStep extends ConsumerWidget {
  const _StationStep({
    required this.governorate,
    required this.query,
    required this.metroOnly,
    required this.planTripRegionsOnly,
    required this.selectedModes,
    required this.onQueryChanged,
    required this.onBack,
  });

  final Governorate governorate;
  final String query;
  final bool metroOnly;
  final bool planTripRegionsOnly;
  final Set<TransitMode>? selectedModes;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final normalized = normalizeArabic(query);
    final region = planTripRegionById(governorate.id);
    final stationProvider = metroOnly
        ? metroStationsProvider
        : planTripRegionsOnly
        ? planTripStationsProvider
        : stationsProvider;
    final stationsValue = ref.watch(stationProvider);
    void retryStations() => ref.invalidate(stationsProvider);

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
                  l10n.placesIn(governorateDisplayName(context, governorate)),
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
          child: AppFieldShadow(
            child: TextField(
              style: appTextFieldStyle(context),
              onChanged: onQueryChanged,
              decoration: appInputDecoration(context, l10n.stationSearchHint)
                  .copyWith(
                    prefixIcon: const Icon(Icons.search),
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    prefixIconColor: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
            ),
          ),
        ),
        Expanded(
          child: AsyncView<List<Station>>(
            value: stationsValue,
            onRetry: retryStations,
            errorBuilder: (context, error, stackTrace) =>
                _StationsConnectionError(onRetry: retryStations),
            builder: (all) {
              final showMetroNames =
                  metroOnly ||
                  (selectedModes?.contains(TransitMode.metro) ?? false);
              final stationKeys = <String>{};
              final candidates = all.where((station) {
                final inRegion = region == null
                    ? station.governorateId == governorate.id
                    : region.governorateIds.contains(station.governorateId);
                final matchesMode = metroOnly
                    ? station.isMetro
                    : selectedModes == null ||
                          station.modes.any(selectedModes!.contains);
                final displayName = showMetroNames
                    ? metroStationDisplayName(
                        context,
                        station.name.of(lang),
                        fallbackName: station.name.of('en'),
                      )
                    : stationDisplayName(
                        context,
                        station.name.of(lang),
                        fallbackName: station.name.of('en'),
                      );
                if (!isUsableStationName(displayName)) return false;
                final names = <String>[
                  ...station.name.values.values,
                  station.name.of('ar'),
                  station.name.of('en'),
                  if (showMetroNames)
                    for (final name in station.name.values.values)
                      cleanMetroStationName(name),
                ];
                final matchesQuery = _matchesNormalizedQuery(names, normalized);
                return inRegion &&
                    matchesMode &&
                    matchesQuery &&
                    stationKeys.add(
                      stationNameGovernorateKey(
                        displayName,
                        station.governorateId,
                      ),
                    );
              }).toList();
              candidates.sort((a, b) {
                final firstName = showMetroNames
                    ? cleanMetroStationName(a.name.of(lang))
                    : a.name.of(lang);
                final secondName = showMetroNames
                    ? cleanMetroStationName(b.name.of(lang))
                    : b.name.of(lang);
                return firstName.compareTo(secondName);
              });
              final stations = candidates;
              if (stations.isEmpty) {
                if (all.isEmpty) {
                  return _NoStations(
                    message: l10n.resultsNoStations,
                    retryLabel: l10n.retry,
                    onRetry: retryStations,
                  );
                }

                if (planTripRegionsOnly &&
                    region != null &&
                    !(selectedModes?.contains(TransitMode.train) ?? false)) {
                  return _NoRegionalStations(
                    region: region,
                    stations: all,
                    languageCode: lang,
                  );
                }
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: BorderedCard(
                      child: Text(
                        l10n.noNearbyStations,
                        style: AppTextStyles.cardTitle(
                          color: context.colors.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        90,
                      ),
                      itemCount: stations.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        final onMetro = station.isMetro;
                        final subtitle = metroOnly
                            ? null
                            : <String>[
                                if (lang == 'ar' &&
                                    !station.name.values.containsKey('ar'))
                                  l10n.stationEnglishOnly,
                                if (onMetro)
                                  '${TransitMode.metro.label(l10n)} · '
                                      '${station.metroLines.join(' · ')}',
                              ].join(' · ');
                        return AppListRow(
                          title: showMetroNames
                              ? metroStationDisplayName(
                                  context,
                                  station.name.of(lang),
                                  fallbackName: station.name.of('en'),
                                )
                              : stationDisplayName(
                                  context,
                                  station.name.of(lang),
                                  fallbackName: station.name.of('en'),
                                ),
                          subtitle: subtitle == null || subtitle.isEmpty
                              ? null
                              : subtitle,
                          textColor: context.colors.onSurface,
                          subtitleTextColor: context.colors.onSurfaceVariant,
                          icon:
                              station.modes.firstOrNull?.icon ??
                              Icons.place_outlined,
                          trailing:
                              metroOnly || station.source != DataSource.official
                              ? null
                              : DataSourceBadge(
                                  source: station.source.json,
                                  textColor: context.colors.onSurface,
                                ),
                          margin: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          onTap: () => Navigator.of(context).pop(
                            PlaceSelection(
                              governorate: governorate,
                              station: station,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

bool _matchesNormalizedQuery(Iterable<String> names, String query) =>
    query.isEmpty || names.any((name) => normalizeArabic(name).contains(query));

class _StationsConnectionError extends StatelessWidget {
  const _StationsConnectionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Icon(Icons.wifi_off_rounded, size: 48, color: context.colors.error),
          Text(
            context.l10n.errorBody,
            style: context.text.bodyLarge,
            textAlign: TextAlign.center,
          ),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retryStations),
          ),
        ],
      ),
    ),
  );
}

class _NoStations extends StatelessWidget {
  const _NoStations({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(message, style: context.text.titleMedium),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(retryLabel),
          ),
        ],
      ),
    ),
  );
}

class _NoRegionalStations extends StatelessWidget {
  const _NoRegionalStations({
    required this.region,
    required this.stations,
    required this.languageCode,
  });

  final PlanTripRegion region;
  final List<Station> stations;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final latitude = region.governorate.latitude;
    final longitude = region.governorate.longitude;
    final candidates = stations.where(
      (station) =>
          station.hasCoordinates &&
          station.latitude.isFinite &&
          station.longitude.isFinite &&
          station.latitude >= -90 &&
          station.latitude <= 90 &&
          station.longitude >= -180 &&
          station.longitude <= 180,
    );
    final nearest = candidates.isEmpty
        ? null
        : candidates.reduce((a, b) {
            final distanceA = NearestStationService.distanceMeters(
              latitude,
              longitude,
              a.latitude,
              a.longitude,
            );
            final distanceB = NearestStationService.distanceMeters(
              latitude,
              longitude,
              b.latitude,
              b.longitude,
            );
            return distanceA <= distanceB ? a : b;
          });

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.mapNoStations,
            style: AppTextStyles.cardTitle(color: context.colors.onSurface),
            textAlign: TextAlign.center,
          ),
          if (nearest != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${context.l10n.nearestStationButton}: '
              '${stationDisplayName(context, nearest.name.of(languageCode))}',
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
