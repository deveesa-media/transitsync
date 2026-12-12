import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/admin_trip_feedback.dart';
import '../../core/models/rating_record.dart';
import '../../core/models/passenger_rating.dart';
import '../../core/providers/admin_live_provider.dart';
import '../../core/providers/admin_ratings_provider.dart';
import '../../core/providers/passenger_rating_provider.dart';
import '../../core/providers/firestore_trip_feedback_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../admin_live_service.dart';
import '../admin_strings.dart';
import '../admin_transit_catalog.dart';
import '../firestore_admin_provider.dart';
import '../widgets/admin_page.dart';
import '../widgets/admin_live_disabled_notice.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(adminTransitCatalogProvider);
    final liveServerConfigured = ref.watch(adminLiveServerConfiguredProvider);
    final events = liveServerConfigured
        ? ref.watch(adminLiveEventsProvider)
        : const AsyncData<List<AdminLiveEvent>>([]);
    final reports = liveServerConfigured
        ? ref.watch(adminAiReportsProvider)
        : const AsyncData<List<AdminAiReport>>([]);
    final ratings = liveServerConfigured
        ? ref.watch(adminRatingsProvider)
        : const AsyncData<List<RatingRecord>>([]);
    final passengerRatings = ref.watch(adminPassengerRatingsProvider);
    final firestoreRatings = ref.watch(firestoreTripFeedbackProvider);
    final trips = liveServerConfigured
        ? ref.watch(firestoreAdminTripCountProvider)
        : const AsyncData<int?>(null);
    final strings = AdminStrings.of(context);
    final l10n = strings.l10n;

    if (liveServerConfigured) {
      ref.listen(adminLiveEventsProvider, (previous, next) {
        final previousIds =
            previous?.asData?.value.map((event) => event.id).toSet() ??
            const <int>{};
        final incoming = next.asData?.value ?? const <AdminLiveEvent>[];
        if (incoming.any(
          (event) => event.isLive && !previousIds.contains(event.id),
        )) {
          if (incoming.any(
            (event) =>
                event.isLive &&
                !previousIds.contains(event.id) &&
                event.eventType == 'rating.created',
          )) {
            ref.invalidate(adminRatingsProvider);
          }
          if (incoming.any(
            (event) =>
                event.isLive &&
                !previousIds.contains(event.id) &&
                event.eventType == 'report.created',
          )) {
            ref.invalidate(adminAiReportsProvider);
          }
        }
      });
    }

    return catalog.when(
      loading: () => Center(child: Text(l10n.adminOverviewLoading)),
      error: (error, _) => Center(
        child: Text(
          l10n.adminOverviewLoadError,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (data) => AdminPage(
        title: l10n.adminOverviewTitle,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < 700
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewStations,
                    value: '${data.metrics.stationCount}',
                    icon: Icons.train_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewTrainPairs,
                    value: '${data.metrics.trainPairCount}',
                    icon: Icons.route_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewVerifiedFares,
                    value: '${data.metrics.verifiedFareCount}',
                    icon: Icons.payments_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewVerifiedCoordinates,
                    value:
                        '${data.metrics.verifiedCoordinateCount} / ${data.metrics.coordinateTarget}',
                    icon: Icons.location_on_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewManualReview,
                    value: '${data.metrics.todoManualCount}',
                    icon: Icons.pending_actions_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    title: l10n.adminOverviewTransportModes,
                    value: l10n.adminOverviewModeCount('5'),
                    icon: Icons.directions_transit_outlined,
                    details: [
                      l10n.modeTrain,
                      l10n.modeMetro,
                      l10n.modeMonorail,
                      l10n.modeElectricTrain,
                      l10n.modeBrt,
                    ],
                  ),
                ],
              );
            },
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => context.push('/stations/add'),
                icon: const Icon(Icons.add),
                label: Text(l10n.adminOverviewAddStation),
              ),
              FilledButton.tonalIcon(
                onPressed: () => context.push('/fares/add'),
                icon: const Icon(Icons.payments_outlined),
                label: Text(l10n.adminOverviewAddFare),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            l10n.adminAiReportsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (liveServerConfigured) ...[
            trips.when(
              data: (count) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.adminOverviewTotalTrips),
                  Text('${count ?? l10n.adminDashboardTrendUnavailable}'),
                ],
              ),
              loading: () => Text(l10n.adminOverviewLoadingTrips),
              error: (error, _) => Text(
                l10n.adminOverviewTripsLoadError,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            reports.when(
              data: (items) => items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l10n.adminLiveFeedEmpty),
                    )
                  : Column(
                      children: [
                        for (final report in items)
                          _ReportCard(
                            report: report,
                            isLive:
                                events.asData?.value.any(
                                  (event) =>
                                      event.isLive &&
                                      event.resourceId == report.id &&
                                      event.eventType == 'report.created',
                                ) ??
                                false,
                            strings: strings,
                          ),
                      ],
                    ),
              loading: () => Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l10n.adminOverviewLoadingReports),
              ),
              error: (error, stackTrace) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    l10n.adminLiveFeedUnavailable,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                );
              },
            ),
          ] else
            const AdminLiveDisabledNotice(),
          const SizedBox(height: 16),
          Text(
            l10n.adminLiveEventsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (liveServerConfigured)
            _RatingsList(
              ratings: ratings,
              events: events.asData?.value ?? const [],
              strings: strings,
            )
          else
            const AdminLiveDisabledNotice(),
          const SizedBox(height: 16),
          Text(
            l10n.adminPassengerRatingsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          passengerRatings.when(
            data: (items) => items.isEmpty
                ? Text(l10n.adminRatingsEmpty)
                : Column(
                    children: [
                      for (final rating in items)
                        _PassengerRatingCard(rating: rating),
                    ],
                  ),
            loading: () => Text(l10n.adminOverviewLoadingRatings),
            error: (error, stackTrace) {
              return Text(
                l10n.adminLiveFeedUnavailable,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.adminRatingsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          firestoreRatings.when(
            data: (items) => items.isEmpty
                ? Text(l10n.adminRatingsEmpty)
                : Column(
                    children: [
                      for (final rating in items)
                        _FirestoreRatingCard(rating: rating),
                    ],
                  ),
            loading: () => Text(l10n.adminOverviewLoadingRatings),
            error: (error, stackTrace) {
              return Text(
                l10n.adminLiveFeedUnavailable,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FirestoreRatingCard extends StatelessWidget {
  const _FirestoreRatingCard({required this.rating});

  final AdminTripFeedback rating;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final submittedAt = rating.submittedAt;
    final submittedDate =
        '${localizations.formatMediumDate(submittedAt)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(submittedAt))}';
    final starColor = Theme.of(context).colorScheme.primary;

    return Card(
      child: ListTile(
        title: Text(rating.tripName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.adminRatingTripLabel}: ${rating.tripId}'),
            if (rating.note?.isNotEmpty == true) Text(rating.note!),
            Text('${l10n.adminRatingUserLabel}: ${rating.userLabel}'),
            Text('${l10n.adminRatingDateLabel}: $submittedDate'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 0; star < rating.rating; star++)
              Icon(Icons.star, size: 16, color: starColor),
            const SizedBox(width: 4),
            Text('${rating.rating}/5'),
          ],
        ),
      ),
    );
  }
}

class _PassengerRatingCard extends StatelessWidget {
  const _PassengerRatingCard({required this.rating});

  final PassengerRating rating;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final submittedAt = rating.createdAt;
    final submittedDate =
        '${localizations.formatMediumDate(submittedAt)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(submittedAt))}';
    final starColor = Theme.of(context).colorScheme.primary;

    return Card(
      child: ListTile(
        title: Text('${rating.from} → ${rating.to}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (rating.note.isNotEmpty) Text(rating.note),
            Text('${l10n.adminRatingUserLabel}: ${rating.userId}'),
            Text('${l10n.adminRatingDateLabel}: $submittedDate'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 0; star < rating.stars; star++)
              Icon(Icons.star, size: 16, color: starColor),
            const SizedBox(width: 4),
            Text('${rating.stars}/5'),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.isLive,
    required this.strings,
  });

  final AdminAiReport report;
  final bool isLive;
  final AdminStrings strings;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(
        strings.isArabic
            ? context.l10n.adminReportedDelayRoute(
                report.fromCode,
                report.toCode,
              )
            : 'Reported delay: ${report.fromCode} → ${report.toCode}',
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${context.localizeDigits('${report.delayMinutes}')} '
            '${strings.minutesLabel(report.delayMinutes)}',
          ),
          if (report.note != null) Text(report.note!),
        ],
      ),
      trailing: isLive
          ? Badge(
              backgroundColor: Theme.of(context).colorScheme.error,
              label: Text(strings.newEventBadge),
              child: const Icon(Icons.notifications_active_outlined),
            )
          : null,
    ),
  );
}

class _RatingsList extends StatelessWidget {
  const _RatingsList({
    required this.ratings,
    required this.events,
    required this.strings,
  });

  final AsyncValue<List<RatingRecord>> ratings;
  final List<AdminLiveEvent> events;
  final AdminStrings strings;

  @override
  Widget build(BuildContext context) => ratings.when(
    data: (items) => items.isEmpty
        ? Text(strings.liveFeedEmpty)
        : Column(
            children: [
              for (final rating in items)
                Card(
                  child: ListTile(
                    title: Text(rating.tripName),
                    subtitle: rating.notes == null ? null : Text(rating.notes!),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${rating.rating} / 5'),
                        if (events.any(
                          (event) =>
                              event.isLive &&
                              event.eventType == 'rating.created' &&
                              event.resourceId == rating.ratingId,
                        )) ...[
                          const SizedBox(width: 12),
                          Badge(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .error,
                            label: Text(strings.newEventBadge),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
    loading: () => Text(strings.l10n.adminOverviewLoadingRatings),
    error: (error, stackTrace) {
      return Text(
        strings.liveFeedUnavailable,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    },
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
    this.details = const [],
  });

  final double width;
  final String title;
  final String value;
  final IconData icon;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const amber = Color(0xFFF59E0B);
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: amber),
                  const SizedBox(width: 8),
                  Expanded(child: Text(title)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: amber,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final detail in details)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(detail),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
