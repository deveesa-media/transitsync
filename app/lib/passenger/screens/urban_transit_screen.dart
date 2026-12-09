import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/urban_transit_network.dart';
import '../../core/providers/urban_transit_network_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/transit_app_bar.dart';

class UrbanTransitScreen extends ConsumerStatefulWidget {
  const UrbanTransitScreen({super.key});

  @override
  ConsumerState<UrbanTransitScreen> createState() => _UrbanTransitScreenState();
}

class _UrbanTransitScreenState extends ConsumerState<UrbanTransitScreen> {
  UrbanTransportMode _mode = UrbanTransportMode.metro;
  String? _lineId;
  String? _fromId;
  String? _toId;

  @override
  Widget build(BuildContext context) {
    final network = ref.watch(urbanTransitNetworkProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.homeUrbanTransitButton)),
      body: SafeArea(
        top: false,
        child: network.when(
          data: (data) => _buildPlanner(context, data),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Loading local urban transit data failed: $error');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.urbanTransitLoadError),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          ref.invalidate(urbanTransitNetworkProvider),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
    );
  }

  Widget _buildPlanner(BuildContext context, UrbanTransitNetworkData data) {
    final l10n = context.l10n;
    final lines = data.linesFor(_mode);
    final selectedLine =
        lines.where((line) => line.id == _lineId).firstOrNull ??
        (lines.isEmpty ? null : lines.first);
    final stations = selectedLine?.stations ?? const <NetworkStation>[];
    final from = stations.where((station) => station.id == _fromId).firstOrNull;
    final to = stations.where((station) => station.id == _toId).firstOrNull;
    final stationCount = from == null || to == null
        ? 0
        : (from.order - to.order).abs();
    final fare = stationCount == 0
        ? null
        : data
              .faresFor(_mode)
              .where((band) => band.includes(stationCount))
              .firstOrNull;
    final serviceSettings = data.settingsFor(_mode);
    final firstTrip = selectedLine?.firstTrip ?? serviceSettings.firstTrip;
    final lastTrip = selectedLine?.lastTrip ?? serviceSettings.lastTrip;
    final peakFrequency =
        selectedLine?.peakFrequency ?? serviceSettings.peakFrequency;
    final offPeakFrequency =
        selectedLine?.offPeakFrequency ?? serviceSettings.offPeakFrequency;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        Text(
          l10n.urbanTransitChooseRoute,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in UrbanTransportMode.values)
              ChoiceChip(
                chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                key: ValueKey<String>('urban-mode-${mode.json}'),
                label: Text(switch (mode) {
                  UrbanTransportMode.metro => l10n.modeMetro,
                  UrbanTransportMode.lrt => l10n.modeElectricTrain,
                  UrbanTransportMode.monorail => l10n.modeMonorail,
                  UrbanTransportMode.brt => l10n.modeBrt,
                }),
                selected: mode == _mode,
                onSelected: (_) => setState(() {
                  _mode = mode;
                  _lineId = null;
                  _fromId = null;
                  _toId = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: ValueKey<String>('urban-line-${_mode.json}'),
          initialValue: selectedLine?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.urbanTransitLine),
          items: [
            for (final line in lines)
              DropdownMenuItem(
                value: line.id,
                child: Text(_localizedLineName(context, line)),
              ),
          ],
          onChanged: lines.isEmpty
              ? null
              : (value) => setState(() {
                  _lineId = value;
                  _fromId = null;
                  _toId = null;
                }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey<String>('urban-from-${selectedLine?.id}'),
          initialValue: from?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.fromStation),
          items: [
            for (final station in stations)
              DropdownMenuItem(
                value: station.id,
                child: Text(
                  _localizedStationName(context, station.name),
                  textDirection: context.langCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
              ),
          ],
          onChanged: stations.isEmpty
              ? null
              : (value) => setState(() {
                  _fromId = value;
                  if (_toId == value) _toId = null;
                }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey<String>('urban-to-${selectedLine?.id}'),
          initialValue: to?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.toStation),
          items: [
            for (final station in stations.where(
              (station) => station.id != from?.id,
            ))
              DropdownMenuItem(
                value: station.id,
                child: Text(
                  _localizedStationName(context, station.name),
                  textDirection: context.langCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
              ),
          ],
          onChanged: stations.isEmpty
              ? null
              : (value) => setState(() => _toId = value),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  selectedLine == null
                      ? l10n.urbanTransitNoLines
                      : _localizedLineName(context, selectedLine),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (selectedLine?.stationListStatus != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    selectedLine!.stationListStatus!,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 12),
                _InfoRow(
                  label: l10n.urbanTransitStationCount,
                  value: stationCount == 0
                      ? lines.isEmpty
                            ? l10n.urbanTransitNoVerifiedData
                            : l10n.urbanTransitChooseDifferentStations
                      : l10n.urbanTransitStationCountValue('$stationCount'),
                ),
                if (selectedLine == null)
                  _InfoRow(
                    label: l10n.urbanTransitFare,
                    value: l10n.priceNotAvailable,
                  ),
                if ((from != null && !from.hasCoordinates) ||
                    (to != null && !to.hasCoordinates))
                  _InfoRow(
                    label: l10n.urbanTransitCoordinates,
                    value: l10n.stationCoordinatePending,
                  ),
                if (stationCount > 0)
                  _InfoRow(
                    label: l10n.urbanTransitFare,
                    value: fare == null
                        ? l10n.priceNotAvailable
                        : '${_formatPrice(fare.priceEgp)} ${l10n.urbanTransitPounds}',
                  ),
                if (firstTrip != null)
                  _InfoRow(label: l10n.urbanTransitFirstTrip, value: firstTrip),
                if (lastTrip != null)
                  _InfoRow(label: l10n.urbanTransitLastTrip, value: lastTrip),
                if (peakFrequency != null)
                  _InfoRow(
                    label: l10n.urbanTransitPeakFrequency,
                    value: l10n.urbanTransitEveryMinutes('$peakFrequency'),
                  ),
                if (offPeakFrequency != null)
                  _InfoRow(
                    label: l10n.urbanTransitOffPeakFrequency,
                    value: l10n.urbanTransitEveryMinutes('$offPeakFrequency'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatPrice(double price) =>
      price == price.roundToDouble() ? price.toStringAsFixed(0) : '$price';

  String _localizedLineName(BuildContext context, NetworkLine line) {
    final l10n = context.l10n;
    final metroNumber = RegExp(r'^m(\d+)$').firstMatch(line.id)?.group(1);
    final title = switch (line.mode) {
      UrbanTransportMode.metro =>
        '${l10n.urbanTransitLine} '
            '${context.localizeDigits(metroNumber ?? '')}',
      UrbanTransportMode.lrt => l10n.modeElectricTrain,
      UrbanTransportMode.monorail => l10n.modeMonorail,
      UrbanTransportMode.brt => l10n.modeBrt,
    };
    if (line.stations.isEmpty) return title;
    final first = _localizedStationName(context, line.stations.first.name);
    final last = _localizedStationName(context, line.stations.last.name);
    return '$title · $first – $last';
  }

  String _localizedStationName(BuildContext context, String name) {
    if (context.langCode == 'ar') return name;
    final localized = LocalizedText({'ar': name}).of(context.langCode);
    if (RegExp(r'[\u0600-\u06ff]').hasMatch(localized)) {
      return LocalizedText({'ar': localized}).of(context.langCode);
    }
    return localized;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            softWrap: true,
            maxLines: 2,
          ),
        ),
      ],
    ),
  );
}
