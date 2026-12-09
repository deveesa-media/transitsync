import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/transport_mode_settings.dart';
import '../models/transit_data.dart';

abstract interface class TransportModeSettingsSource {
  Stream<List<TransportModeSettings>> watchSettings();

  Future<int> saveSettings(
    TransportModeSettings settings, {
    required String changedBy,
  });
}

class FirestoreTransportModeSettingsService
    implements TransportModeSettingsSource {
  FirestoreTransportModeSettingsService({
    FirebaseFirestore Function()? firestore,
  }) : _firestoreFactory = firestore ?? (() => FirebaseFirestore.instance);

  final FirebaseFirestore Function() _firestoreFactory;

  @override
  Stream<List<TransportModeSettings>> watchSettings() => _firestoreFactory()
      .collection('transport_settings')
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => snapshot.docs
            .map(
              (document) => TransportModeSettings.fromFirestore(
                document.id,
                document.data(),
              ),
            )
            .toList(growable: false),
      );

  @override
  Future<int> saveSettings(
    TransportModeSettings settings, {
    required String changedBy,
  }) async {
    final firestore = _firestoreFactory();
    final now = DateTime.now().toUtc();
    final stationSettings = settings.toStationSettings(now);
    final stations = await firestore.collection('stations').get();
    final matchingStations = stations.docs
        .where((document) => _hasMode(document.data(), settings.transportType))
        .toList(growable: false);

    for (var start = 0; start < matchingStations.length; start += 400) {
      final end = (start + 400).clamp(0, matchingStations.length).toInt();
      final batch = firestore.batch();
      for (final station in matchingStations.sublist(start, end)) {
        batch.update(station.reference, {
          FieldPath(['transportSettings', settings.transportType.json]):
              stationSettings,
        });
      }
      await batch.commit();
    }

    await firestore
        .collection('transport_settings')
        .doc(settings.transportType.json)
        .set(settings.toFirestore(changedBy: changedBy));
    return matchingStations.length;
  }

  bool _hasMode(Map<String, dynamic> data, TransportType mode) {
    final expected = mode.json;
    final values = <Object?>[data['transportType'], data['transport_type']];
    for (final field in [
      'types',
      'modes',
      'transportTypes',
      'transport_types',
    ]) {
      final value = data[field];
      if (value is String) values.add(value);
      if (value is List) values.addAll(value);
    }
    return values.any((value) {
      final normalized = _normalizeMode(value);
      return normalized == expected ||
          (mode == TransportType.lrt && normalized == 'electric_train');
    });
  }

  String? _normalizeMode(Object? value) {
    if (value is! String) return null;
    return switch (value) {
      'electricTrain' => 'electric_train',
      _ => value.trim().toLowerCase(),
    };
  }
}
