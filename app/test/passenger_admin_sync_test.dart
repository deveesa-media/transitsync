import 'dart:async';

import 'package:app/admin/auth_provider.dart';
import 'package:app/core/data/passenger_rating_store.dart';
import 'package:app/core/data/transit_report_store.dart';
import 'package:app/core/models/admin_transit_report.dart';
import 'package:app/core/models/passenger_rating.dart';
import 'package:app/core/providers/firestore_transit_reports_provider.dart';
import 'package:app/core/providers/passenger_rating_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Passenger demo rating writes to ratings and streams to Admin',
    () async {
      final firestore = FakeFirebaseFirestore();
      final container = _adminContainer(firestore);
      addTearDown(container.dispose);

      final streamedRating = Completer<List<PassengerRating>>();
      final subscription = container.listen(adminPassengerRatingsProvider, (
        previous,
        next,
      ) {
        final ratings = next.asData?.value;
        if (ratings != null &&
            ratings.isNotEmpty &&
            !streamedRating.isCompleted) {
          streamedRating.complete(ratings);
        }
      }, fireImmediately: true);
      addTearDown(subscription.close);

      await FirebasePassengerRatingStore(firestore)
          .saveDemoRating(from: 'Minya', to: 'Cairo', stars: 5, note: 'Works');

      final ratings = await streamedRating.future.timeout(
        const Duration(seconds: 2),
      );
      expect(ratings, hasLength(1));
      expect(ratings.single.from, 'Minya');
      expect(ratings.single.to, 'Cairo');
      expect(ratings.single.stars, 5);
      expect(ratings.single.note, 'Works');
      expect(ratings.single.userId, 'demo');

      final document =
          (await firestore.collection('ratings').get()).docs.single;
      expect(document.data().keys.toSet(), {
        'from',
        'to',
        'stars',
        'note',
        'createdAt',
        'userId',
      });
      expect(document.data()['createdAt'], isA<Timestamp>());
    },
  );

  test('Admin report stream reads passenger reports collection live', () async {
    final firestore = FakeFirebaseFirestore();
    final container = _adminContainer(firestore);
    addTearDown(container.dispose);

    final streamedReports = Completer<List<AdminTransitReport>>();
    final subscription = container.listen(firestoreTransitReportsProvider, (
      previous,
      next,
    ) {
      final reports = next.asData?.value;
      if (reports != null &&
          reports.isNotEmpty &&
          !streamedReports.isCompleted) {
        streamedReports.complete(reports);
      }
    }, fireImmediately: true);
    addTearDown(subscription.close);

    await FirebaseTransitReportStore(
      firestore: firestore,
      userIdProvider: () async => 'passenger-test',
    ).submit(
      scheduleId: 'test-schedule',
      reportType: 'delay',
      delayMinutes: 10,
      note: 'Test delay',
    );

    final reports = await streamedReports.future.timeout(
      const Duration(seconds: 2),
    );
    expect(reports, hasLength(1));
    expect(reports.single.reportType, 'delay');
    expect(reports.single.scheduleId, 'test-schedule');
    expect(reports.single.note, 'Test delay');
    final document = (await firestore.collection('reports').get()).docs.single;
    expect(document.data()['reporter_uid'], 'passenger-test');
    expect(document.data()['note'], 'Test delay');
  });
}

ProviderContainer _adminContainer(FakeFirebaseFirestore firestore) {
  return ProviderContainer(
    overrides: [
      adminFirebaseInitializationProvider.overrideWithValue(
        const AsyncData<void>(null),
      ),
      adminAuthProvider.overrideWith(_SignedInAdminNotifier.new),
      adminAuthFirestoreProvider.overrideWithValue(firestore),
      firestoreTransitReportsFirestoreProvider.overrideWithValue(firestore),
    ],
  );
}

class _SignedInAdminNotifier extends AdminAuthNotifier {
  @override
  bool build() => true;
}
