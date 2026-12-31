/// Supported roof catchment area units.
enum AreaUnit {
  sqm('sq. m', 'Square meters'),
  sqft('sq. ft', 'Square feet');

  const AreaUnit(this.symbol, this.label);

  final String symbol;
  final String label;

  static AreaUnit fromName(String? value) {
    return AreaUnit.values.firstWhere(
      (unit) => unit.name == value,
      orElse: () => AreaUnit.sqm,
    );
  }
}

/// Roof material categories with standard runoff coefficients.
enum RoofType {
  metal('Metal sheet', 0.90),
  concrete('Concrete / RCC', 0.85),
  tile('Clay / ceramic tile', 0.80),
  gravel('Flat gravel', 0.60),
  custom('Custom', 0.80);

  const RoofType(this.label, this.defaultCoefficient);

  final String label;
  final double defaultCoefficient;

  static RoofType fromName(String? value) {
    return RoofType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => RoofType.concrete,
    );
  }
}

/// User-entered inputs for a rainwater harvesting estimate.
class CalculationInput {
  const CalculationInput({
    required this.label,
    required this.areaValue,
    required this.areaUnit,
    required this.annualRainfallMm,
    required this.roofType,
    this.customCoefficient,
    this.householdSize,
    this.dailyDemandLitersPerPerson,
  });

  final String label;
  final double areaValue;
  final AreaUnit areaUnit;
  final double annualRainfallMm;
  final RoofType roofType;
  final double? customCoefficient;
  final int? householdSize;
  final double? dailyDemandLitersPerPerson;

  Map<String, Object?> toJson() => {
        'label': label,
        'areaValue': areaValue,
        'areaUnit': areaUnit.name,
        'annualRainfallMm': annualRainfallMm,
        'roofType': roofType.name,
        'customCoefficient': customCoefficient,
        'householdSize': householdSize,
        'dailyDemandLitersPerPerson': dailyDemandLitersPerPerson,
      };

  factory CalculationInput.fromJson(Map<String, Object?> json) {
    return CalculationInput(
      label: (json['label'] as String?) ?? 'Untitled estimate',
      areaValue: (json['areaValue'] as num?)?.toDouble() ?? 0,
      areaUnit: AreaUnit.fromName(json['areaUnit'] as String?),
      annualRainfallMm: (json['annualRainfallMm'] as num?)?.toDouble() ?? 0,
      roofType: RoofType.fromName(json['roofType'] as String?),
      customCoefficient: (json['customCoefficient'] as num?)?.toDouble(),
      householdSize: (json['householdSize'] as num?)?.toInt(),
      dailyDemandLitersPerPerson:
          (json['dailyDemandLitersPerPerson'] as num?)?.toDouble(),
    );
  }
}

/// Computed rainwater harvesting outputs.
class CalculationResult {
  const CalculationResult({
    required this.areaSqMeters,
    required this.effectiveCoefficient,
    required this.annualHarvestLiters,
    required this.monthlyAverageLiters,
    required this.recommendedTankLiters,
    this.daysOfSupply,
  });

  final double areaSqMeters;
  final double effectiveCoefficient;
  final double annualHarvestLiters;
  final double monthlyAverageLiters;
  final double recommendedTankLiters;
  final double? daysOfSupply;

  Map<String, Object?> toJson() => {
        'areaSqMeters': areaSqMeters,
        'effectiveCoefficient': effectiveCoefficient,
        'annualHarvestLiters': annualHarvestLiters,
        'monthlyAverageLiters': monthlyAverageLiters,
        'recommendedTankLiters': recommendedTankLiters,
        'daysOfSupply': daysOfSupply,
      };

  factory CalculationResult.fromJson(Map<String, Object?> json) {
    return CalculationResult(
      areaSqMeters: (json['areaSqMeters'] as num?)?.toDouble() ?? 0,
      effectiveCoefficient:
          (json['effectiveCoefficient'] as num?)?.toDouble() ?? 0,
      annualHarvestLiters:
          (json['annualHarvestLiters'] as num?)?.toDouble() ?? 0,
      monthlyAverageLiters:
          (json['monthlyAverageLiters'] as num?)?.toDouble() ?? 0,
      recommendedTankLiters:
          (json['recommendedTankLiters'] as num?)?.toDouble() ?? 0,
      daysOfSupply: (json['daysOfSupply'] as num?)?.toDouble(),
    );
  }
}

/// Persisted calculation entry stored in local history.
class CalculationRecord {
  const CalculationRecord({
    required this.id,
    required this.createdAt,
    required this.input,
    required this.result,
  });

  final String id;
  final DateTime createdAt;
  final CalculationInput input;
  final CalculationResult result;

  Map<String, Object?> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'input': input.toJson(),
        'result': result.toJson(),
      };

  factory CalculationRecord.fromJson(Map<String, Object?> json) {
    final inputMap =
        (json['input'] as Map<String, Object?>?) ?? const <String, Object?>{};
    final resultMap =
        (json['result'] as Map<String, Object?>?) ?? const <String, Object?>{};

    return CalculationRecord(
      id: (json['id'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      input: CalculationInput.fromJson(inputMap),
      result: CalculationResult.fromJson(resultMap),
    );
  }
}
