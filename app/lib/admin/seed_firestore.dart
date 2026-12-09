import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/data/train_route_service.dart';
import '../core/models/train_route.dart';

const cairoAlexandriaVerifiedRouteIds = <String>{
  'cairo-alexandria-901-enr-20261205',
  'cairo-alexandria-903-enr-20261205',
  'cairo-alexandria-905-enr-20261205',
  'cairo-alexandria-911-enr-20261205',
  'cairo-alexandria-913-enr-20261205',
  'cairo-alexandria-915-enr-20261205',
  'cairo-alexandria-917-enr-20261205',
  'cairo-alexandria-919-enr-20261205',
  'cairo-alexandria-921-enr-20261205',
  'cairo-alexandria-927-enr-20261205',
  'cairo-alexandria-2023-enr-20261205',
  'cairo-alexandria-2025-enr-20261205',
};

class NoVerifiedTrainRoutesException implements Exception {
  const NoVerifiedTrainRoutesException();

  @override
  String toString() => 'لا توجد رحلات مؤكدة في مصدر البيانات.';
}

class EnrLiveSourceUnavailableException implements Exception {
  const EnrLiveSourceUnavailableException();

  @override
  String toString() =>
      'تعذر جلب بيانات ENR الحية: لا توجد واجهة API رسمية ومصرح بها مهيأة '
      'في التطبيق. لم يتم رفع أي بيانات.';
}

class TrainRouteSyncResult {
  const TrainRouteSyncResult({
    required this.routesAdded,
    required this.routesSkipped,
  });

  final int routesAdded;
  final int routesSkipped;
}

Future<List<TrainRoute>> loadVerifiedTrainRoutes() async {
  final routes = await loadLocalTrainRoutes();
  return List.unmodifiable(routes.where(_isVerifiedTrainRoute));
}

Future<List<TrainRoute>> loadCairoAlexandriaVerifiedRoutes() async {
  final routes = await loadVerifiedTrainRoutes();
  return List.unmodifiable(
    routes.where((route) => cairoAlexandriaVerifiedRouteIds.contains(route.id)),
  );
}

Future<List<TrainRoute>> fetchLiveEnrTrainRoutes() async {
  throw const EnrLiveSourceUnavailableException();
}

Future<TrainRouteSyncResult> syncVerifiedTrainRoutes(
  FirebaseFirestore firestore,
  Iterable<TrainRoute> sourceRoutes,
) async {
  final routes = sourceRoutes.where(_isVerifiedTrainRoute).toList();
  if (routes.isEmpty) throw const NoVerifiedTrainRoutesException();

  var added = 0;
  var skipped = 0;
  for (final route in routes) {
    final reference = firestore.collection('train_routes').doc(route.id);
    final created = await firestore.runTransaction<bool>((transaction) async {
      final existing = await transaction.get(reference);
      if (existing.exists) return false;
      transaction.set(reference, route.toFirestore());
      return true;
    });
    if (created) {
      added++;
    } else {
      skipped++;
    }
  }
  return TrainRouteSyncResult(routesAdded: added, routesSkipped: skipped);
}

bool _isVerifiedTrainRoute(TrainRoute route) =>
    route.isVerified &&
    route.isActive != null &&
    route.isAC != null &&
    (route.price != null ||
        route.firstClassPrice != null ||
        route.secondClassPrice != null) &&
    route.departureTime != null &&
    route.arrivalTime != null &&
    route.duration != null &&
    ((route.stopsStatus == verifiedTrainStopsStatus &&
            route.stopNames.length == route.stops) ||
        (route.stopsStatus == pendingTrainStopsStatus &&
            route.stopNames.isEmpty &&
            route.stops == 0)) &&
    _isEnrSource(route.verificationSource);

bool _isEnrSource(String? source) {
  final uri = Uri.tryParse(source ?? '');
  return uri?.scheme == 'https' &&
      (uri?.host.toLowerCase() == 'enr.gov.eg' ||
          uri?.host.toLowerCase().endsWith('.enr.gov.eg') == true);
}
