import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models/trip.dart';
import '../../core/models/local_transit_data.dart';
import '../../core/models/enums.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/count_up.dart';
import '../../core/motion/motion_icon_switcher.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/saved_route_codec.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/crowd_badge.dart';
import '../../core/widgets/demo_data_note.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/carbon_impact_card.dart';
import '../widgets/ride_feedback.dart';
import '../widgets/safe_trip_check_in_card.dart';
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
        top: false,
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
                    child: BorderedCard(
                      child: Text(
                        l10n.noTrips,
                        style: AppTextStyles.cardTitle(
                          color: context.colors.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }
              return Hero(
                tag: 'trip_${trip.id}',
                child: _TripBody(
                  trip: trip,
                  queryFromId: savedRoute?.fromId ?? fromId,
                  queryToId: savedRoute?.toId ?? toId,
                  fromName: savedRoute?.fromName ?? fromName,
                  toName: savedRoute?.toName ?? toName,
                ),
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

  SavedRoute _routeSnapshot(BuildContext context) {
    final startId = queryFromId!;
    final endId = queryToId!;
    return SavedRoute(
      id: '$startId|$endId|${trip.id}',
      fromId: startId,
      toId: endId,
      fromName:
          fromName ??
          (trip.legs.isEmpty
              ? startId
              : trip.legs.first.from.of(context.langCode)),
      toName:
          toName ??
          (trip.legs.isEmpty ? endId : trip.legs.last.to.of(context.langCode)),
      trip: trip,
      source: trip.crowdSource == CrowdSource.predicted
          ? 'simulation'
          : 'official',
      savedAt: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isSaved =
        queryFromId != null &&
        queryToId != null &&
        ref
            .watch(savedRoutesProvider)
            .any((route) => route.id == '$queryFromId|$queryToId|${trip.id}');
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
        const SizedBox(height: AppSpacing.lg),
        SafeTripCheckInCard(trip: trip, destinationId: queryToId),
        const SizedBox(height: AppSpacing.lg),
        CarbonImpactCard(trip: trip),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: queryFromId == null || queryToId == null
              ? null
              : () async {
                  await ref
                      .read(savedRoutesProvider.notifier)
                      .save(_routeSnapshot(context));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.routeSaved)));
                  }
                },
          icon: MotionIconSwitcher(
            icon: isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
            state: isSaved,
          ),
          label: Text(isSaved ? l10n.routeSaved : l10n.saveRoute),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: queryFromId == null || queryToId == null
              ? null
              : () async {
                  final route = _routeSnapshot(context);
                  final code = SavedRouteCodec().encode(route);
                  final modes = trip.modes
                      .map((mode) => mode.label(l10n))
                      .join(', ');
                  await SharePlus.instance.share(
                    ShareParams(
                      title: l10n.shareTrip,
                      text: [
                        l10n.shareOrigin(route.fromName),
                        l10n.shareDestination(route.toName),
                        l10n.shareModes(modes),
                        l10n.shareDuration(trip.totalMinutes),
                        l10n.shareImportCode(code),
                      ].join('\n'),
                    ),
                  );
                },
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.shareTrip),
        ),
        const SizedBox(height: AppSpacing.lg),
        Reveal(
          delay: MotionTokens.staggerDelay(
            trip.legs.length,
            initial: MotionTokens.normal,
          ),
          child: const RideFeedback(),
        ),
        const SizedBox(height: AppSpacing.lg),
        const DemoDataNote(),
      ],
    );
  }
}
