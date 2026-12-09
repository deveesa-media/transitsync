import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/localized_text.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';

final _finalPassengerTrainTripsProvider =
    FutureProvider<List<_FinalPassengerTrainTrip>>((ref) async {
      final finalData = await ref.watch(apiServiceProvider).fetchFinalDataset();
      return finalData.trips
          .map(_FinalPassengerTrainTrip.fromJson)
          .toList(growable: false);
    });

class _FinalPassengerTrainTrip {
  const _FinalPassengerTrainTrip({
    required this.trainNumber,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
    required this.fares,
  });

  factory _FinalPassengerTrainTrip.fromJson(Map<String, dynamic> json) {
    final trainNumber = json['trainNumber'];
    final fares = json['fares'];
    if ((trainNumber is! String && trainNumber is! num) ||
        json['from'] is! String ||
        json['to'] is! String ||
        json['departure'] is! String ||
        json['arrival'] is! String ||
        fares is! List) {
      throw const FormatException('FINAL train trip has invalid fields.');
    }

    return _FinalPassengerTrainTrip(
      trainNumber: trainNumber.toString(),
      from: json['from'] as String,
      to: json['to'] as String,
      departure: json['departure'] as String,
      arrival: json['arrival'] as String,
      fares: fares
          .whereType<Map<String, dynamic>>()
          .map(_FinalPassengerFare.fromJson)
          .toList(growable: false),
    );
  }

  final String trainNumber;
  final String from;
  final String to;
  final String departure;
  final String arrival;
  final List<_FinalPassengerFare> fares;
}

class _FinalPassengerFare {
  const _FinalPassengerFare({required this.className, required this.priceEgp});

  factory _FinalPassengerFare.fromJson(Map<String, dynamic> json) =>
      _FinalPassengerFare(
        className: json['class'] is String ? json['class'] as String : '',
        priceEgp: json['price'] is num
            ? (json['price'] as num).toDouble()
            : null,
      );

  final String className;
  final double? priceEgp;
}

class StationDetailsScreen extends ConsumerWidget {
  const StationDetailsScreen({super.key, required this.stationId});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataset = ref.watch(stationDatasetProvider);
    final scheduleState = ref.watch(_finalPassengerTrainTripsProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.stationDetailsTitle)),
      body: SafeArea(
        top: false,
        child: dataset.when(
          data: (value) {
            final station = value.station(stationId);
            if (station == null) {
              return Center(child: Text(l10n.stationNoConfirmedDetails));
            }
            String localizeStationText(String value) {
              final demoName = governorateTextDisplayName(
                context,
                value,
                governorateId: station.governorate,
              );
              if (demoName != value) return demoName;
              if (context.langCode == 'ar') return value;
              return LocalizedText({'ar': value}).of(context.langCode);
            }

            final address = localizeStationText(
              station.addressAr ??
                  [
                    station.nameAr,
                    station.area ?? station.governorate,
                    l10n.stationCountryName,
                  ].where((part) => part.isNotEmpty).join('، '),
            );
            final stationSchedules = scheduleState.asData?.value
                .where(
                  (schedule) =>
                      schedule.from == station.nameAr ||
                      schedule.to == station.nameAr,
                )
                .toList(growable: false);
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(
                        stationDisplayName(
                          context,
                          station.nameAr,
                          fallbackName: station.nameEn,
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      _DetailRow(label: l10n.stationAddress, value: address),
                      _DetailRow(
                        label: l10n.stationAreaCity,
                        value: localizeStationText(
                          station.area ??
                              station.governorate.ifEmpty(station.city),
                        ),
                      ),
                      _DetailRow(
                        label: l10n.stationNearbyLandmark,
                        value: station.landmark == null
                            ? l10n.stationUnavailableData
                            : localizeStationText(station.landmark!),
                      ),
                      if (station.hasCoordinates)
                        _DetailRow(
                          label: l10n.stationCoordinates,
                          value:
                              '${station.lat.toStringAsFixed(6)}, '
                              '${station.lng.toStringAsFixed(6)}',
                        ),
                      if (!station.hasCoordinates)
                        Text(l10n.stationCoordinatePending),
                      if (station.hasCoordinates)
                        FilledButton.icon(
                          onPressed: () => _openGoogleMaps(
                            context,
                            station.lat,
                            station.lng,
                          ),
                          icon: const Icon(Icons.map_outlined),
                          label: Text(l10n.stationOpenMap),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.stationSchedulesTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (stationSchedules != null && stationSchedules.isNotEmpty)
                  for (final schedule in stationSchedules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: BorderedCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.xs,
                          children: [
                            Text(
                              '${stationDisplayName(context, schedule.from)} → '
                              '${stationDisplayName(context, schedule.to)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${l10n.stationTrainNumber(schedule.trainNumber)} · '
                              '${schedule.departure} - ${schedule.arrival}',
                            ),
                            for (final fare in schedule.fares)
                              Text(
                                [
                                  if (fare.className.isNotEmpty) fare.className,
                                  if (fare.priceEgp == null)
                                    l10n.priceNotAvailable
                                  else
                                    '${fare.priceEgp!.toStringAsFixed(2)} '
                                        '${l10n.currencyEgpShort}',
                                ].join(' · '),
                              ),
                          ],
                        ),
                      ),
                    )
                else
                  BorderedCard(
                    child: Text(
                      scheduleState.hasError
                          ? l10n.stationSchedulesLoadError
                          : l10n.stationNoSchedules,
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Loading station details failed: $error\n$stackTrace');
            return Center(child: Text(l10n.stationDetailsLoadError));
          },
        ),
      ),
    );
  }

  Future<void> _openGoogleMaps(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final opened = await launchUrl(
      stationGoogleMapsUri(latitude, longitude),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapOpenExternalMapsFailure)),
      );
    }
  }
}

Uri stationGoogleMapsUri(double latitude, double longitude) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': '$latitude,$longitude'},
);

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 130,
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
      Expanded(child: Text(value)),
    ],
  );
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
