import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/trip.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/count_up.dart';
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
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.tripTitle)),
      body: SafeArea(
        child: ContentWidth(
          child: AsyncView<Trip?>(
            value: ref.watch(tripDetailProvider(tripId)),
            onRetry: () => ref.invalidate(tripDetailProvider(tripId)),
            builder: (trip) {
              if (trip == null) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Center(
                    child: Text(l10n.noTrips, style: context.text.titleMedium),
                  ),
                );
              }
              return _TripBody(trip: trip);
            },
          ),
        ),
      ),
    );
  }
}

class _TripBody extends StatelessWidget {
  const _TripBody({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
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
                    style: context.text.titleMedium
                        ?.copyWith(color: colors.onPrimary),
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
                      style: context.text.titleMedium
                          ?.copyWith(color: colors.onPrimary),
                    ),
                    Text(
                      l10n.transfersCount(trip.transfers),
                      style: context.text.bodyLarge
                          ?.copyWith(color: colors.onPrimary),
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
        Text(l10n.waitMinutes(trip.waitMinutes), style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        TripTimeline(legs: trip.legs),
        const SizedBox(height: AppSpacing.xl),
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
