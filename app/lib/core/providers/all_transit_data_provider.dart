import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/train_schedule.dart';
import '../data/all_transit_data_service.dart';
import '../data/train_schedule_service.dart';

final allTransitDataSeederProvider = Provider<AllTransitDataSeeder>((ref) {
  if (Firebase.apps.isEmpty) {
    throw StateError(
      'Firebase must be initialized before seeding transit data.',
    );
  }
  return AllTransitDataSeeder(FirebaseFirestore.instance);
});

final trainScheduleServiceProvider = Provider<FirestoreTrainScheduleService>((
  ref,
) {
  if (Firebase.apps.isEmpty) {
    throw StateError(
      'Firebase must be initialized before loading train schedules.',
    );
  }
  return FirestoreTrainScheduleService(FirebaseFirestore.instance);
});

final trainSchedulesProvider = StreamProvider<List<TrainSchedule>>((ref) {
  if (Firebase.apps.isEmpty) {
    return Stream.value(const <TrainSchedule>[]);
  }
  return ref.watch(trainScheduleServiceProvider).watchSchedules();
});
