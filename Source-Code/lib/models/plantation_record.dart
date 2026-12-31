/// Observed growth stage for a logged plantation record.
enum GrowthStage {
  seedling('Seedling'),
  sapling('Sapling'),
  established('Established'),
  mature('Mature');

  const GrowthStage(this.label);

  final String label;

  static GrowthStage fromName(String? value) {
    return GrowthStage.values.firstWhere(
      (stage) => stage.name == value,
      orElse: () => GrowthStage.sapling,
    );
  }
}

/// Offline model for a user-submitted plantation record.
class PlantationRecord {
  const PlantationRecord({
    required this.id,
    required this.speciesName,
    required this.quantity,
    required this.plantedDate,
    required this.location,
    required this.growthStage,
    this.heightCm,
    this.notes = '',
  });

  final String id;
  final String speciesName;
  final int quantity;
  final DateTime plantedDate;
  final String location;
  final GrowthStage growthStage;
  final double? heightCm;
  final String notes;

  Map<String, Object?> toJson() => {
        'id': id,
        'speciesName': speciesName,
        'quantity': quantity,
        'plantedDate': plantedDate.toIso8601String(),
        'location': location,
        'growthStage': growthStage.name,
        'heightCm': heightCm,
        'notes': notes,
      };

  factory PlantationRecord.fromJson(Map<String, Object?> json) {
    return PlantationRecord(
      id: (json['id'] as String?) ?? '',
      speciesName: (json['speciesName'] as String?) ?? 'Unknown species',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      plantedDate: DateTime.tryParse((json['plantedDate'] as String?) ?? '') ??
          DateTime.now(),
      location: (json['location'] as String?) ?? '',
      growthStage: GrowthStage.fromName(json['growthStage'] as String?),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      notes: (json['notes'] as String?) ?? '',
    );
  }
}
