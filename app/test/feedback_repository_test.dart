import 'package:app/core/data/feedback_repository.dart';
import 'package:app/core/models/trip_feedback.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'keeps unsent feedback locally and removes it after successful sync',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final remoteStore = _FakeFeedbackRemoteStore();
      final repository = LocalFeedbackRepository(
        preferences,
        remoteStore: remoteStore,
      );
      final feedback = _feedback();
      await repository.save(feedback);

      await expectLater(
        repository.submitPending(),
        throwsA(isA<NotConnectedException>()),
      );
      expect((await repository.loadAll()).single.id, feedback.id);

      remoteStore.isOnline = true;
      await repository.submitPending();
      expect(await repository.loadAll(), isEmpty);
      expect(remoteStore.submitted.single.id, feedback.id);
    },
  );

  test('retains the local queue after a rejected Firestore write', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final remoteStore = _FakeFeedbackRemoteStore()
      ..error = const FeedbackSubmissionException('permission-denied');
    final repository = LocalFeedbackRepository(
      preferences,
      remoteStore: remoteStore,
    );
    final feedback = _feedback();
    await repository.save(feedback);

    await expectLater(
      repository.submitPending(),
      throwsA(isA<FeedbackSubmissionException>()),
    );
    expect((await repository.loadAll()).single.id, feedback.id);
  });
}

class _FakeFeedbackRemoteStore implements FeedbackRemoteStore {
  bool isOnline = false;
  Object? error;
  final List<TripFeedback> submitted = [];

  @override
  Future<void> submit(TripFeedback feedback) async {
    if (error case final Object failure) throw failure;
    if (!isOnline) {
      throw const NotConnectedException('offline');
    }
    submitted.add(feedback);
  }
}

TripFeedback _feedback() {
  final now = DateTime.utc(2026, 11, 30, 12);
  return TripFeedback(
    id: 'rating-${now.microsecondsSinceEpoch}',
    fromStationId: 'from',
    toStationId: 'to',
    stationId: 'from',
    regionId: 'region',
    rating: 5,
    driverFeedback: DriverFeedback.good,
    issue: FeedbackIssue.crowded,
    tripId: 'from:to',
    tripName: 'Central to Garden',
    note: 'On time',
    createdAt: now,
  );
}
