import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'transit_data.dart';
import 'urban_transit_network.dart';

@immutable
class TransportModeSettings {
  const TransportModeSettings({
    required this.transportType,
    this.priceEgp,
    this.firstTrip,
    this.lastTrip,
    this.frequencyPeakMin,
    this.frequencyOffpeakMin,
    this.fareBands = const [],
    this.lastUpdated,
  });

  factory TransportModeSettings.fromFirestore(
    String documentId,
    Map<String, dynamic> data,
  ) {
    final mode = data['transportType'] ?? documentId;
    final price = data['priceEgp'];
    final firstTrip = data['firstTrip'];
    final lastTrip = data['lastTrip'];
    final peakFrequency = data['frequencyPeakMin'];
    final offpeakFrequency = data['frequencyOffpeakMin'];
    final rawFareBands = data['fareBands'];
    if (mode is! String ||
        !_supportedModes.contains(mode) ||
        (price != null && price is! num) ||
        (firstTrip != null && firstTrip is! String) ||
        (lastTrip != null && lastTrip is! String) ||
        (peakFrequency != null && peakFrequency is! int) ||
        (offpeakFrequency != null && offpeakFrequency is! int) ||
        (rawFareBands != null && rawFareBands is! List) ||
        (rawFareBands is List &&
            (rawFareBands.length > 8 ||
                rawFareBands.any((item) => item is! Map)))) {
      throw FormatException(
        'transport_settings/$documentId contains invalid fields.',
      );
    }

    final parsedPrice = (price as num?)?.toDouble();
    if (parsedPrice != null && (!parsedPrice.isFinite || parsedPrice < 0)) {
      throw FormatException(
        'transport_settings/$documentId has an invalid price.',
      );
    }
    final fareBands = (rawFareBands as List? ?? const [])
        .map(
          (item) =>
              NetworkFareBand.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
    return TransportModeSettings(
      transportType: TransportType.parse(
        mode,
        'transport_settings/$documentId',
      ),
      priceEgp: parsedPrice,
      firstTrip: firstTrip as String?,
      lastTrip: lastTrip as String?,
      frequencyPeakMin: peakFrequency as int?,
      frequencyOffpeakMin: offpeakFrequency as int?,
      fareBands: List.unmodifiable(fareBands),
      lastUpdated: _readTimestamp(data['lastUpdated'], documentId),
    );
  }

  static const _supportedModes = {
    'train',
    'metro',
    'brt',
    'monorail',
    'lrt',
    'cta',
  };

  final TransportType transportType;
  final double? priceEgp;
  final String? firstTrip;
  final String? lastTrip;
  final int? frequencyPeakMin;
  final int? frequencyOffpeakMin;
  final List<NetworkFareBand> fareBands;
  final DateTime? lastUpdated;

  Map<String, Object?> toStationSettings(DateTime updatedAt) => {
    'priceEgp': priceEgp,
    'firstTrip': firstTrip,
    'lastTrip': lastTrip,
    'frequencyPeakMin': frequencyPeakMin,
    'frequencyOffpeakMin': frequencyOffpeakMin,
    'lastUpdated': Timestamp.fromDate(updatedAt.toUtc()),
  };

  Map<String, Object?> toFirestore({required String changedBy}) => {
    'transportType': transportType.json,
    'priceEgp': priceEgp,
    'firstTrip': firstTrip,
    'lastTrip': lastTrip,
    'frequencyPeakMin': frequencyPeakMin,
    'frequencyOffpeakMin': frequencyOffpeakMin,
    if (fareBands.isNotEmpty)
      'fareBands': fareBands.map((band) => band.toJson()).toList(),
    'lastUpdated': FieldValue.serverTimestamp(),
    'updatedBy': changedBy,
  };
}

DateTime? _readTimestamp(Object? value, String documentId) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException(
    'transport_settings/$documentId has an invalid lastUpdated value.',
  );
}
