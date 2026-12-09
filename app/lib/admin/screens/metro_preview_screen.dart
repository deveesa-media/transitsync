import 'package:flutter/material.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/metro_network_preview.dart';
import '../../core/services/api_service.dart';
import '../../core/models/urban_transit_network.dart';
import '../../core/utils/context_extensions.dart';
import '../admin_strings.dart';

class MetroPreviewScreen extends StatefulWidget {
  const MetroPreviewScreen({
    super.key,
    required this.network,
    this.sourceDataset,
  });

  final UrbanTransitNetworkData network;
  final TransitDataset? sourceDataset;

  @override
  State<MetroPreviewScreen> createState() => _MetroPreviewScreenState();
}

class _MetroPreviewScreenState extends State<MetroPreviewScreen> {
  String? _fromId = 'm1-1';
  String? _toId = 'm1-22';
  MetroFareCategory _fareCategory = MetroFareCategory.standard;
  late final Future<TransitDataset> _sourceDataset;

  @override
  void initState() {
    super.initState();
    final sourceDataset = widget.sourceDataset;
    _sourceDataset = sourceDataset == null
        ? AssetTransitDataSource().load()
        : Future.value(sourceDataset);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<TransitDataset>(
    future: _sourceDataset,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        debugPrint(
          'Loading the transit master for metro preview failed: '
          '${snapshot.error}\n${snapshot.stackTrace}',
        );
        return Scaffold(
          body: Center(child: Text(context.l10n.adminMetroPreviewLoadError)),
        );
      }
      final dataset = snapshot.data;
      if (dataset == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return _buildPreview(context, dataset);
    },
  );

