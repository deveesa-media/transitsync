import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/trip.dart';
import '../../core/motion/count_up.dart';
import '../../core/motion/motion_icon_switcher.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/crowd_badge.dart';
import '../../core/widgets/mode_ui.dart';
import '../../core/widgets/ticket_card.dart';

/// One trip option, drawn as a ticket.
class TripResultCard extends ConsumerWidget {
  const TripResultCard({
    super.key,
    required this.trip,
    required this.isFastest,
    required this.query,
    required this.fromName,
    required this.toName,
  });

  final Trip trip;
  final bool isFastest;
  final TripQuery query;
  final String fromName;
  final String toName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final muted = colors.onSurfaceVariant;

    final savedRoutes = ref.watch(savedRoutesProvider);
    final isSaved = savedRoutes.any(
      (route) => route.id == '${query.fromId}|${query.toId}|${trip.id}',
    );
    Future<void> saveRoute() async {
      await ref
          .read(savedRoutesProvider.notifier)
          .save(
            SavedRoute(
              id: '${query.fromId}|${query.toId}|${trip.id}',
              fromId: query.fromId,
              toId: query.toId,
              fromName: fromName,
              toName: toName,
              trip: trip,
              source: trip.crowdSource.name == 'predicted'
                  ? 'simulation'
                  : 'official',
              savedAt: DateTime.now(),
            ),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.routeSaved)));
      }
    }

    final tripPath = Uri(
      path: '/trip/${Uri.encodeComponent(trip.id)}',
      queryParameters: {
        'from': query.fromId,
        'to': query.toId,
        'fromName': fromName,
        'toName': toName,
      },
    ).toString();
    return TicketCard(
      onTap: () => context.push(tripPath),
      stub: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          CountUp(
            value: trip.totalMinutes.toDouble(),
            style: AppNumbers.display(
              context,
              size: 44,
              color: colors.onPrimary,
            ),
          ),
          Text(
            l10n.minUnit,
            style: context.text.titleMedium?.copyWith(color: colors.onPrimary),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          if (isFastest)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: colors.onSurface,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.fastestTag,
                style: context.text.bodyMedium?.copyWith(
                  color: colors.surface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Text(
            l10n.waitMinutes(trip.waitMinutes),
            style: context.text.titleMedium,
          ),
          Text(
            '${l10n.transfersCount(trip.transfers)} · '
            '${l10n.departsAt(formatClock(trip.departureMinuteOfDay))}',
            style: context.text.bodyMedium?.copyWith(color: muted),
          ),
          Row(
            spacing: 6,
            children: [
              Icon(
                trip.isLive ? Icons.sensors : Icons.schedule,
                size: 18,
                color: muted,
              ),
              Text(
                trip.isLive ? l10n.statusLive : l10n.statusScheduled,
                style: context.text.bodyMedium?.copyWith(color: muted),
              ),
            ],
          ),
          CrowdBadge(level: trip.crowd, source: trip.crowdSource),
          const SizedBox(height: AppSpacing.xs),
          Row(
            spacing: 6,
            children: [
              for (final mode in trip.modes) ModeIcon(mode: mode, size: 30),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: saveRoute,
              icon: MotionIconSwitcher(
                icon: isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
                state: isSaved,
                size: 18,
              ),
              label: Text(l10n.saveRoute),
            ),
          ),
        ],
      ),
    );
  }
}
