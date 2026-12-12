import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_transit_report.dart';
import '../../core/models/admin_trip_feedback.dart';
import '../../core/providers/firestore_transit_reports_provider.dart';
import '../../core/providers/firestore_trip_feedback_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../admin_strings.dart';
import '../widgets/admin_page.dart';
import '../auth_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemoMode = ref.watch(adminDemoModeProvider);
    final reports = ref.watch(firestoreTransitReportsProvider);
    final tripFeedback = ref.watch(firestoreTripFeedbackProvider);
    final strings = AdminStrings.of(context);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminNavReports,
      children: [
        Text(
          l10n.adminAiDashboardDisclosure,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (isDemoMode)
          const BorderedCard(
            margin: EdgeInsets.zero,
            child: Text(
              'Passenger reports are private and require Admin sign-in.',
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              reports.when(
                data: (items) => items.isEmpty
                    ? BorderedCard(
                        margin: EdgeInsets.zero,
                        child: Text(l10n.adminLiveFeedEmpty),
                      )
                    : BorderedCard(
                        margin: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: [
                              DataColumn(label: Text(l10n.adminAiReportsTitle)),
                              DataColumn(label: Text(l10n.adminAiReportDelay)),
                              DataColumn(label: Text(l10n.adminNotes)),
                              DataColumn(label: Text(l10n.adminFareDate)),
                            ],
                            rows: [
                              for (final report in items)
                                DataRow(
                                  key: ValueKey<String>(
                                    'admin_report_${report.id}',
                                  ),
                                  cells: _reportCells(context, report, strings),
                                ),
                            ],
                          ),
                        ),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  return BorderedCard(
                    margin: EdgeInsets.zero,
                    child: Text(l10n.adminLiveFeedUnavailable),
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                l10n.adminRatingsTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              tripFeedback.when(
                data: (items) => _tripFeedbackList(context, items),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  return BorderedCard(
                    margin: EdgeInsets.zero,
                    child: Text(l10n.adminLiveFeedUnavailable),
                  );
                },
              ),
            ],
          ),
      ],
    );
  }

  List<DataCell> _reportCells(
    BuildContext context,
    AdminTransitReport report,
    AdminStrings strings,
  ) {
    final l10n = context.l10n;
    final actualArrival = report.actualArrivalAt?.toLocal();
    final details = report.reportType == 'delay'
        ? '${context.localizeDigits('${report.delayMinutes}')} '
              '${strings.minutesLabel(report.delayMinutes!)}'
        : actualArrival == null
        ? strings.aiReportArrival
        : '${strings.aiReportArrival}: '
              '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(actualArrival))}';
    return [
      DataCell(Text(report.scheduleId)),
      DataCell(Text(details)),
      DataCell(
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            report.note ?? l10n.adminAiReportNoNote,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      DataCell(
        Text(
          MaterialLocalizations.of(context)
              .formatMediumDate(report.submittedAt.toLocal()),
        ),
      ),
    ];
  }

  Widget _tripFeedbackList(
    BuildContext context,
    List<AdminTripFeedback> items,
  ) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return BorderedCard(
        margin: EdgeInsets.zero,
        child: Text(l10n.adminRatingsEmpty),
      );
    }
    return Column(
      children: [
        for (final feedback in items)
          Card(
            child: ListTile(
              title: Text(feedback.tripName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (feedback.note?.isNotEmpty == true) Text(feedback.note!),
                  Text('${feedback.userLabel} · ${feedback.rating}/5'),
                ],
              ),
              trailing: Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(feedback.submittedAt.toLocal()),
              ),
            ),
          ),
      ],
    );
  }
}
