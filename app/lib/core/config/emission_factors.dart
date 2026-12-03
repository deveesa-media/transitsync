import '../models/enums.dart';

/// Emission factors remain empty until an administrator supplies sourced values.
abstract final class EmissionFactors {
  static const Map<TransitMode, double> perPassengerKm = {};
  static const double? privateCarKgCo2ePerKm = null;
  static const double? urbanTreeKgCo2PerYear = null;

  static double? forMode(TransitMode mode) => perPassengerKm[mode];
}
