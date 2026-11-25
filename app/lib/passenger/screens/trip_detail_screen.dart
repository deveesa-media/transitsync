import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/trip.dart';
import '../../core/models/local_transit_data.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/count_up.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/crowd_badge.dart';
import '../../core/widgets/demo_data_note.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/ride_feedback.dart';
import '../widgets/trip_timeline.dart';

class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({
    super.key,
    required this.tripId,
    this.fromId,
    this.toId,
    this.fromName,
    this.toName,
    this.savedRoute,
  });

  final String tripId;
  final String? fromId;
  final String? toId;
  final String? fromName;
  final String? toName;
  final SavedRoute? savedRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.tripTitle)),
      body: SafeArea(
        child: ContentWidth(
          child: AsyncView<Trip?>(
            value: savedRoute == null
                ? ref.watch(tripDetailProvider(tripId))
                : AsyncData(savedRoute!.trip),
            onRetry: savedRoute == null
                ? () => ref.invalidate(tripDetailProvider(tripId))
                : null,
            builder: (trip) {
              if (trip == null) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Center(
                    child: Text(l10n.noTrips, style: context.text.titleMedium),
                  ),
                );
              }
              return _TripBody(
                trip: trip,
                queryFromId: savedRoute?.fromId ?? fromId,
                queryToId: savedRoute?.toId ?? toId,
                fromName: savedRoute?.fromName ?? fromName,
                toName: savedRoute?.toName ?? toName,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TripBody extends ConsumerWidget {
  const _TripBody({
    required this.trip,
    required this.queryFromId,
    required this.queryToId,
    required this.fromName,
    required this.toName,
  });

  final Trip trip;
  final String? queryFromId;
  final String? queryToId;
  final String? fromName;
  final String? toName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Reveal(
          child: BorderedCard(
            color: colors.primary,
            hardShadow: true,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountUp(
                      value: trip.totalMinutes.toDouble(),
                      style: AppNumbers.display(
                        context,
                        size: 64,
                        color: colors.onPrimary,
                      ),
                    ),
                    Text(
                      l10n.minUnit,
                      style: context.text.titleMedium?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        l10n.arriveAt(formatClock(trip.arrivalMinuteOfDay)),
                        style: context.text.titleMedium?.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                      Text(
                        l10n.transfersCount(trip.transfers),
                        style: context.text.bodyLarge?.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [CrowdBadge(level: trip.crowd, source: trip.crowdSource)],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.waitMinutes(trip.waitMinutes),
          style: context.text.titleLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        TripTimeline(legs: trip.legs),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: queryFromId == null || queryToId == null
              ? null
              : () async {
                  final routeId = '$queryFromId|$queryToId|${trip.id}';
                  await ref
                      .read(savedRoutesProvider.notifier)
                      .save(
                        SavedRoute(
                          id: routeId,
                          fromId: queryFromId!,
                          toId: queryToId!,
                          fromName:
                              fromName ??
                              (trip.legs.isEmpty
                                  ? queryFromId!
                                  : trip.legs.first.from.of(context.langCode)),
                          toName:
                              toName ??
                              (trip.legs.isEmpty
                                  ? queryToId!
                                  : trip.legs.last.to.of(context.langCode)),
                          trip: trip,
                          source: trip.crowdSource.name == 'predicted'
                              ? 'simulation'
                              : 'official',
                          savedAt: DateTime.now(),
                        ),
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.routeSaved)));
                  }
                },
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(l10n.saveRoute),
        ),
        const SizedBox(height: AppSpacing.lg),
        Reveal(
          delay: Duration(milliseconds: 400 + trip.legs.length * 380),
          child: const RideFeedback(),
        ),
        const SizedBox(height: AppSpacing.lg),
        const DemoDataNote(),
      ],
    );
  }
}
