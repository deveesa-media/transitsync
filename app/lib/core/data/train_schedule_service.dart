import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/train_schedule.dart';

class FirestoreTrainScheduleService {
  FirestoreTrainScheduleService(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<TrainSchedule>> watchSchedules() => _firestore
      .collection('train_schedules')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map(
              (document) =>
                  TrainSchedule.fromFirestore(document.id, document.data()),
            )
            .toList(growable: false),
      );

  Future<String> create(
    TrainSchedule schedule, {
    required String changedBy,
  }) async {
    final document = _firestore.collection('train_schedules').doc();
    await document.set(_payload(schedule, changedBy));
    return document.id;
  }

  Future<void> update(TrainSchedule schedule, {required String changedBy}) =>
      _firestore
          .collection('train_schedules')
          .doc(schedule.id)
          .set(_payload(schedule, changedBy));

  Future<void> delete(String id) =>
      _firestore.collection('train_schedules').doc(id).delete();

  Map<String, Object> _payload(TrainSchedule schedule, String changedBy) => {
    ...schedule.toFirestore(),
    'updated_by': changedBy,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
