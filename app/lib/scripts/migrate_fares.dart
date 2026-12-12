import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../core/data/fare_migration.dart';
import '../core/services/api_service.dart';
import '../core/config/firebase_options.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  const apply = bool.fromEnvironment('MIGRATE_APPLY', defaultValue: false);
  if (!apply) {
    runApp(
      const _MigrationReport(
        'Migration was not run. Re-run with --apply to replace prices and stations.',
      ),
    );
    return;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }

    final source = await FinalAssetTransitDataSource().load();
    final migration = buildMigrationData(source);
    if (migration.prices.length != 912 ||
        migration.stations.length != 415 ||
        migration.skippedTrips.isNotEmpty) {
      throw StateError(
        'Source validation failed: ${migration.prices.length} prices, '
        '${migration.stations.length} stations, '
        '${migration.skippedTrips.length} skipped trips.',
      );
    }
    if (migration.prices.values.any(
      (document) => (document['price'] as num) > 1000,
    )) {
      throw StateError(
        'Source contains a price above 1000 after normalization.',
      );
    }

    final firestore = FirebaseFirestore.instance;
    final prices = firestore.collection('prices');
    final stations = firestore.collection('stations');
    final oldPrices = await prices.get(const GetOptions(source: Source.server));
    final oldStations = await stations.get(
      const GetOptions(source: Source.server),
    );
    _report(
      'Existing documents: prices=${oldPrices.size}, stations=${oldStations.size}',
    );

    await _deleteDocuments(oldPrices.docs);
    await _deleteDocuments(oldStations.docs);
    await _writeDocuments(prices, migration.prices);
    await _writeDocuments(stations, migration.stations);

    final priceCount = (await prices.get(
      const GetOptions(source: Source.server),
    )).size;
    final stationCount = (await stations.get(
      const GetOptions(source: Source.server),
    )).size;
    final ratingsCount =
        (await firestore
                .collection('ratings')
                .get(const GetOptions(source: Source.server)))
            .size;
    final reports = await firestore
        .collection('reports')
        .get(const GetOptions(source: Source.server));
    final testReportCount = reports.docs.where((document) {
      final values = document.data().values.whereType<String>().join(' ');
      final normalized = values.toLowerCase();
      return normalized.contains('test') ||
          normalized.contains('demo') ||
          values.contains('تجربة') ||
          values.contains('تجريبية');
    }).length;
    final pricesOverLimit =
        (await prices.get(const GetOptions(source: Source.server))).docs
            .where((document) {
              final price = document.data()['price'];
              return price is num && price > 1000;
            })
            .length;

    final summary =
        'Verified: prices=$priceCount, stations=$stationCount, '
        'ratings=$ratingsCount, reports=${reports.size}, '
        'test reports=$testReportCount, '
        'prices above 1000=$pricesOverLimit.';
    _report(summary);
    if (priceCount != 912 ||
        stationCount != 415 ||
        ratingsCount != 0 ||
        testReportCount != 0 ||
        pricesOverLimit != 0) {
      throw StateError('Post-migration verification failed. $summary');
    }
    runApp(_MigrationReport(summary));
  } on Object catch (error, stack) {
    final message = 'Migration failed: $error\n\n$stack';
    _report(message);
    runApp(_MigrationReport(message));
    Error.throwWithStackTrace(error, stack);
  }
}

Future<void> _deleteDocuments(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
) async {
  final firestore = FirebaseFirestore.instance;
  for (var start = 0; start < documents.length; start += 400) {
    final batch = firestore.batch();
    for (final document in documents.skip(start).take(400)) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }
}

Future<void> _writeDocuments(
  CollectionReference<Map<String, dynamic>> collection,
  Map<String, Map<String, Object?>> documents,
) async {
  final entries = documents.entries.toList(growable: false);
  for (var start = 0; start < entries.length; start += 400) {
    final batch = FirebaseFirestore.instance.batch();
    for (final entry in entries.skip(start).take(400)) {
      batch.set(collection.doc(entry.key), entry.value);
    }
    await batch.commit();
  }
}

void _report(String message) {
  // ignore: avoid_print
  print(message);
}

class _MigrationReport extends StatelessWidget {
  const _MigrationReport(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SelectableText(message),
        ),
      ),
    ),
  );
}
