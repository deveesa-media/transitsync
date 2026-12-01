enum SavingsSourceStatus { verified, unavailable }

class EmissionFactor {
  const EmissionFactor({
    required this.kgCo2PerPassengerKm,
    required this.sourceName,
    required this.year,
    required this.sourceUrl,
  });

  final double? kgCo2PerPassengerKm;
  final String sourceName;
  final int year;
  final String sourceUrl;
}

abstract final class EmissionFactors2024 {
  static const sourceName = 'UK DESNZ / DEFRA';
  static const year = 2024;
  static const sourceUrl =
      'https://www.gov.uk/government/publications/'
      'greenhouse-gas-reporting-conversion-factors-2024';

  static const car = EmissionFactor(
    kgCo2PerPassengerKm: 0.16984,
    sourceName: sourceName,
    year: year,
    sourceUrl: sourceUrl,
  );
  static const train = EmissionFactor(
    kgCo2PerPassengerKm: 0.03546,
    sourceName: sourceName,
    year: year,
    sourceUrl: sourceUrl,
  );
  static const metro = EmissionFactor(
    kgCo2PerPassengerKm: 0.02780,
    sourceName: sourceName,
    year: year,
    sourceUrl: sourceUrl,
  );
  static const bus = EmissionFactor(
    kgCo2PerPassengerKm: 0.10846,
    sourceName: sourceName,
    year: year,
    sourceUrl: sourceUrl,
  );
  static const microbus = EmissionFactor(
    kgCo2PerPassengerKm: null,
    sourceName: sourceName,
    year: year,
    sourceUrl: sourceUrl,
  );
}

class SavingsResult {
  const SavingsResult({
    required this.sourceStatus,
    required this.savedCo2Kg,
    required this.approximate,
  });

  final SavingsSourceStatus sourceStatus;
  final double? savedCo2Kg;
  final bool approximate;
}

SavingsResult calculateSavings({
  required double? km,
  required EmissionFactor? carFactor,
  required EmissionFactor? modeFactor,
}) {
  if (km == null ||
      !km.isFinite ||
      km < 0 ||
      carFactor == null ||
      modeFactor == null ||
      carFactor.kgCo2PerPassengerKm == null ||
      modeFactor.kgCo2PerPassengerKm == null) {
    return const SavingsResult(
      sourceStatus: SavingsSourceStatus.unavailable,
      savedCo2Kg: null,
      approximate: true,
    );
  }
  final saving =
      (carFactor.kgCo2PerPassengerKm! - modeFactor.kgCo2PerPassengerKm!) * km;
  return SavingsResult(
    sourceStatus: SavingsSourceStatus.verified,
    savedCo2Kg: saving > 0 ? saving : 0,
    approximate: true,
  );
}

class FuelCostResult {
  const FuelCostResult({required this.status, required this.cost});

  final SavingsSourceStatus status;
  final double? cost;
}

FuelCostResult calculateCarFuelCost({
  required double? km,
  required double? fuelPricePerUnit,
  required double? consumptionPer100Km,
}) {
  if (km == null ||
      !km.isFinite ||
      km < 0 ||
      fuelPricePerUnit == null ||
      !fuelPricePerUnit.isFinite ||
      fuelPricePerUnit <= 0 ||
      consumptionPer100Km == null ||
      !consumptionPer100Km.isFinite ||
      consumptionPer100Km <= 0) {
    return const FuelCostResult(
      status: SavingsSourceStatus.unavailable,
      cost: null,
    );
  }
  return FuelCostResult(
    status: SavingsSourceStatus.verified,
    cost: km / 100 * consumptionPer100Km * fuelPricePerUnit,
  );
}
