import '../models/enums.dart';

/// Approximate factors used for user-facing estimates, not formal inventories.
abstract final class EmissionFactors {
  // DESNZ, 2024 conversion factors, Scope 3 business travel: average petrol
  // car, kg CO2e per vehicle-km. Assumes the comparison car has one occupant.
  static const privateCarKgCo2ePerKm = 0.1645;

  // DESNZ, 2024 conversion factors, Scope 3 business travel, kg CO2e per
  // passenger-km. These UK factors are proxies, not Egypt-specific measurements.
  static const localBusKgCo2ePerPassengerKm = 0.10846;
  static const nationalRailKgCo2ePerPassengerKm = 0.03546;
  static const undergroundKgCo2ePerPassengerKm = 0.0278;

  // EPA 2024 Greenhouse Gas Equivalencies Calculator methodology: 0.060
  // metric tonnes CO2 per average urban tree per year.
  static const urbanTreeKgCo2PerYear = 60.0;

  static double? forMode(TransitMode mode) => switch (mode) {
    TransitMode.walk => 0,
    TransitMode.bus => localBusKgCo2ePerPassengerKm,
    TransitMode.train => nationalRailKgCo2ePerPassengerKm,
    TransitMode.metro => undergroundKgCo2ePerPassengerKm,
    TransitMode.tram || TransitMode.microbus || TransitMode.ferry => null,
  };
}
