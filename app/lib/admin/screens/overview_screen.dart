import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/admin_live_provider.dart';
import '../../core/providers/admin_ratings_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../data/real_stations.dart';
import '../admin_strings.dart';
import '../stations_provider.dart';
import '../widgets/admin_page.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(adminStationsProvider);
    final strings = AdminStrings.of(context);
    return AdminPage(
      title: strings.overview,
      children: [
        stations.when(
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.train_outlined,
                      label: strings.realStationCount(items.length),
                      value: '${items.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _OverviewStatCard(
                      icon: Icons.people_outline,
                      label: strings.users,
                      value: '0',
                    ),
                  ),
                ],
              ),
              Text(
                strings.linesSection,
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              for (final line in realMetroLines)
                BorderedCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.train_outlined),
                    title: Text(strings.lineName(line.id)),
                    trailing: Text(
                      strings.stationCount(
                        items
                            .where((station) => station.lineId == line.id)
                            .length,
                      ),
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(strings.couldNotLoadStationData),
        ),
        const SizedBox(height: AppSpacing.md),
        const _AdminLiveFeedSection(),
        const SizedBox(height: AppSpacing.md),
        const _AiReportsSection(),
        const SizedBox(height: AppSpacing.md),
        const _TripRatingsSection(),
      ],
    );
  }
}

class _AdminLiveFeedSection extends ConsumerWidget {
  const _AdminLiveFeedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(adminLiveEventsProvider);
    final strings = AdminStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          strings.liveEventsTitle,
          style: context.text.titleLarge?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        events.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(
            strings.liveFeedUnavailable,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.error,
            ),
          ),
          data: (items) => items.isEmpty
              ? Text(strings.liveFeedEmpty)
              : Column(
                  children: [
                    for (final event in items)
                      BorderedCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: event.isLive
                              ? Badge(
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                  label: Text(strings.newEventBadge),
                                  child: const Icon(
                                    Icons.notifications_active_outlined,
                                  ),
                                )
                              : const Icon(Icons.notifications_outlined),
                          title: Text(
                            strings.eventTitle(event.eventType, event.resource),
                          ),
                          subtitle: Text(
                            [
                              event.resource,
                              if (event.resourceId != null) event.resourceId!,
                              MaterialLocalizations.of(context)
                                  .formatMediumDate(event.occurredAt.toLocal()),
                            ].join(' · '),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _AiReportsSection extends ConsumerWidget {
  const _AiReportsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(adminAiReportsProvider);
    final strings = AdminStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          strings.aiReportsTitle,
          style: context.text.titleLarge?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        reports.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(
            strings.liveFeedUnavailable,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.error,
            ),
          ),
          data: (items) => items.isEmpty
              ? Text(strings.liveFeedEmpty)
              : Column(
                  children: [
                    for (final report in items)
                      BorderedCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.train_outlined),
                          title: Text(
                            '${report.reportType == 'delay' ? strings.aiReportDelay : strings.aiReportArrival}: '
                            '${report.fromCode} → ${report.toCode}',
                          ),
                          subtitle: Text(report.note ?? strings.aiReportNoNote),
                          trailing: Text(
                            '${report.delayMinutes} ${strings.minutesLabel(report.delayMinutes)}',
                            style: context.text.titleMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _TripRatingsSection extends ConsumerWidget {
  const _TripRatingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratings = ref.watch(adminRatingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          context.l10n.adminRatingsTitle,
          style: context.text.titleLarge?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        ratings.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.errorTitle, style: context.text.bodyMedium),
              TextButton(
                onPressed: () => ref.invalidate(adminRatingsProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
          data: (items) => items.isEmpty
              ? Text(context.l10n.adminRatingsEmpty)
              : Column(
                  children: [
                    for (final rating in items)
                      BorderedCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(rating.tripName),
                          subtitle: Text(
                            [
                              '${context.l10n.feedbackUserLabel}: '
                                  '${rating.userId}',
                              MaterialLocalizations.of(context)
                                  .formatMediumDate(rating.createdAt.toLocal()),
                              if (rating.notes != null) rating.notes!,
                            ].join(' · '),
                          ),
                          trailing: Text(
                            '${rating.rating}/5',
                            style: context.text.titleMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  const _OverviewStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => BorderedCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Icon(icon, color: context.colors.primary),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
        Text(
          value,
          style: context.text.headlineSmall?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
      ],
    ),
  );
}
