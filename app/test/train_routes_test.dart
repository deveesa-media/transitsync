import 'package:app/admin/screens/train_routes_screen.dart';
import 'package:app/core/data/train_route_service.dart';
import 'package:app/core/models/train_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local train routes contain verified records only', () async {
    final routes = await loadLocalTrainRoutes();
    final trainNumbers = routes.map((route) => route.trainNumber).toSet();

    expect(routes, hasLength(12));
    expect(routes.every((route) => route.isVerified), isTrue);
    expect(trainNumbers, hasLength(routes.length));
    expect(routes.where((route) => route.trainNumber == '901'), hasLength(1));
  });

  test('verified train routes have fare and schedule data', () async {
    final routes = await loadLocalTrainRoutes();

    expect(routes, isNotEmpty);
    expect(routes.every((route) => route.departureTime != null), isTrue);
    expect(routes.every((route) => route.arrivalTime != null), isTrue);
    expect(routes.every((route) => route.verificationSource != null), isTrue);
  });

  test('verified train details are not labeled as estimates', () async {
    final route = (await loadLocalTrainRoutes()).firstWhere(
      (route) => route.isVerified,
    );
    final display = trainRouteAdminDisplayData(
      route: route,
      trainNumber: route.trainNumber,
      from: route.from,
      to: route.to,
    );

    expect(display.isEstimated, isFalse);
    expect(display.status, 'موثق عبر ENR');
    expect(display.departureTime, isNot(contains('تقديري')));
    expect(display.arrivalTime, isNot(contains('تقديري')));
    expect(display.fareLabel, isNot(contains('تقديري')));
  });

  test('passenger filtering contains only verified routes', () async {
    final routes = await loadLocalTrainRoutes();
    final verifiedRoutes = routes.where((route) => route.isVerified);

    final filtered = filterAndSortTrainRoutes(routes, verifiedOnly: true);
    expect(filtered.every((route) => route.isVerified), isTrue);
    expect(
      filtered.map((route) => route.id).toSet(),
      verifiedRoutes.map((route) => route.id).toSet(),
    );
  });
}
