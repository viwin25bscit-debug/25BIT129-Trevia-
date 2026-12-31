import '../models/plantation_record.dart';
import '../models/tree_species.dart';

/// Aggregated tree count for a single calendar month.
class MonthlyPlantingPoint {
  const MonthlyPlantingPoint({
    required this.year,
    required this.month,
    required this.label,
    required this.treesCount,
  });

  final int year;
  final int month;
  final String label;
  final int treesCount;
}

/// Pure analytics snapshot computed from saved local TREVIA data.
class PlantationAnalytics {
  const PlantationAnalytics({
    required this.totalTreesPlanted,
    required this.totalRecords,
    required this.uniqueSpeciesCount,
    required this.estimatedCo2Kg,
    required this.statusBreakdown,
    required this.healthyRatePercent,
    required this.monthlyTotals,
    required this.topSpecies,
    required this.plannedSaplings,
    required this.favouriteCount,
    required this.registeredEventsCount,
  });

  final int totalTreesPlanted;
  final int totalRecords;
  final int uniqueSpeciesCount;
  final int estimatedCo2Kg;
  final Map<GrowthStatus, int> statusBreakdown;
  final double healthyRatePercent;
  final List<MonthlyPlantingPoint> monthlyTotals;
  final List<MapEntry<String, int>> topSpecies;
  final int plannedSaplings;
  final int favouriteCount;
  final int registeredEventsCount;

  int get healthyCount => statusBreakdown[GrowthStatus.healthy] ?? 0;

  int get attentionCount => statusBreakdown[GrowthStatus.needsAttention] ?? 0;

  bool get hasRecords => totalRecords > 0;

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const int _defaultCo2PerYearKg = 20;

  static int _co2FactorFor(String speciesName) {
    final normalized = speciesName.trim().toLowerCase();
    for (final species in treeCatalogueData) {
      if (species.commonName.toLowerCase() == normalized) {
        return species.co2PerYearKg;
      }
    }
    return _defaultCo2PerYearKg;
  }

  /// Computes planting totals, health breakdown, species ranking, and
  /// a 6-month planting progress series ending at [referenceDate].
  factory PlantationAnalytics.compute({
    required List<PlantationRecord> records,
    Map<String, int> plantingQuantities = const {},
    Set<String> favouriteTreeIds = const {},
    Set<String> registeredEventIds = const {},
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final statusCounts = <GrowthStatus, int>{
      for (final status in GrowthStatus.values) status: 0,
    };
    final speciesCounts = <String, int>{};
    var totalTrees = 0;
    var totalCo2 = 0;

    for (final record in records) {
      totalTrees += record.quantity;
      totalCo2 += _co2FactorFor(record.speciesName) * record.quantity;
      statusCounts[record.status] =
          (statusCounts[record.status] ?? 0) + record.quantity;
      speciesCounts[record.speciesName] =
          (speciesCounts[record.speciesName] ?? 0) + record.quantity;
    }

    final healthyCount = statusCounts[GrowthStatus.healthy] ?? 0;
    final healthyRate =
        totalTrees == 0 ? 0.0 : (healthyCount / totalTrees) * 100.0;

    // Build rolling 6-month buckets ending at `now`.
    final monthlyPoints = <MonthlyPlantingPoint>[];
    for (var offset = 5; offset >= 0; offset--) {
      final bucketDate = DateTime(now.year, now.month - offset, 1);
      final count = records
          .where(
            (record) =>
                record.plantedDate.year == bucketDate.year &&
                record.plantedDate.month == bucketDate.month,
          )
          .fold<int>(0, (sum, record) => sum + record.quantity);
      monthlyPoints.add(
        MonthlyPlantingPoint(
          year: bucketDate.year,
          month: bucketDate.month,
          label: _monthNames[bucketDate.month - 1],
          treesCount: count,
        ),
      );
    }

    final sortedSpecies = speciesCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final plannedSaplings =
        plantingQuantities.values.fold<int>(0, (sum, qty) => sum + qty);

    return PlantationAnalytics(
      totalTreesPlanted: totalTrees,
      totalRecords: records.length,
      uniqueSpeciesCount: speciesCounts.length,
      estimatedCo2Kg: totalCo2,
      statusBreakdown: statusCounts,
      healthyRatePercent: healthyRate,
      monthlyTotals: monthlyPoints,
      topSpecies: sortedSpecies.take(5).toList(),
      plannedSaplings: plannedSaplings,
      favouriteCount: favouriteTreeIds.length,
      registeredEventsCount: registeredEventIds.length,
    );
  }
}
