import '../models/analytics.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';

/// The only door between the UI and the data.
///
/// Today the app talks to [MockTransitRepository]. When the backend is ready,
/// add an `ApiTransitRepository` and switch it in `transit_providers.dart`.
/// No screen needs to change.
abstract interface class TransitRepository {
  // Passenger
  Future<List<Governorate>> getGovernorates();
  Future<List<Station>> getStations();
  Future<List<Trip>> searchTrips(TripQuery query);
  Future<Trip?> getTrip(String id);

  // Admin
  Future<OverviewStats> getOverview();
  Future<List<LineDemand>> getDemandForecast();
  Future<List<LineStatus>> getLineStatuses();
  Future<List<FleetAllocation>> getFleetAllocation();
  Future<List<PerformanceMetric>> getPerformance();
}
