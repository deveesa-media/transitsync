import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/backend_trip.dart';
import '../../core/models/map_journey.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';

class BackendTripCard extends ConsumerWidget {
  const BackendTripCard({super.key, required this.trip, this.onShowOnMap});

  final BackendTrip trip;
  final VoidCallback? onShowOnMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isFavorite = ref
        .watch(favoritesProvider)
        .trips
        .any((saved) => saved.favoriteId == trip.favoriteId);
    final stations = ref.watch(stationsProvider).asData?.value ?? const [];
    String stationName(String code, String arabicFallback) {
      final station = stations
          .where(
            (candidate) => candidate.id.toLowerCase() == code.toLowerCase(),
          )
          .firstOrNull;
      if (station != null) {
        return stationDisplayName(
          context,
          station.name.of(context.langCode),
          fallbackName: station.name.of('en'),
        );
      }
      final name = arabicFallback.trim();
      return stationDisplayName(context, name.isNotEmpty ? name : code);
    }

    final favoriteActionLabel = isFavorite
        ? l10n.tripFavoriteRemove
        : l10n.tripFavoriteAdd;
    final lineName = switch (trip.line.toUpperCase()) {
      'M1' => l10n.adminLineOne,
      'M2' => l10n.adminLineTwo,
      'M3' => l10n.adminLineThree,
      _ => trip.line,
    };

    return Directionality(
      textDirection: context.langCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BorderedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.aiChatRouteEndpoints(
                          stationName(trip.fromCode, trip.fromNameAr),
                          stationName(trip.toCode, trip.toNameAr),
                        ),
                        softWrap: true,
                        textAlign: TextAlign.start,
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: favoriteActionLabel,
                      onPressed: () =>
                          ref.read(favoritesProvider.notifier).toggleTrip(trip),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? context.colors.error : null,
                      ),
                    ),
                  ],
                ),
                if (trip.departureTime != null)
                  Text(
                    l10n.tripDepartureTime(trip.departureTime!),
                    softWrap: true,
                  ),
                Text(lineName, softWrap: true),
                Text(l10n.durationShort(trip.durationMin), softWrap: true),
                Text(l10n.transfersCount(trip.transfers), softWrap: true),
                if (onShowOnMap != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: onShowOnMap,
                      icon: Icon(
                        Icons.map_outlined,
                        color: context.colors.primary,
                      ),
                      label: Text(
                        l10n.tripShowOnMap,
                        style: TextStyle(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              top: AppSpacing.xs,
            ),
            child: Text(
              l10n.historicalScheduleNotice,
              softWrap: true,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void showTripOnMap(BuildContext context, BackendTrip trip) {
    unawaited(
      context.push<void>(
        '/map?metroOnly=true',
        extra: MapJourney(
          segments: [
            MapJourneySegment(
              fromName: trip.fromNameAr,
              toName: trip.toNameAr,
              line: trip.line,
              fromCode: trip.fromCode,
              toCode: trip.toCode,
            ),
          ],
        ),
      ),
    );
  }
}