  Widget _buildPreview(BuildContext context, TransitDataset sourceDataset) {
    final preview = MetroNetworkPreview.fromNetworkData(
      widget.network,
      sourceDataset,
    );
    final from =
        preview.stations
            .where((station) => station.id == _fromId)
            .firstOrNull ??
        preview.stationAt(1, 1);
    final to =
        preview.stations.where((station) => station.id == _toId).firstOrNull ??
        preview.stationAt(1, 22);
    final quote = preview.calculateMetroPrice(
      from,
      to,
      category: _fareCategory,
    );
    final helwanToShohadaa = preview.calculateMetroPrice(
      preview.stationAt(1, 1),
      preview.stationAt(1, 22),
    );
    final adlyToCairoUniversity = preview.calculateMetroPrice(
      preview.stationAt(3, 1),
      preview.stationAt(2, 15),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.adminMetroPreviewTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Chip(
                chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                avatar: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(context.l10n.adminPreviewOnly),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l10n.adminMetroPreviewNotice),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  Text(
                    context.l10n.adminMetroPositionCount(
                      context.localizeDigits('${preview.stations.length}'),
                    ),
                  ),
                  Text(
                    context.l10n.adminMetroUniqueStationCount(
                      context.localizeDigits('${preview.uniqueStationCount}'),
                    ),
                  ),
                  for (var line = 1; line <= 3; line++)
                    Text(
                      context.l10n.adminMetroLineStationCount(
                        context.localizeDigits('$line'),
                        context.localizeDigits(
                          '${preview.stationsForLine(line).length}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildTripPlanner(preview, from, to, quote),
          const SizedBox(height: 12),
          _buildExamples(
            helwanToShohadaa,
            adlyToCairoUniversity,
            preview.stationAt(1, 1),
            preview.stationAt(1, 22),
            preview.stationAt(3, 1),
            preview.stationAt(2, 15),
          ),
          const SizedBox(height: 12),
          _buildOperatingInfo(),
          const SizedBox(height: 12),
          _buildFareInfo(),
          const SizedBox(height: 12),
          for (var line = 1; line <= 3; line++)
            _buildStationList(preview, line),
        ],
      ),
    );
  }

  Widget _buildTripPlanner(
    MetroNetworkPreview preview,
    MetroStationPreview from,
    MetroStationPreview to,
    MetroFareQuote quote,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.adminMetroPlannerTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const ValueKey('metro-preview-from'),
              initialValue: from.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.adminMetroFromStation,
              ),
              items: [
                for (final station in preview.stations)
                  DropdownMenuItem(
                    value: station.id,
                    child: Text(
                      '${station.name} · '
                      '${context.l10n.adminMetroStationLine(context.localizeDigits('${station.line}'))}',
                      textDirection: Directionality.of(context),
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _fromId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const ValueKey('metro-preview-to'),
              initialValue: to.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.adminMetroToStation,
              ),
              items: [
                for (final station in preview.stations)
                  DropdownMenuItem(
                    value: station.id,
                    child: Text(
                      '${station.name} · '
                      '${context.l10n.adminMetroStationLine(context.localizeDigits('${station.line}'))}',
                      textDirection: Directionality.of(context),
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _toId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MetroFareCategory>(
              key: const ValueKey('metro-preview-fare-category'),
              initialValue: _fareCategory,
              decoration: InputDecoration(
                labelText: context.l10n.adminMetroFareCategory,
              ),
              items: [
                DropdownMenuItem(
                  value: MetroFareCategory.standard,
                  child: Text(context.l10n.adminMetroFareStandard),
                ),
                DropdownMenuItem(
                  value: MetroFareCategory.seniorMilitaryPolice,
                  child: Text(context.l10n.adminMetroFareSeniorMilitaryPolice),
                ),
                DropdownMenuItem(
                  value: MetroFareCategory.accessibility,
                  child: Text(context.l10n.adminMetroFareAccessibility),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _fareCategory = value);
              },
            ),
            const SizedBox(height: 16),
            Text(
              _journeySummary(from, to, quote),
              key: const ValueKey('metro-preview-result'),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (quote.transferStations.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.adminMetroTransferAt(
                  quote.transferStations.join(context.l10n.listSeparator),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExamples(
    MetroFareQuote helwanQuote,
    MetroFareQuote adlyQuote,
    MetroStationPreview helwan,
    MetroStationPreview shohadaa,
    MetroStationPreview adly,
    MetroStationPreview cairoUniversity,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.adminMetroExamples,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(_journeySummary(helwan, shohadaa, helwanQuote)),
            Text(_journeySummary(adly, cairoUniversity, adlyQuote)),
            if (adlyQuote.transferStations.isNotEmpty)
              Text(
                context.l10n.adminMetroTransferAt(
                  adlyQuote.transferStations.join(context.l10n.listSeparator),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperatingInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.adminMetroOperatingHours,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(context.l10n.adminMetroFirstTripEstimate),
            Text(context.l10n.adminMetroLastTripEstimate),
            Text(context.l10n.adminMetroPeakFrequencyEstimate),
            Text(context.l10n.adminMetroNightFrequencyEstimate),
            const Divider(),
            for (final entry
                in MetroNetworkPreview.journeyDurationMinutes.entries)
              Text(
                context.l10n.adminMetroJourneyDurationEstimate(
                  context.localizeDigits('${entry.key}'),
                  context.localizeDigits('${entry.value}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFareInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.adminMetroEstimatedFares,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final band in MetroNetworkPreview.fareBands)
              Text(
                context.l10n.adminMetroFareBandEstimate(
                  context.localizeDigits('${band.minStations}'),
                  context.localizeDigits('${band.maxStations}'),
                  context.localizeDigits('${band.standardPriceEgp}'),
                  context.localizeDigits('${band.discountedPriceEgp}'),
                ),
              ),
            Text(context.l10n.adminMetroAccessibilityFareEstimate),
            const Divider(),
            Text(context.l10n.adminMetroMonthlyPassEstimate),
            for (final pass in MetroNetworkPreview.monthlyPasses)
              Text(
                context.l10n.adminMetroFareEstimate(
                  context.localizeDigits('${pass.priceEgp}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStationList(MetroNetworkPreview preview, int line) {
    final stations = preview.stationsForLine(line);
    final lineTitle = switch (line) {
      1 => context.l10n.adminMetroLineOneRoute,
      2 => context.l10n.adminMetroLineTwoRoute,
      _ => context.l10n.adminMetroLineThreeRoute,
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey('metro-preview-line-$line'),
        title: Text(
          context.l10n.adminMetroLineTitle(
            lineTitle,
            context.localizeDigits('${stations.length}'),
          ),
        ),
        children: [
          for (final station in stations)
            ListTile(
              dense: true,
              title: Text(
                '${context.localizeDigits('${station.order}')}. '
                '${station.name}',
              ),
              subtitle: Text(
                [
                  if (station.governorate != null)
                    context.l10n.adminMetroStationGovernorate(
                      AdminStrings.of(context).cityName(station.governorate!),
                    ),
                  context.l10n.adminMetroStationType(context.l10n.modeMetro),
                  context.l10n.adminMetroStationLine(
                    context.localizeDigits('${station.line}'),
                  ),
                  context.l10n.adminMetroStationTransfer(
                    station.transfer
                        ? context.l10n.adminMetroYes
                        : context.l10n.adminMetroNo,
                  ),
                  station.verified
                      ? context.l10n.adminMetroStationVerified
                      : context.l10n.adminMetroStationUnverifiedEstimate,
                ].join(' • '),
              ),
            ),
          if (line == 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(context.l10n.adminMetroLineThreeBranches),
            ),
        ],
      ),
    );
  }

  String _journeySummary(
    MetroStationPreview from,
    MetroStationPreview to,
    MetroFareQuote quote,
  ) {
    final fare = quote.priceEgp == null
        ? context.l10n.adminMetroEstimatedLabel
        : context.l10n.adminMetroFareEstimate(
            context.localizeDigits('${quote.priceEgp}'),
          );
    return context.l10n.adminMetroJourneySummary(
      from.name,
      to.name,
      context.localizeDigits('${quote.stationCount}'),
      fare,
    );
  }
}
