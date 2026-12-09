import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/backend_trip.dart';
import '../../core/models/map_journey.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/trip.dart';
import '../../core/models/enums.dart';
import '../../core/providers/journey_planner_provider.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/on_device_transit_ai_provider.dart';
import '../../core/services/carbon_service.dart';
import '../../core/services/journey_planner.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../core/widgets/mode_ui.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({
    super.key,
    required this.query,
    this.trainMode = false,
    this.safeMode = false,
  });

  final TripQuery query;
  final bool trainMode;
  final bool safeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (query.fromId.trim().isEmpty || query.toId.trim().isEmpty) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.resultsTitle,
        child: Scaffold(
          appBar: TransitAppBar(title: Text(l10n.resultsTitle)),
          body: SafeArea(
            top: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      l10n.chooseBothPlaces,
                      style: context.text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/search'),
                      icon: const Icon(Icons.route_outlined),
                      label: Text(l10n.searchTrips),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final routesValue = ref.watch(journeyParetoRoutesProvider(query));
    final options = routesValue.asData?.value;
    final loadedPlan = options == null || options.isEmpty
        ? null
        : options.first.plan;
    final savedTrips = loadedPlan == null
        ? const <BackendTrip>[]
        : ref.watch(favoritesProvider).trips;
    final savedTrip = loadedPlan == null || loadedPlan.legs.isEmpty
        ? null
        : _favoriteTrip(query, loadedPlan);
    final isSaved =
        savedTrip != null &&
        savedTrips.any((trip) => trip.favoriteId == savedTrip.favoriteId);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.resultsTitle,
      child: Scaffold(
        appBar: TransitAppBar(
          title: Text(l10n.resultsTitle),
          actions: [
            IconButton(
              tooltip: l10n.favoritesTitle,
              onPressed: savedTrip == null
                  ? null
                  : () => ref
                        .read(favoritesProvider.notifier)
                        .toggleTrip(savedTrip),
              icon: Icon(
                isSaved ? Icons.favorite : Icons.favorite_border,
                color: isSaved ? Colors.red : null,
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: ContentWidth(
            child: AsyncView<List<JourneyParetoOption>>(
              value: routesValue,
              onRetry: () => ref.invalidate(journeyParetoRoutesProvider(query)),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: context.text.bodyMedium,
                      ),
                      FilledButton.icon(
                        onPressed: () =>
                            ref.invalidate(journeyParetoRoutesProvider(query)),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
              builder: (paretoOptions) {
                if (paretoOptions.isEmpty) {
                  return _NoJourneyResults(query: query);
                }
                return _JourneyParetoResults(
                  options: paretoOptions,
                  safeMode: safeMode,
                  query: query,
                  crowdingMinuteOfDay:
                      query.departMinuteOfDay ?? _currentMinuteOfDay(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NoJourneyResults extends ConsumerWidget {
  const _NoJourneyResults({required this.query});

  final TripQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteValue = ref.watch(journeyFareQuoteProvider(query));
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.journeyNoRoute,
              style: context.text.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            quoteValue.when(
              data: (quote) => quote == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: _JourneyFareGuidanceCard(quote: quote),
                    ),
              loading: () => const SizedBox.shrink(),
              error: (error, stackTrace) => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(
                  error.toString(),
                  style: context.text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyFareGuidanceCard extends StatelessWidget {
  const _JourneyFareGuidanceCard({required this.quote});

  final JourneyFareQuote quote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final numberFormat = NumberFormat.decimalPattern(context.langCode);
    String formatFare(double? fare) => fare == null
        ? l10n.priceNotAvailable
        : '${numberFormat.format(fare)} EGP';

    return BorderedCard(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.journeyFareGuidanceOnly,
                style: context.text.titleMedium,
              ),
              for (final leg in quote.legs) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${stationName(context, leg.fromNameAr, leg.fromNameEn)} → '
                  '${stationName(context, leg.toNameAr, leg.toNameEn)}',
                  style: context.text.bodyLarge,
                ),
                Text(
                  l10n.journeyFareFirstClass(formatFare(leg.priceFirstEgp)),
                  style: context.text.bodyMedium,
                ),
                Text(
                  l10n.journeyFareSecondClass(formatFare(leg.priceSecondEgp)),
                  style: context.text.bodyMedium,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                quote.totalFirstClassEgp == null
                    ? l10n.journeyFareFirstTotalUnknown
                    : l10n.journeyFareFirstTotal(
                        numberFormat.format(quote.totalFirstClassEgp),
                      ),
                style: context.text.titleSmall,
              ),
              Text(
                quote.totalSecondClassEgp == null
                    ? l10n.journeyFareSecondTotalUnknown
                    : l10n.journeyFareSecondTotal(
                        numberFormat.format(quote.totalSecondClassEgp),
                      ),
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String stationName(BuildContext context, String arabic, String english) {
    final name = LocalizedText({'ar': arabic, 'en': english})
        .of(context.langCode);
    if (context.langCode != 'ar' && RegExp(r'[\u0600-\u06ff]').hasMatch(name)) {
      return LocalizedText({'ar': name}).of(context.langCode);
    }
    return name;
  }
}

enum _JourneyParetoFilter { cheapest, fastest, greenest }

class _JourneyParetoResults extends ConsumerStatefulWidget {
  const _JourneyParetoResults({
    required this.options,
    required this.safeMode,
    required this.query,
    required this.crowdingMinuteOfDay,
  });

  final List<JourneyParetoOption> options;
  final bool safeMode;
  final TripQuery query;
  final int crowdingMinuteOfDay;

  @override
  ConsumerState<_JourneyParetoResults> createState() =>
      _JourneyParetoResultsState();
}

class _JourneyParetoResultsState extends ConsumerState<_JourneyParetoResults> {
  _JourneyParetoFilter? _selectedFilter;

  List<JourneyParetoOption> _rankedOptions() {
    final preferredCategory = ref
        .read(onDeviceTransitAiProvider)
        .preferredCategory;
    if (preferredCategory == null) return widget.options;

    final ranked = widget.options.indexed.toList()
      ..sort((first, second) {
        final firstRank = first.$2.category == preferredCategory ? 0 : 1;
        final secondRank = second.$2.category == preferredCategory ? 0 : 1;
        final byPreference = firstRank.compareTo(secondRank);
        return byPreference != 0 ? byPreference : first.$1.compareTo(second.$1);
      });
    return ranked.map((entry) => entry.$2).toList(growable: false);
  }

  List<JourneyParetoOption> _filteredOptions(
    List<JourneyParetoOption> rankedOptions,
  ) {
    final filter = _selectedFilter;
    if (filter == null) return rankedOptions;

    final carbonService = const CarbonService();
    final scoredOptions = <({JourneyParetoOption option, double score})>[];
    for (final option in rankedOptions) {
      final score = switch (filter) {
        _JourneyParetoFilter.cheapest => option.plan.totalPriceEgp,
        _JourneyParetoFilter.fastest => option.plan.totalMinutes.toDouble(),
        _JourneyParetoFilter.greenest =>
          carbonService.estimatedJourneyCo2SavingsKg(option.plan),
      };
      if (score != null && score.isFinite) {
        scoredOptions.add((option: option, score: score));
      }
    }
    if (scoredOptions.isEmpty) return rankedOptions;

    var bestScore = scoredOptions.first.score;
    for (final scored in scoredOptions.skip(1)) {
      final isBetter = filter == _JourneyParetoFilter.greenest
          ? scored.score > bestScore
          : scored.score < bestScore;
      if (isBetter) bestScore = scored.score;
    }
    return [
      for (final scored in scoredOptions)
        if (scored.score == bestScore) scored.option,
    ];
  }

  bool _isFilterAvailable(_JourneyParetoFilter filter) {
    final carbonService = const CarbonService();
    return widget.options.any((option) {
      final score = switch (filter) {
        _JourneyParetoFilter.cheapest => option.plan.totalPriceEgp,
        _JourneyParetoFilter.fastest => option.plan.totalMinutes.toDouble(),
        _JourneyParetoFilter.greenest =>
          carbonService.estimatedJourneyCo2SavingsKg(option.plan),
      };
      return score != null && score.isFinite;
    });
  }

  String _filterLabel(BuildContext context, _JourneyParetoFilter filter) =>
      switch (filter) {
        _JourneyParetoFilter.cheapest => context.l10n.paretoCheapest,
        _JourneyParetoFilter.fastest => context.l10n.fastestTag,
        _JourneyParetoFilter.greenest => context.l10n.paretoGreenest,
      };

  void _selectFilter(_JourneyParetoFilter filter, bool selected) {
    setState(() => _selectedFilter = selected ? filter : null);
    final category = switch (filter) {
      _JourneyParetoFilter.cheapest => JourneyParetoCategory.cheapest,
      _JourneyParetoFilter.fastest => JourneyParetoCategory.fastest,
      _JourneyParetoFilter.greenest => null,
    };
    if (selected && category != null) {
      _recordPreference(category);
    }
  }

  Future<void> _recordPreference(JourneyParetoCategory category) async {
    try {
      await ref.read(onDeviceTransitAiProvider).recordRouteChoice(category);
    } on Exception catch (error, stackTrace) {
      debugPrint(
        'Saving the local route preference failed: $error\n$stackTrace',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.errorBody)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _filteredOptions(_rankedOptions());
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (widget.safeMode)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              context.l10n.safetyDisclaimer,
              style: context.text.bodyMedium,
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final filter in _JourneyParetoFilter.values)
              FilterChip(
                chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                label: Text(_filterLabel(context, filter)),
                selected: _selectedFilter == filter,
                onSelected: _isFilterAvailable(filter)
                    ? (selected) => _selectFilter(filter, selected)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final option in options) ...[
          _JourneyParetoOptionCard(
            option: option,
            query: widget.query,
            crowdingMinuteOfDay: widget.crowdingMinuteOfDay,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _JourneyParetoOptionCard extends ConsumerWidget {
  const _JourneyParetoOptionCard({
    required this.option,
    required this.query,
    required this.crowdingMinuteOfDay,
  });

  final JourneyParetoOption option;
  final TripQuery query;
  final int crowdingMinuteOfDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = option.plan;
    final numberFormat = NumberFormat.decimalPattern(context.langCode);
    final predictedMinutes = ref
        .watch(onDeviceTransitAiProvider)
        .predictDurationMinutes(
          fromId: query.fromId,
          toId: query.toId,
          regionId: query.regionId,
          minuteOfDay: crowdingMinuteOfDay % 1440,
        );
    final carbonService = const CarbonService();
    final totalCo2SavedKg = carbonService.estimatedJourneyCo2SavingsKg(plan);
    final priceStates = [
      for (final leg in plan.legs)
        ref.watch(
          effectiveJourneyRoutePriceProvider((
            routeId: leg.route.id,
            finalPrice: leg.route.priceEgp,
            regionId: query.regionId,
          )),
        ),
    ];
    final effectivePrices = [
      for (final (index, state) in priceStates.indexed)
        state.asData?.value ??
            (
              price: plan.legs[index].route.priceEgp,
              isOverride: false,
              isOffline: false,
            ),
    ];
    final totalPrice = effectivePrices.every((price) => price.price != null)
        ? effectivePrices.fold<double>(
            0,
            (total, price) => total + price.price!,
          )
        : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final secondaryTextColor = isDark
        ? AppColors.mutedOnCardDark
        : AppColors.mutedOnCard;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _routeResultSemanticsLabel(context, option),
      child: BorderedCard(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: textColor),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceVariantDark
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _paretoCategoryLabel(context, option.category),
                    softWrap: true,
                    style: context.text.labelLarge?.copyWith(color: textColor),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ExpectedCrowdingBadge(minuteOfDay: crowdingMinuteOfDay),
                const SizedBox(height: AppSpacing.sm),
                for (final (index, leg) in plan.legs.indexed) ...[
                  _JourneyLegCard(
                    index: index,
                    leg: leg,
                    numberFormat: numberFormat,
                    effectivePrice: effectivePrices[index],
                    co2SavedKg: carbonService.estimatedLegCo2SavingsKg(leg),
                  ),
                  if (index < plan.legs.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.journeyTotalPrice(
                    totalPrice == null
                        ? context.l10n.priceNotAvailable
                        : numberFormat.format(totalPrice),
                  ),
                  softWrap: true,
                  style: context.text.titleMedium?.copyWith(color: textColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _journeyCarbonEstimateText(
                    context,
                    totalCo2SavedKg,
                    total: true,
                  ),
                  softWrap: true,
                  style: context.text.bodyMedium?.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.journeyTotalDuration(
                    formatDuration(plan.totalMinutes),
                  ),
                  softWrap: true,
                  style: context.text.titleMedium?.copyWith(color: textColor),
                ),
                if (predictedMinutes != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _predictedEtaLabel(context, predictedMinutes),
                    softWrap: true,
                    style: context.text.bodyMedium?.copyWith(
                      color: secondaryTextColor,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.transfersCount(option.transfers),
                  softWrap: true,
                  style: context.text.bodyMedium?.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
                if (plan.isEstimated) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.sourcePredicted,
                    softWrap: true,
                    style: context.text.bodyMedium?.copyWith(
                      color: secondaryTextColor,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      try {
                        await ref
                            .read(onDeviceTransitAiProvider)
                            .recordStartedJourney(
                              fromId: query.fromId,
                              toId: query.toId,
                              regionId: query.regionId,
                              plannedMinutes: plan.totalMinutes,
                              category: option.category,
                            );
                      } on Exception catch (error, stackTrace) {
                        debugPrint(
                          'Saving local route history failed: $error\n$stackTrace',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.l10n.errorBody)),
                          );
                        }
                      }
                      if (!context.mounted) return;
                      final journey = MapJourney(
                        segments: [
                          for (final leg in plan.legs)
                            MapJourneySegment(
                              fromName: leg.fromStation.nameAr,
                              toName: leg.toStation.nameAr,
                              line: leg.route.line,
                              fromCode: leg.fromStation.id,
                              toCode: leg.toStation.id,
                            ),
                        ],
                      );
                      await context.push<void>('/map', extra: journey);
                    },
                    icon: const Icon(Icons.navigation_outlined),
                    label: Text(context.l10n.startJourney),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _routeResultSemanticsLabel(
  BuildContext context,
  JourneyParetoOption option,
) {
  final prefix = switch (context.langCode) {
    'ar' => 'نتيجة المسار',
    'fr' => 'Résultat du trajet',
    'de' => 'Routenergebnis',
    _ => 'Route result',
  };
  final minutes = NumberFormat.decimalPattern(context.langCode)
      .format(option.plan.totalMinutes);
  final duration = switch (context.langCode) {
    'ar' => '$minutes دقيقة',
    'de' => '$minutes Minuten',
    _ => '$minutes minutes',
  };
  return '$prefix, ${_paretoCategoryLabel(context, option.category)}, $duration';
}

String _predictedEtaLabel(BuildContext context, int minutes) {
  final formattedMinutes = NumberFormat.decimalPattern(context.langCode)
      .format(minutes);
  return switch (context.langCode) {
    'ar' => 'متوقع: $formattedMinutes دقيقة (بناءً على سجل رحلاتك)',
    'fr' => 'Prévision : $formattedMinutes min (selon votre historique)',
    'de' => 'Prognose: $formattedMinutes Min. (basierend auf Ihrem Verlauf)',
    _ => 'Predicted: $formattedMinutes min (based on your history)',
  };
}

enum _ExpectedCrowding { light, moderate, busy }

_ExpectedCrowding _expectedCrowdingAt(int minuteOfDay) {
  final hour = (minuteOfDay % 1440) ~/ 60;
  if (hour < 6 || hour >= 22) return _ExpectedCrowding.light;
  if ((hour >= 6 && hour < 10) || hour >= 18) {
    return _ExpectedCrowding.busy;
  }
  return _ExpectedCrowding.moderate;
}

int _currentMinuteOfDay() {
  final now = DateTime.now();
  return now.hour * 60 + now.minute;
}

class _ExpectedCrowdingBadge extends StatelessWidget {
  const _ExpectedCrowdingBadge({required this.minuteOfDay});

  final int minuteOfDay;

  @override
  Widget build(BuildContext context) {
    final crowding = _expectedCrowdingAt(minuteOfDay);
    final (label, color, icon) = switch (crowding) {
      _ExpectedCrowding.light => (
        context.l10n.expectedCrowdingLight,
        Colors.green.shade700,
        Icons.circle,
      ),
      _ExpectedCrowding.moderate => (
        context.l10n.expectedCrowdingModerate,
        Colors.orange.shade800,
        Icons.contrast,
      ),
      _ExpectedCrowding.busy => (
        context.l10n.expectedCrowdingBusy,
        Theme.of(context).colorScheme.error,
        Icons.warning_amber_rounded,
      ),
    };
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Semantics(
      label: '${context.l10n.expectedCrowdingLabel}: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(icon, size: 16, color: color),
            Flexible(
              child: Text(
                '${context.l10n.expectedCrowdingLabel}: $label',
                softWrap: true,
                style: context.text.labelLarge?.copyWith(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _paretoCategoryLabel(
  BuildContext context,
  JourneyParetoCategory category,
) => switch (category) {
  JourneyParetoCategory.fastest => context.l10n.fastestTag,
  JourneyParetoCategory.cheapest => context.l10n.paretoCheapest,
  JourneyParetoCategory.fewestTransfers => context.l10n.paretoFewestTransfers,
  JourneyParetoCategory.balanced => context.l10n.paretoBalanced,
};

String _journeyCarbonEstimateText(
  BuildContext context,
  double? savedKg, {
  bool total = false,
}) {
  if (savedKg == null) return context.l10n.journeyCarbonUnavailable;
  final amount = NumberFormat('0.00', context.langCode).format(savedKg);
  return total
      ? context.l10n.journeyTotalCarbonEstimate(amount)
      : context.l10n.journeyCarbonEstimate(amount);
}

BackendTrip _favoriteTrip(TripQuery query, JourneyPlan plan) {
  final firstLeg = plan.legs.first;
  final lastLeg = plan.legs.last;
  return BackendTrip(
    fromCode: query.fromId,
    fromNameAr: firstLeg.fromStation.nameAr,
    toCode: query.toId,
    toNameAr: lastLeg.toStation.nameAr,
    line: plan.legs.map((leg) => leg.route.line).join(' → '),
    durationMin: plan.totalMinutes,
    transfers: plan.legs.length - 1,
  );
}

class _JourneyLegCard extends StatelessWidget {
  const _JourneyLegCard({
    required this.index,
    required this.leg,
    required this.numberFormat,
    required this.co2SavedKg,
    this.effectivePrice,
  });

  final int index;
  final JourneyLeg leg;
  final NumberFormat numberFormat;
  final double? co2SavedKg;
  final EffectiveJourneyPrice? effectivePrice;

  @override
  Widget build(BuildContext context) {
    final mode = _journeyModeLabel(context, leg.route.mode);
    final from = _journeyStationName(context, leg.fromStation);
    final to = _journeyStationName(context, leg.toStation);
    final fare = effectivePrice?.price ?? leg.route.priceEgp;
    final fareText = fare == null
        ? context.l10n.priceNotAvailable
        : '${numberFormat.format(fare)} EGP';
    final hasOverride = effectivePrice?.isOverride ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardTextColor = isDark
        ? AppColors.textOnCardDark
        : AppColors.textOnCard;
    final secondaryTextColor = isDark
        ? AppColors.mutedOnCardDark
        : AppColors.mutedOnCard;
    return BorderedCard(
      child: DefaultTextStyle.merge(
        style: TextStyle(color: cardTextColor),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_journeyTransitMode(leg.route.mode)
                      case final transitMode?)
                    ModeIcon(mode: transitMode, size: 32)
                  else
                    Icon(Icons.route_outlined, color: cardTextColor),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '${context.l10n.approximateLegLabel(index + 1, from, to)} · $mode',
                      softWrap: true,
                      style: context.text.titleMedium?.copyWith(
                        color: cardTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (leg.route.isEstimated) ...[
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Chip(
                    chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                    backgroundColor: isDark
                        ? AppColors.surfaceVariantDark
                        : AppColors.surfaceVariant,
                    label: Text(
                      context.l10n.sourcePredicted,
                      softWrap: true,
                      style: TextStyle(color: cardTextColor),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$from → $to',
                softWrap: true,
                style: context.text.bodyLarge?.copyWith(color: cardTextColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _journeyLineName(context, leg.route.line),
                softWrap: true,
                style: context.text.bodyMedium?.copyWith(
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                fareText,
                softWrap: true,
                style: context.text.bodyMedium?.copyWith(color: cardTextColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                formatDuration(leg.durationMinutes),
                softWrap: true,
                style: context.text.bodyMedium?.copyWith(color: cardTextColor),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _journeyCarbonEstimateText(context, co2SavedKg),
                softWrap: true,
                style: context.text.bodySmall?.copyWith(
                  color: secondaryTextColor,
                ),
              ),
              if (hasOverride) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Updated price',
                  style: context.text.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.mutedOnCardDark
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
              if (effectivePrice?.isOffline ?? false) ...[
                const SizedBox(height: AppSpacing.xs),
                Chip(
                  chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                  avatar: const Icon(Icons.wifi_off, size: 16),
                  label: Text(context.l10n.journeyOfflinePrice),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

TransitMode? _journeyTransitMode(String mode) => switch (mode) {
  'train' => TransitMode.train,
  'metro' => TransitMode.metro,
  'monorail_lrt' => TransitMode.monorail,
  'bus_brt' => TransitMode.brt,
  'tram_ferry' => TransitMode.ferry,
  _ => null,
};

String _journeyModeLabel(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.modeTrain,
  'metro' => context.l10n.modeMetro,
  'monorail_lrt' => context.l10n.modeElectricTrain,
  'bus_brt' => context.l10n.modeBus,
  'tram_ferry' => '${context.l10n.modeTram} / ${context.l10n.modeFerry}',
  _ => mode,
};

String _journeyStationName(BuildContext context, TransitStation station) {
  final name = LocalizedText({'ar': station.nameAr, 'en': station.nameEn})
      .of(context.langCode);
  if (context.langCode != 'ar' && RegExp(r'[\u0600-\u06ff]').hasMatch(name)) {
    return LocalizedText({'ar': name}).of(context.langCode);
  }
  return name;
}

String _journeyLineName(BuildContext context, String line) {
  final trainNumber = RegExp(r'^Train\s+(.+)$').firstMatch(line)?.group(1);
  if (trainNumber != null) return context.l10n.trainNumberLabel(trainNumber);
  final localized = LocalizedText({'ar': line}).of(context.langCode);
  if (context.langCode != 'ar' &&
      RegExp(r'[\u0600-\u06ff]').hasMatch(localized)) {
    return LocalizedText({'ar': localized}).of(context.langCode);
  }
  return localized;
}
