import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/plantation_record.dart';
import 'package:rainwater_calculator/utils/plantation_analytics.dart';

void main() {
  test('PlantationAnalytics computes totals, health, species, and 6-month series',
      () {
    final records = [
      PlantationRecord(
        id: '1',
        speciesName: 'Neem', // 24 kg CO2/yr
        quantity: 4,
        plantedDate: DateTime(2026, 12, 10),
        location: 'North Zone',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.healthy,
      ),
      PlantationRecord(
        id: '2',
        speciesName: 'Mango', // 22 kg CO2/yr
        quantity: 2,
        plantedDate: DateTime(2026, 10, 5),
        location: 'South Yard',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.growing,
      ),
      PlantationRecord(
        id: '3',
        speciesName: 'Neem', // 24 kg CO2/yr
        quantity: 2,
        plantedDate: DateTime(2026, 12, 20),
        location: 'East Park',
        growthStage: GrowthStage.seedling,
        status: GrowthStatus.needsAttention,
      ),
    ];

    final analytics = PlantationAnalytics.compute(
      records: records,
      plantingQuantities: {'banyan': 5},
      favouriteTreeIds: {'neem', 'mango'},
      registeredEventIds: {'ev-1'},
      referenceDate: DateTime(2026, 12, 31),
    );

    expect(analytics.totalTreesPlanted, 8);
    expect(analytics.totalRecords, 3);
    expect(analytics.uniqueSpeciesCount, 2);
    // (4 + 2) * 24 + 2 * 22 = 144 + 44 = 188
    expect(analytics.estimatedCo2Kg, 188);
    expect(analytics.statusBreakdown[GrowthStatus.healthy], 4);
    expect(analytics.statusBreakdown[GrowthStatus.growing], 2);
    expect(analytics.statusBreakdown[GrowthStatus.needsAttention], 2);
    expect(analytics.healthyRatePercent, 50.0);
    expect(analytics.plannedSaplings, 5);
    expect(analytics.favouriteCount, 2);
    expect(analytics.registeredEventsCount, 1);

    // Top species sorted descending.
    expect(analytics.topSpecies.first.key, 'Neem');
    expect(analytics.topSpecies.first.value, 6);
    expect(analytics.topSpecies.last.key, 'Mango');
    expect(analytics.topSpecies.last.value, 2);

    // 6-month window Jul..Dec 2026.
    expect(analytics.monthlyTotals.length, 6);
    expect(analytics.monthlyTotals.first.label, 'Jul');
    expect(analytics.monthlyTotals.last.label, 'Dec');
    expect(analytics.monthlyTotals.last.treesCount, 6); // 4 + 2 in Dec
    expect(analytics.monthlyTotals[3].label, 'Oct');
    expect(analytics.monthlyTotals[3].treesCount, 2);
  });
}
