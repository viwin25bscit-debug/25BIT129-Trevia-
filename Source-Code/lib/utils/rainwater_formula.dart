import '../core/app_constants.dart';
import '../models/calculation_record.dart';

/// Pure calculation helpers for rainwater harvesting estimates.
abstract final class RainwaterFormula {
  static double toSquareMeters(double areaValue, AreaUnit unit) {
    if (unit == AreaUnit.sqft) {
      return areaValue * AppConstants.sqFtToSqM;
    }
    return areaValue;
  }

  static double effectiveCoefficient(
    RoofType roofType, {
    double? customCoefficient,
  }) {
    if (roofType == RoofType.custom && customCoefficient != null) {
      return customCoefficient.clamp(
        AppConstants.minCustomCoefficient,
        AppConstants.maxCustomCoefficient,
      );
    }
    return roofType.defaultCoefficient;
  }

  /// Calculates annual, monthly, and recommended storage volumes from [input].
  static CalculationResult calculate(CalculationInput input) {
    final areaSqM = toSquareMeters(input.areaValue, input.areaUnit);
    final coeff = effectiveCoefficient(
      input.roofType,
      customCoefficient: input.customCoefficient,
    );

    final annualLiters = areaSqM * input.annualRainfallMm * coeff;
    final monthlyLiters = annualLiters / 12.0;
    final tankLiters = annualLiters * AppConstants.tankBufferFraction;

    double? daysOfSupply;
    final members = input.householdSize;
    final demand = input.dailyDemandLitersPerPerson;
    if (members != null && members > 0 && demand != null && demand > 0) {
      daysOfSupply = annualLiters / (members * demand);
    }

    return CalculationResult(
      areaSqMeters: areaSqM,
      effectiveCoefficient: coeff,
      annualHarvestLiters: annualLiters,
      monthlyAverageLiters: monthlyLiters,
      recommendedTankLiters: tankLiters,
      daysOfSupply: daysOfSupply,
    );
  }
}
