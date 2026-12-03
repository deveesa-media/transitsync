import '../../ai/savings.dart';
import '../models/enums.dart';
import '../models/trip.dart';

class CarbonService {
  const CarbonService();

  double? co2SavedKg({required Trip trip, required double actualDistanceKm}) {
    if (!actualDistanceKm.isFinite ||
        actualDistanceKm <= 0 ||
        trip.legs.isEmpty ||
        trip.modes.length != 1) {
      return null;
    }

    final modeFactor = switch (trip.modes.single) {
      TransitMode.train => EmissionFactors2024.train,
      TransitMode.metro => EmissionFactors2024.metro,
      TransitMode.bus => EmissionFactors2024.bus,
      _ => null,
    };
    final result = calculateSavings(
      km: actualDistanceKm,
      carFactor: EmissionFactors2024.car,
      modeFactor: modeFactor,
    );
    return result.savedCo2Kg;
  }
}
