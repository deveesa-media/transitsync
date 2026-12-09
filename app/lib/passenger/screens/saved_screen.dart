import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/backend_trip.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_list_row.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../core/widgets/station_name_label.dart';
import '../../theme/app_theme.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final places = ref.watch(placesProvider);
    final favorites = ref.watch(favoritesProvider);
    final savedRoutes = ref.watch(savedRoutesProvider);
    final dataset = ref.watch(localTransitDatasetProvider).asData?.value;
    String favoriteStationName(String id) {
      final station = dataset?.station(id);
      if (station == null) return l10n.savedItemUnavailable;
      return stationDisplayName(
        context,
        station.nameAr,
        fallbackName: station.nameEn,
      );
    }

    String favoriteLineName(String id) {
      final name = dataset?.lines
          .where((line) => line.id == id)
          .firstOrNull
          ?.name(context.langCode);
      if (name == null) return l10n.savedItemUnavailable;
      if (context.langCode != 'ar' &&
          RegExp(r'[\u0600-\u06ff]').hasMatch(name)) {
        return LocalizedText({'ar': name}).of(context.langCode);
      }
      return name;
    }

    String savedRouteStationName(String id, String fallbackName) {
      final station = dataset?.station(id);
      if (station != null) {
        return stationDisplayName(
          context,
          station.nameAr,
          fallbackName: station.nameEn,
        );
      }
      return LocalizedText({'ar': fallbackName}).of(context.langCode);
    }

    final favoriteItems = <Widget>[
      for (final id in favorites.stationIds)
        AppListRow(
          title: favoriteStationName(id),
          icon: Icons.place_outlined,
          showArrow: false,
        ),
      for (final id in favorites.lineIds)
        AppListRow(
          title: favoriteLineName(id),
          icon: Icons.route_outlined,
          showArrow: false,
        ),
      for (final trip in favorites.trips)
        _favoriteTripRow(context, trip, dataset),
    ];

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.savedItemsTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SavedSection(
                  title: l10n.savedPlacesTitle,
                  children: places.isEmpty
                      ? [Text(l10n.emptySavedPlaces)]
                      : [
                          for (final place in places)
                            AppListRow(
                              title: place.name,
                              icon: Icons.place_outlined,
                              showArrow: false,
                            ),
                        ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SavedSection(
                  title: l10n.favoritesTitle,
                  children: favoriteItems.isEmpty
                      ? [Text(l10n.emptyFavorites)]
                      : favoriteItems,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SavedSection(
                  title: l10n.savedRoutesTitle,
                  children: savedRoutes.isEmpty
                      ? [Text(l10n.emptySavedRoutes)]
                      : [
                          for (final route in savedRoutes)
                            AppListRow(
                              title:
                                  '${savedRouteStationName(route.fromId, route.fromName)} → '
                                  '${savedRouteStationName(route.toId, route.toName)}',
                              subtitle: route.source,
                              icon: Icons.bookmark_outline,
                              showArrow: false,
                            ),
                        ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _favoriteTripRow(
  BuildContext context,
  BackendTrip trip,
  TransitDataset? dataset,
) => AppListRow(
  title:
      '${_savedRouteStationName(context, dataset, trip.fromCode, trip.fromNameAr)} → '
      '${_savedRouteStationName(context, dataset, trip.toCode, trip.toNameAr)}',
  subtitle: _savedLineName(context, dataset, trip.line),
  icon: Icons.route_outlined,
  showArrow: false,
);

String _savedRouteStationName(
  BuildContext context,
  TransitDataset? dataset,
  String id,
  String fallbackName,
) {
  final station = dataset?.station(id);
  return station == null
      ? stationDisplayName(context, fallbackName)
      : stationDisplayName(
          context,
          station.nameAr,
          fallbackName: station.nameEn,
        );
}

String _savedLineName(
  BuildContext context,
  TransitDataset? dataset,
  String id,
) {
  final line = dataset?.lines.where((line) => line.id == id).firstOrNull;
  if (line != null) {
    return LocalizedText({'ar': line.nameAr, 'en': line.nameEn})
        .of(context.langCode);
  }
  return LocalizedText({'ar': id}).of(context.langCode);
}

class _SavedSection extends StatelessWidget {
  const _SavedSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: AppTextStyles.sectionHeader(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.tealColor,
        ).copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: AppSpacing.sm),
      ...children,
    ],
  );
}
