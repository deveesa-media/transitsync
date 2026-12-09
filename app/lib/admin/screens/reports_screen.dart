import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/admin_live_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../admin_live_service.dart';
import '../admin_strings.dart';
import '../widgets/admin_page.dart';
import '../widgets/admin_live_disabled_notice.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveServerConfigured = ref.watch(adminLiveServerConfiguredProvider);
    final reports = liveServerConfigured
        ? ref.watch(adminAiReportsProvider)
        : const AsyncData<List<AdminAiReport>>([]);
    final strings = AdminStrings.of(context);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminNavReports,
      children: [
        Text(
          l10n.adminAiDashboardDisclosure,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (!liveServerConfigured)
          const AdminLiveDisabledNotice()
        else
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
                          DataColumn(label: Text(l10n.adminFrom)),
                          DataColumn(label: Text(l10n.adminTo)),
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
              debugPrint('Loading admin reports failed: $error\n$stackTrace');
              return BorderedCard(
                margin: EdgeInsets.zero,
                child: Text(l10n.adminLiveFeedUnavailable),
              );
            },
          ),
      ],
    );
  }

  List<DataCell> _reportCells(
    BuildContext context,
    AdminAiReport report,
    AdminStrings strings,
  ) {
    final l10n = context.l10n;
    final delay = context.localizeDigits('${report.delayMinutes}');
    return [
      DataCell(Text(report.fromCode)),
      DataCell(Text(report.toCode)),
      DataCell(
        Text(
          '$delay '
          '${strings.minutesLabel(report.delayMinutes)}',
        ),
      ),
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
              .formatMediumDate(report.reportedAt.toLocal()),
        ),
      ),
    ];
  }
}
