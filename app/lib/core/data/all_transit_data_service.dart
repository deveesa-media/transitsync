import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/transit_data.dart';
import '../services/api_service.dart';

class AllTransitDataSeeder {
  AllTransitDataSeeder(this._firestore);

  static const _datasetId = 'transitsync-transit-data';
  static const _writeChunkSize = 400;

  final FirebaseFirestore _firestore;

  Future<bool> seedIfEmpty() async {
    final marker = _firestore.collection('system_metadata').doc('transit_seed');
    final markerSnapshot = await marker.get(
      const GetOptions(source: Source.server),
    );
    final resume =
        markerSnapshot.exists &&
        markerSnapshot.data()?['status'] == 'in_progress' &&
        markerSnapshot.data()?['dataset_id'] == _datasetId;

    if (markerSnapshot.exists && !resume) return false;
    if (!resume && await _hasExistingTransitData()) return false;

    await _firestore.runTransaction((transaction) async {
      final current = await transaction.get(marker);
      if (current.exists) {
        final data = current.data();
        if (data?['status'] == 'complete') return;
        if (data?['status'] != 'in_progress' ||
            data?['dataset_id'] != _datasetId) {
          throw StateError('A different transit data seed is already present.');
        }
        return;
      }
      transaction.set(marker, {
        'dataset_id': _datasetId,
        'status': 'in_progress',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    final currentMarker = await marker.get(
      const GetOptions(source: Source.server),
    );
    if (currentMarker.data()?['status'] == 'complete') return false;

    final dataset = await AssetTransitDataSource(
      path: ApiConfig.assetPath,
    ).load();
    await _writeMissingLines(dataset.lines);
    await _writeMissingStations(dataset);
    await marker.set({
      'dataset_id': _datasetId,
      'status': 'complete',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    debugPrint(
      'Bundled transit seed complete: '
      '${dataset.stations.length} stations, ${dataset.lines.length} lines.',
    );
    return true;
  }

  Future<bool> _hasExistingTransitData() async {
    const collections = [
      'stations',
      'lines',
      'prices',
      'transport_settings',
      'train_schedules',
    ];
    for (final name in collections) {
      final snapshot = await _firestore
          .collection(name)
          .limit(1)
          .get(const GetOptions(source: Source.server));
      if (snapshot.docs.isNotEmpty) {
        debugPrint(
          'Bundled transit seed skipped: Firestore "$name" is not empty.',
        );
        return true;
      }
    }
    return false;
  }

  Future<void> _writeMissingLines(List<TransitLine> lines) async {
    final collection = _firestore.collection('lines');
    for (var start = 0; start < lines.length; start += _writeChunkSize) {
      final chunk = lines.skip(start).take(_writeChunkSize).toList();
      await _firestore.runTransaction((transaction) async {
        final documents = await Future.wait(
          chunk.map((line) => transaction.get(collection.doc(line.id))),
        );
        for (var index = 0; index < chunk.length; index++) {
          if (documents[index].exists) continue;
          final line = chunk[index];
          transaction.set(collection.doc(line.id), {
            'name': line.nameAr,
            'mode': line.transportType.json,
            'transport_type': line.transportType.json,
            'color': '#176B87',
            'isActive': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    }
  }

  Future<void> _writeMissingStations(TransitDataset dataset) async {
    final lineEntries = <String, List<(String, int)>>{};
    for (final line in dataset.lines) {
      for (var index = 0; index < line.stationIds.length; index++) {
        lineEntries.putIfAbsent(line.stationIds[index], () => []).add((
          line.id,
          index,
        ));
      }
    }
    final collection = _firestore.collection('stations');
    for (
      var start = 0;
      start < dataset.stations.length;
      start += _writeChunkSize
    ) {
      final chunk = dataset.stations.skip(start).take(_writeChunkSize).toList();
      await _firestore.runTransaction((transaction) async {
        final documents = await Future.wait(
          chunk.map((station) => transaction.get(collection.doc(station.id))),
        );
        for (var index = 0; index < chunk.length; index++) {
          if (documents[index].exists) continue;
          final station = chunk[index];
          final memberships = lineEntries[station.id] ?? const [];
          final lineIds = memberships.map((entry) => entry.$1).toList();
          final transportTypes = station.types
              .map((type) => type.json)
              .toList(growable: false);
          transaction.set(collection.doc(station.id), {
            'name': station.nameAr,
            'name_ar': station.nameAr,
            'name_en': station.nameEn,
            'english_name': station.nameEn,
            'lineId':
                lineIds.firstOrNull ?? '${station.types.first.json}-unassigned',
            'lineIds': lineIds,
            'lat': station.hasCoordinates ? station.lat : null,
            'lng': station.hasCoordinates ? station.lng : null,
            'order': memberships.firstOrNull?.$2 ?? index + start,
            'StationOrder': memberships.firstOrNull?.$2 ?? index + start,
            'isActive': true,
            'region': station.region ?? '',
            'governorate': station.governorate,
            'city': station.city,
            'country': station.country,
            'transportType': transportTypes.first,
            'transportTypes': transportTypes,
            'coord_pending': !station.hasCoordinates,
            'address_ar': station.addressAr,
            'landmark': station.landmark,
            'area': station.area,
            'source': station.source.json,
            'source_ref': station.sourceRef,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    }
  }
}
