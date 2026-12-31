/// Lifecycle health/tracking status for a tree in TREVIA.
enum GrowthStatus {
  planned('Planned'),
  newlyPlanted('Newly Planted'),
  growing('Growing'),
  healthy('Healthy'),
  needsAttention('Needs Attention');

  const GrowthStatus(this.label);

  final String label;

  static GrowthStatus fromName(String? value) {
    return GrowthStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => GrowthStatus.newlyPlanted,
    );
  }
}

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

/// Offline model for a user-submitted plantation record and growth tracker entry.
class PlantationRecord {
  const PlantationRecord({
    required this.id,
    required this.speciesName,
    required this.quantity,
    required this.plantedDate,
    required this.location,
    required this.growthStage,
    this.status = GrowthStatus.newlyPlanted,
    this.heightCm,
    this.notes = '',
    this.lastUpdated,
  });

  final String id;
  final String speciesName;
  final int quantity;
  final DateTime plantedDate;
  final String location;
  final GrowthStage growthStage;
  final GrowthStatus status;
  final double? heightCm;
  final String notes;
  final DateTime? lastUpdated;

  PlantationRecord copyWith({
    GrowthStatus? status,
    GrowthStage? growthStage,
    double? heightCm,
    bool clearHeight = false,
    String? notes,
    DateTime? lastUpdated,
  }) {
    return PlantationRecord(
      id: id,
      speciesName: speciesName,
      quantity: quantity,
      plantedDate: plantedDate,
      location: location,
      growthStage: growthStage ?? this.growthStage,
      status: status ?? this.status,
      heightCm: clearHeight ? null : (heightCm ?? this.heightCm),
      notes: notes ?? this.notes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'speciesName': speciesName,
        'quantity': quantity,
        'plantedDate': plantedDate.toIso8601String(),
        'location': location,
        'growthStage': growthStage.name,
        'status': status.name,
        'heightCm': heightCm,
        'notes': notes,
        'lastUpdated': lastUpdated?.toIso8601String(),
      };

  factory PlantationRecord.fromJson(Map<String, Object?> json) {
    final plantedDate =
        DateTime.tryParse((json['plantedDate'] as String?) ?? '') ??
            DateTime.now();
    return PlantationRecord(
      id: (json['id'] as String?) ?? '',
      speciesName: (json['speciesName'] as String?) ?? 'Unknown species',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      plantedDate: plantedDate,
      location: (json['location'] as String?) ?? '',
      growthStage: GrowthStage.fromName(json['growthStage'] as String?),
      status: GrowthStatus.fromName(json['status'] as String?),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      notes: (json['notes'] as String?) ?? '',
      lastUpdated:
          DateTime.tryParse((json['lastUpdated'] as String?) ?? '') ??
              plantedDate,
    );
  }
}
