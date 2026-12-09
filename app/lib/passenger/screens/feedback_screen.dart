import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/data/feedback_repository.dart';
import '../../core/models/local_transit_data.dart';
import '../../core/models/network.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/trip_feedback.dart';
import '../../core/providers/feedback_provider.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/feedback_stations_unavailable_notice.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _noteController = TextEditingController();
  int? _selectedTripIndex;
  String? _selectedStationId;
  String? _selectedLineId;
  int? _rating;
  DriverFeedback? _driverFeedback;
  FeedbackIssue? _issue;

  @override
  void initState() {
    super.initState();
    final recentTrips = ref.read(recentTripsProvider);
    if (recentTrips.isNotEmpty) {
      _selectedTripIndex = 0;
      _selectedStationId = recentTrips.first.fromId;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _selectTrip(int index, RecentTrip trip) {
    setState(() {
      _selectedTripIndex = index;
      _selectedStationId = trip.fromId;
      _selectedLineId = null;
      _rating = null;
      _driverFeedback = null;
      _issue = null;
      _noteController.clear();
    });
  }

  Future<void> _saveFeedback({
    required RecentTrip trip,
    required Station? fromStation,
    required Station? toStation,
  }) async {
    final station = [
      ?fromStation,
      if (toStation != null && toStation.id != fromStation?.id) toStation,
    ].where((item) => item.id == _selectedStationId).firstOrNull;
    final rating = _rating;
    final driverFeedback = _driverFeedback;
    final issue = _issue;
    if (station == null ||
        rating == null ||
        driverFeedback == null ||
        issue == null) {
      return;
    }

    final createdAt = DateTime.now();
    final feedback = TripFeedback(
      id: '${createdAt.microsecondsSinceEpoch}:${trip.fromId}:${trip.toId}',
      fromStationId: trip.fromId,
      toStationId: trip.toId,
      stationId: station.id,
      regionId: station.governorateId,
      tripId:
          '${trip.fromId}:${trip.toId}:${trip.usedAt.microsecondsSinceEpoch}',
      tripName: '${trip.fromName} → ${trip.toName}',
      lineId: _selectedLineId,
      rating: rating,
      driverFeedback: driverFeedback,
      issue: issue,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: createdAt,
    );

    try {
      await ref.read(feedbackRepositoryProvider).save(feedback);
    } on StateError {
      if (mounted) _showMessage(context.l10n.feedbackSaveFailure);
      return;
    } on FormatException {
      if (mounted) _showMessage(context.l10n.feedbackSaveFailure);
      return;
    }
    if (!mounted) return;
    ref.invalidate(feedbackRecordsProvider);
    try {
      await ref.read(feedbackRepositoryProvider).submitPending();
      ref.invalidate(stationRatingsProvider);
      if (mounted) _showMessage(context.l10n.feedbackSubmitted);
    } on NotConnectedException {
      if (mounted) _showMessage(context.l10n.feedbackSavedWaiting);
    } on FeedbackSubmissionException catch (error, stackTrace) {
      debugPrint('Submitting trip feedback failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.feedbackSubmitFailure);
    } on FormatException catch (error, stackTrace) {
      debugPrint('Reading trip feedback response failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.feedbackSubmitFailure);
    } on StateError catch (error, stackTrace) {
      debugPrint('Updating the feedback queue failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.feedbackSubmitFailure);
    }
    ref.invalidate(feedbackRecordsProvider);
    if (!mounted) return;
    setState(() {
      _rating = null;
      _driverFeedback = null;
      _issue = null;
      _selectedLineId = null;
      _noteController.clear();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: _onSurfaceTextStyle(context))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recentTrips = ref.watch(recentTripsProvider);
    final stations = switch (ref.watch(stationsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Station>[],
    };
    final transitDataset = switch (ref.watch(transitDatasetProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final selectedTrip =
        _selectedTripIndex == null || _selectedTripIndex! >= recentTrips.length
        ? null
        : recentTrips[_selectedTripIndex!];
    final fromStation = selectedTrip == null
        ? null
        : stations
              .where((station) => station.id == selectedTrip.fromId)
              .firstOrNull;
    final toStation = selectedTrip == null
        ? null
        : stations
              .where((station) => station.id == selectedTrip.toId)
              .firstOrNull;
    final stationChoices = [
      ?fromStation,
      if (toStation != null && toStation.id != fromStation?.id) toStation,
    ];
    final selectedNetworkStation = transitDataset?.station(
      _selectedStationId ?? '',
    );
    final lines =
        selectedNetworkStation == null
              ? <TransitLine>[]
              : transitDataset!.lines
                    .where(
                      (line) =>
                          line.city == selectedNetworkStation.city &&
                          line.stationIds.contains(selectedNetworkStation.id),
                    )
                    .toList()
          ..sort(
            (first, second) => first
                .name(context.langCode)
                .compareTo(second.name(context.langCode)),
          );

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.feedbackTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              l10n.feedbackIntro,
              style: _onSurfaceTextStyle(context, context.text.bodyMedium),
            ),
            const SizedBox(height: AppSpacing.md),
            BorderedCard(
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  Text(
                    l10n.feedbackChooseTrip,
                    style: _onSurfaceTextStyle(
                      context,
                      context.text.titleLarge,
                    ),
                  ),
                  if (recentTrips.isEmpty)
                    _buildNoTripRating(l10n)
                  else
                    _buildTripSelector(recentTrips),
                ],
              ),
            ),
            if (selectedTrip != null) ...[
              const SizedBox(height: AppSpacing.md),
              if (fromStation == null || toStation == null)
                const FeedbackStationsUnavailableNotice()
              else
                _buildForm(
                  stationChoices: stationChoices,
                  lines: lines,
                  onSave: () => _saveFeedback(
                    trip: selectedTrip,
                    fromStation: fromStation,
                    toStation: toStation,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTripSelector(List<RecentTrip> recentTrips) {
    final l10n = context.l10n;
    return AppFieldShadow(
      borderRadius: BorderRadius.circular(12),
      child: DropdownButtonFormField<int>(
        key: const ValueKey('feedback-trip-selector'),
        initialValue: _selectedTripIndex,
        decoration: _feedbackFieldDecoration(l10n.feedbackChooseTrip),
        items: [
          for (var index = 0; index < recentTrips.length; index++)
            DropdownMenuItem(
              value: index,
              child: Text(
                '${stationDisplayName(context, recentTrips[index].fromName)} → '
                '${stationDisplayName(context, recentTrips[index].toName)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _onSurfaceTextStyle(context),
              ),
            ),
        ],
        onChanged: (index) {
          if (index != null) _selectTrip(index, recentTrips[index]);
        },
      ),
    );
  }

  Widget _buildNoTripRating(AppLocalizations l10n) {
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.feedbackNoRecentTrips,
            style: _onSurfaceTextStyle(context, context.text.bodyMedium),
          ),
          Text(
            l10n.feedbackRating,
            style: _onSurfaceTextStyle(context, context.text.titleMedium),
          ),
          _buildRatingStars(l10n),
          AppFieldShadow(
            borderRadius: BorderRadius.circular(12),
            child: TextField(
              controller: _noteController,
              style: appTextFieldStyle(context)
                  .copyWith(color: context.colors.onSurface),
              maxLength: 280,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.feedbackNote,
                hintText: l10n.feedbackNoteHint,
                labelStyle: _onSurfaceTextStyle(context),
                hintStyle: _onSurfaceTextStyle(context),
                counterStyle: _onSurfaceTextStyle(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.save_outlined),
            label: Text(
              l10n.feedbackSubmit,
              style: TextStyle(color: context.colors.onPrimary),
            ),
          ),
          Text(
            l10n.feedbackLocalNotice,
            style: _onSurfaceTextStyle(context, context.text.bodySmall),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStars(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var value = 1; value <= 5; value++)
          IconButton(
            tooltip: l10n.feedbackRatingLabel(value),
            onPressed: () => setState(() => _rating = value),
            icon: Icon(
              value <= (_rating ?? 0) ? Icons.star : Icons.star_border,
              color: context.colors.primary,
              size: 32,
            ),
          ),
      ],
    );
  }

  Widget _buildForm({
    required List<Station> stationChoices,
    required List<TransitLine> lines,
    required VoidCallback onSave,
  }) {
    final l10n = context.l10n;
    final selectedStation = stationChoices
        .where((station) => station.id == _selectedStationId)
        .firstOrNull;
    final canSave =
        selectedStation != null &&
        _rating != null &&
        _driverFeedback != null &&
        _issue != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        BorderedCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.feedbackRating,
                style: _onSurfaceTextStyle(context, context.text.titleLarge),
              ),
              _buildRatingStars(l10n),
            ],
          ),
        ),
        BorderedCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.feedbackDriverQuestion,
                style: _onSurfaceTextStyle(context, context.text.titleMedium),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final value in DriverFeedback.values)
                    ChoiceChip(
                      chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                      label: Text(
                        _driverLabel(l10n, value),
                        style: _onSurfaceTextStyle(context),
                      ),
                      selected: _driverFeedback == value,
                      onSelected: (_) =>
                          setState(() => _driverFeedback = value),
                    ),
                ],
              ),
            ],
          ),
        ),
        BorderedCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.feedbackIssueQuestion,
                style: _onSurfaceTextStyle(context, context.text.titleMedium),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final value in FeedbackIssue.values)
                    ChoiceChip(
                      chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                      label: Text(
                        _issueLabel(l10n, value),
                        style: _onSurfaceTextStyle(context),
                      ),
                      selected: _issue == value,
                      onSelected: (_) => setState(() => _issue = value),
                    ),
                ],
              ),
            ],
          ),
        ),
        BorderedCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppFieldShadow(
                borderRadius: BorderRadius.circular(12),
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedStationId,
                  decoration: _feedbackFieldDecoration(
                    l10n.feedbackAffectedStation,
                  ),
                  items: [
                    for (final station in stationChoices)
                      DropdownMenuItem(
                        value: station.id,
                        child: StationNameLabel(
                          name: station.name.of(context.langCode),
                          fallbackName: station.name.of('en'),
                          style: _onSurfaceTextStyle(context),
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _selectedStationId = value;
                    _selectedLineId = null;
                  }),
                ),
              ),
              AppFieldShadow(
                borderRadius: BorderRadius.circular(12),
                child: DropdownButtonFormField<String?>(
                  initialValue: _selectedLineId,
                  decoration: _feedbackFieldDecoration(
                    l10n.feedbackLineOptional,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        l10n.feedbackLineUnknown,
                        style: _onSurfaceTextStyle(context),
                      ),
                    ),
                    for (final line in lines)
                      DropdownMenuItem(
                        value: line.id,
                        child: Text(
                          line.name(context.langCode),
                          style: _onSurfaceTextStyle(context),
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selectedLineId = value),
                ),
              ),
            ],
          ),
        ),
        BorderedCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppFieldShadow(
                child: TextField(
                  controller: _noteController,
                  style: appTextFieldStyle(context)
                      .copyWith(color: context.colors.onSurface),
                  maxLength: 280,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _feedbackFieldDecoration(
                    l10n.feedbackNote,
                    hintText: l10n.feedbackNoteHint,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: canSave ? onSave : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  l10n.feedbackSubmit,
                  style: TextStyle(color: context.colors.onPrimary),
                ),
                style: FilledButton.styleFrom(
                  foregroundColor: context.colors.onPrimary,
                  backgroundColor: context.colors.primary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Text(
                l10n.feedbackLocalNotice,
                style: _onSurfaceTextStyle(context, context.text.bodySmall),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _driverLabel(AppLocalizations l10n, DriverFeedback value) =>
      switch (value) {
        DriverFeedback.good => l10n.feedbackDriverGood,
        DriverFeedback.no => l10n.feedbackDriverNo,
        DriverFeedback.notApplicable => l10n.feedbackDriverNotApplicable,
      };

  String _issueLabel(AppLocalizations l10n, FeedbackIssue value) =>
      switch (value) {
        FeedbackIssue.crowded => l10n.feedbackIssueCrowded,
        FeedbackIssue.recklessDriver => l10n.feedbackIssueReckless,
        FeedbackIssue.airConditioning => l10n.feedbackIssueAirConditioning,
        FeedbackIssue.darkStation => l10n.feedbackIssueDarkStation,
        FeedbackIssue.newRoute => l10n.feedbackIssueNewRoute,
      };

  InputDecoration _feedbackFieldDecoration(String label, {String? hintText}) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.colors.outline),
    );
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      labelStyle: _onSurfaceTextStyle(context),
      hintStyle: _onSurfaceTextStyle(context),
      counterStyle: _onSurfaceTextStyle(context),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: context.colors.primary, width: 1.5),
      ),
    );
  }

  TextStyle _onSurfaceTextStyle(BuildContext context, [TextStyle? baseStyle]) {
    return (baseStyle ?? const TextStyle()).copyWith(
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}
