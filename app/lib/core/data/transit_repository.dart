import '../models/analytics.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';

/// The only door between the UI and the data.
///
/// Screens use this interface and never depend on an HTTP or JSON implementation.
/// `JsonTransitRepository` gets its typed dataset through `ApiService`, which
/// selects the bundled file or backend without changing the screen providers.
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
