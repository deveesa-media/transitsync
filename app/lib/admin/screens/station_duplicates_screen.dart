import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth_provider.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../station_duplicate_report.dart';
import '../../core/utils/context_extensions.dart';
import '../widgets/admin_page.dart';

class StationDuplicatesScreen extends ConsumerStatefulWidget {
  const StationDuplicatesScreen({super.key});

  @override
  ConsumerState<StationDuplicatesScreen> createState() =>
      _StationDuplicatesScreenState();
}

class _StationDuplicatesScreenState
    extends ConsumerState<StationDuplicatesScreen> {
  bool _merging = false;
  _StationMergeReport? _lastReport;

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(
      firestoreAdminStationDuplicateCandidatesProvider,
    );
    final seedIds = ref.watch(canonicalStationIdsProvider);

    return AdminPage(
      title: context.l10n.adminDuplicateReportTitle,
      children: [
        Text(
          context.l10n.adminDuplicateReportDescription,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        stations.when(
          data: (items) => seedIds.when(
            data: (protectedIds) => _buildReport(items, protectedIds),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) {
              debugPrint(
                'Loading unified stations for duplicate report failed: '
                '$error\n$stackTrace',
              );
              return _errorMessage(context.l10n.adminDuplicateSeedLoadError);
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint(
              'Loading Firestore stations for duplicate report failed: '
              '$error\n$stackTrace',
            );
            return _errorMessage(context.l10n.adminDuplicateCloudLoadError);
          },
        ),
      ],
    );
  }

  Widget _buildReport(
    List<StationDuplicateCandidate> stations,
    Set<String> seedIds,
  ) {
    final plan = buildStationAutoMergePlan(stations, seedIds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CountCard(
              label: context.l10n.adminDuplicateAllRecords,
              count: stations.length,
            ),
            _CountCard(
              label: context.l10n.adminDuplicateAutoCandidates,
              count: plan.autoMerges.length,
            ),
            _CountCard(
              label: context.l10n.adminDuplicateManualPairs,
              count: plan.reviewPairs.length,
            ),
          ],
        ),
        if (_lastReport case final report?) ...[
          const SizedBox(height: 12),
          _lastRunCard(report),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/stations'),
              icon: const Icon(Icons.arrow_back),
              label: Text(context.l10n.adminDuplicateBackToStations),
            ),
            const Spacer(),
            FilledButton.icon(
              key: const ValueKey<String>('station_duplicates_auto_merge'),
              onPressed: _merging || plan.autoMerges.isEmpty
                  ? null
                  : () => _confirmAndMerge(plan, seedIds),
              icon: _merging
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.merge_type),
              label: Text(
                _merging
                    ? context.l10n.adminDuplicateMergeInProgress
                    : context.l10n.adminDuplicateMergeAll,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (plan.autoMerges.isNotEmpty) ...[
          Text(
            context.l10n.adminDuplicateSuggestedMerges,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          for (final merge in plan.autoMerges) _autoMergeCard(merge),
          const SizedBox(height: 8),
          Text(context.l10n.adminDuplicateCanonicalExplanation),
          const SizedBox(height: 20),
        ],
        Text(
          context.l10n.adminDuplicateNeedsReview,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (plan.reviewPairs.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l10n.adminDuplicateNoReviewPairs),
            ),
          )
        else
          for (final pair in plan.reviewPairs) _reviewPairCard(pair, seedIds),
      ],
    );
  }

  Widget _autoMergeCard(StationAutoMergePair merge) => Card(
    key: ValueKey<String>('auto_merge_${merge.alias.id}'),
    margin: const EdgeInsets.only(bottom: 8),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${merge.canonical.name} • '
            '${context.l10n.adminDuplicateDistance(context.localizeDigits('${merge.distanceMeters.round()}'))}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(context.l10n.adminDuplicateCanonicalId(merge.canonical.id)),
          Text(context.l10n.adminDuplicateAliasId(merge.alias.id)),
          Text(
            context.l10n.adminDuplicateCanonicalCoordinates(
              context.localizeDigits('${merge.canonical.lat}'),
              context.localizeDigits('${merge.canonical.lng}'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _reviewPairCard(
    StationDuplicatePair pair,
    Set<String> seedIds,
  ) => Card(
    key: ValueKey<String>('manual_review_${pair.key}'),
    margin: const EdgeInsets.only(bottom: 8),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${context.l10n.adminDuplicateDistance(context.localizeDigits('${pair.distanceMeters.round()}'))} • ${_reviewReason(pair, seedIds)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final first = _stationSummary(pair.first, seedIds);
              final second = _stationSummary(pair.second, seedIds);
              if (constraints.maxWidth < 680) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [first, const SizedBox(height: 8), second],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: first),
                  const SizedBox(width: 12),
                  Expanded(child: second),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _stationSummary(
    StationDuplicateCandidate station,
    Set<String> seedIds,
  ) => Card(
    margin: EdgeInsets.zero,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            station.name ?? context.l10n.adminDuplicateNameUnavailable,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (station.englishName?.isNotEmpty == true)
            Text(station.englishName!),
          Text(
            context.l10n.adminDuplicateGovernorate(
              station.governorate ??
                  context.l10n.adminDuplicateGovernorateUnknown,
            ),
          ),
          Text(
            context.l10n.adminDuplicateCoordinates(
              context.localizeDigits('${station.lat}'),
              context.localizeDigits('${station.lng}'),
            ),
          ),
          Text(context.l10n.adminDuplicateId(station.id)),
          Text(
            seedIds.contains(station.id)
                ? context.l10n.adminDuplicateFromSource
                : context.l10n.adminDuplicateOtherRecord,
          ),
        ],
      ),
    ),
  );

  String _reviewReason(StationDuplicatePair pair, Set<String> seedIds) {
    if (!seedIds.contains(pair.first.id) || !seedIds.contains(pair.second.id)) {
      return context.l10n.adminDuplicateOutsideSource;
    }
    if (pair.distanceMeters >= 100) {
      return context.l10n.adminDuplicateDistanceReview;
    }
    if (pair.first.name != pair.second.name) {
      return context.l10n.adminDuplicateNamesDiffer;
    }
    return context.l10n.adminDuplicateSpatialOverlap;
  }

  Widget _lastRunCard(_StationMergeReport report) => Card(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.adminDuplicateLastMergeResult,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.adminDuplicateMergedCount(
              context.localizeDigits('${report.autoMergedCount}'),
            ),
          ),
          Text(
            context.l10n.adminDuplicateRemainingCount(
              context.localizeDigits('${report.manualReviewCount}'),
            ),
          ),
          if (report.failures.isNotEmpty) ...[
            Text(
              context.l10n.adminDuplicateFailedCount(
                context.localizeDigits('${report.failures.length}'),
              ),
            ),
            for (final failure in report.failures) Text(failure),
          ],
        ],
      ),
    ),
  );

  Future<void> _confirmAndMerge(
    StationAutoMergePlan plan,
    Set<String> seedIds,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminDuplicateConfirmTitle),
        content: Text(
          context.l10n.adminDuplicateConfirmMessage(
            context.localizeDigits('${plan.autoMerges.length}'),
            context.localizeDigits('${plan.reviewPairs.length}'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.adminDuplicateGoBack),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.adminDuplicateExecute),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _merging = true);
    try {
      final currentUser = ref.read(adminFirebaseAuthProvider).currentUser;
      if (currentUser == null) {
        throw StateError(context.l10n.adminDuplicateAdminRequired);
      }
      final result = await ref
          .read(firestoreAdminServiceProvider)
          .mergeStationAliases(
            merges: plan.autoMerges,
            seedIds: seedIds,
            changedBy: currentUser.uid,
          );
      final remainingPlan = buildStationAutoMergePlan(
        result.remainingCandidates,
        seedIds,
      );
      if (!mounted) return;
      setState(() {
        _merging = false;
        _lastReport = _StationMergeReport(
          autoMergedCount: result.autoMergedCount,
          manualReviewCount: remainingPlan.reviewPairs.length,
          failures: result.failures,
        );
      });
      ref.invalidate(firestoreAdminStationDuplicateCandidatesProvider);
      final message = result.failures.isEmpty
          ? context.l10n.adminDuplicateMergeSuccess(
              context.localizeDigits('${result.autoMergedCount}'),
            )
          : context.l10n.adminDuplicateMergePartial(
              context.localizeDigits('${result.autoMergedCount}'),
              context.localizeDigits('${result.failures.length}'),
            );
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on Object catch (error, stackTrace) {
      debugPrint('Station duplicate merge failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _merging = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminDuplicateMergeError)),
      );
    }
  }

  Widget _errorMessage(String message) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}

class _StationMergeReport {
  const _StationMergeReport({
    required this.autoMergedCount,
    required this.manualReviewCount,
    required this.failures,
  });

  final int autoMergedCount;
  final int manualReviewCount;
  final List<String> failures;
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          Text(
            context.localizeDigits('$count'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
    ),
  );
}
