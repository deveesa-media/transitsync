import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/enums.dart';
import '../../core/models/governorate.dart';
import '../../core/models/network.dart';
import '../../core/models/preferred_place.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/data/plan_trip_regions.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/services/nearest_station_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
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
  });

  final bool metroOnly;
  final bool planTripRegionsOnly;
  final TransitMode? selectedMode;

  @override
  ConsumerState<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<PlacePickerSheet> {
  Governorate? _governorate;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.9;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final governorate = _governorate;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: height,
        child: governorate == null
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
                selectedMode: widget.selectedMode,
                onQueryChanged: (value) => setState(() => _query = value),
                onBack: () => setState(() {
                  _governorate = null;
                  _query = '';
                }),
              ),
      ),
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
    final lang = context.langCode;
    final normalized = normalizeArabic(query);
    return AsyncView<List<Governorate>>(
      value: ref.watch(governoratesProvider),
      onRetry: () => ref.invalidate(governoratesProvider),
      builder: (availableGovernorates) {
        final governorateChoices = [
          ...availableGovernorates.where((item) => item.id == 'minya'),
          ...availableGovernorates.where((item) => item.id != 'minya'),
        ];
        final matches = governorateChoices
            .where(
              (region) =>
                  normalized.isEmpty ||
                  region.name.values.values.any(
                    (name) => normalizeArabic(name).contains(normalized),
                  ),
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
                      decoration: appInputDecoration(
                        context,
                        l10n.searchHint,
                      ).copyWith(prefixIcon: const Icon(Icons.search)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildGovernorates(context, matches, lang, onPicked),
            ),
          ],
        );
      },
    );
  }
}

Widget _buildGovernorates(
  BuildContext context,
  List<Governorate> matches,
  String languageCode,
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
        title: item.name.of(languageCode),
        icon: Icons.location_city_outlined,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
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
    required this.selectedMode,
    required this.onQueryChanged,
    required this.onBack,
  });

  final Governorate governorate;
  final String query;
  final bool metroOnly;
  final bool planTripRegionsOnly;
  final TransitMode? selectedMode;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final normalized = query.trim().toLowerCase();
    final region = planTripRegionById(governorate.id);
    final stationProvider = metroOnly
        ? metroStationsProvider
        : planTripRegionsOnly
        ? planTripStationsProvider
        : stationsProvider;
    void retryStations() {
      if (planTripRegionsOnly) {
        ref.invalidate(planTripStationsProvider);
      } else if (metroOnly) {
        ref.invalidate(metroStationsProvider);
      } else {
        ref.invalidate(stationsProvider);
      }
    }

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
                  l10n.placesIn(governorate.name.of(lang)),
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
              decoration: appInputDecoration(
                context,
                l10n.stationSearchHint,
              ).copyWith(prefixIcon: const Icon(Icons.search)),
            ),
          ),
        ),
        Expanded(
          child: AsyncView<List<Station>>(
            value: ref.watch(stationProvider),
              onRetry: retryStations,
            builder: (all) {
              final showMetroNames =
                  metroOnly || selectedMode == TransitMode.metro;
              final candidates = all.where((station) {
                final inRegion = region == null
                    ? station.governorateId == governorate.id
                    : region.governorateIds.contains(station.governorateId);
                final matchesMode = metroOnly
                    ? station.isMetro
                    : selectedMode == null ||
                          station.modes.contains(selectedMode);
                final matchesQuery =
                    normalized.isEmpty ||
                    station.name.values.values.any(
                      (name) =>
                          name.toLowerCase().contains(normalized) ||
                          (showMetroNames &&
                              cleanMetroStationName(name)
                                  .toLowerCase()
                                  .contains(normalized)),
                    );
                return inRegion && matchesMode && matchesQuery;
              }).toList();
              candidates.sort((a, b) {
                final firstName = showMetroNames
                    ? cleanMetroStationName(
                        a.name.values['ar'] ?? a.name.of('ar'),
                      )
                    : a.name.of(lang);
                final secondName = showMetroNames
                    ? cleanMetroStationName(
                        b.name.values['ar'] ?? b.name.of('ar'),
                      )
                    : b.name.of(lang);
                return firstName.compareTo(secondName);
              });
              final stations = candidates;
              if (stations.isEmpty) {
                if (all.isEmpty) {
                  return _NoStations(
                    message: 'لا توجد محطات',
                    retryLabel: l10n.retry,
                    onRetry: retryStations,
                  );
                }
                if (planTripRegionsOnly &&
                    region != null &&
                    selectedMode != TransitMode.train) {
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
                        lang == 'ar'
                            ? 'لا توجد محطات مطابقة'
                            : l10n.noNearbyStations,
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
                  if (stations.any((station) => station.isDemo))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Chip(
                          avatar: const Icon(Icons.info_outline, size: 18),
                          label: Text(l10n.demoDataBadge),
                        ),
                      ),
                    ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: stations.length,
                      separatorBuilder: (context, index) => const Divider(),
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
                                if (station.isDemo) l10n.demoDataBadge,
                              ].join(' · ');
                        return AppListRow(
                          title: showMetroNames
                              ? metroStationDisplayName(
                                  context,
                                  station.name.values['ar'] ??
                                      station.name.of('ar'),
                                )
                              : stationDisplayName(
                                  context,
                                  station.name.of(lang),
                                ),
                          subtitle: subtitle == null || subtitle.isEmpty
                              ? null
                              : subtitle,
                          icon:
                              station.modes.firstOrNull?.icon ??
                              Icons.place_outlined,
                          trailing: metroOnly
                              ? null
                              : DataSourceBadge(source: station.source.json),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(16),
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
            context.l10n.comingSoon,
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
            if (nearest.isDemo) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(context.l10n.demoDataBadge),
            ],
          ],
        ],
      ),
    );
  }
}
