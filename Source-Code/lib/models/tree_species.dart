import 'package:material_ui/material_ui.dart';

/// Categories used to filter trees in the TREVIA catalogue.
enum TreeCategory {
  shade('Shade'),
  fruit('Fruit'),
  flowering('Flowering'),
  medicinal('Medicinal'),
  native('Native');

  const TreeCategory(this.label);

  final String label;
}

/// Offline model representing a tree species in the TREVIA catalogue.
class TreeSpecies {
  const TreeSpecies({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.waterNeed,
    required this.sunlight,
    required this.growthRate,
    required this.heightRange,
    required this.co2PerYearKg,
    required this.description,
    required this.benefits,
    required this.bannerStart,
    required this.bannerEnd,
    required this.icon,
    this.imageAsset,
  });

  final String id;
  final String commonName;
  final String scientificName;
  final TreeCategory category;
  final String waterNeed;
  final String sunlight;
  final String growthRate;
  final String heightRange;
  final int co2PerYearKg;
  final String description;
  final List<String> benefits;
  final Color bannerStart;
  final Color bannerEnd;
  final IconData icon;
  final String? imageAsset;
}

/// Built-in offline catalogue of popular native, shade, fruit, and medicinal trees.
const List<TreeSpecies> treeCatalogueData = [
  TreeSpecies(
    id: 'neem',
    commonName: 'Neem',
    scientificName: 'Azadirachta indica',
    category: TreeCategory.medicinal,
    waterNeed: 'Low',
    sunlight: 'Full sun',
    growthRate: 'Fast',
    heightRange: '15–20 m',
    co2PerYearKg: 24,
    description:
        'A hardy evergreen prized for its dense cooling shade, drought tolerance, and traditional medicinal uses.',
    benefits: ['Air purification', 'Natural pest repellent', 'Drought tolerant'],
    bannerStart: Color(0xFF1B4D3E),
    bannerEnd: Color(0xFF3E8E63),
    icon: Icons.park_rounded,
  ),
  TreeSpecies(
    id: 'banyan',
    commonName: 'Banyan',
    scientificName: 'Ficus benghalensis',
    category: TreeCategory.shade,
    waterNeed: 'Moderate',
    sunlight: 'Full sun',
    growthRate: 'Moderate',
    heightRange: '20–30 m',
    co2PerYearKg: 30,
    description:
        'Iconic wide-canopy tree that creates expansive natural shelter and supports rich urban birdlife.',
    benefits: ['Wide shade canopy', 'High CO₂ absorption', 'Bird habitat'],
    bannerStart: Color(0xFF163D32),
    bannerEnd: Color(0xFF2E7D32),
    icon: Icons.forest_rounded,
  ),
  TreeSpecies(
    id: 'mango',
    commonName: 'Mango',
    scientificName: 'Mangifera indica',
    category: TreeCategory.fruit,
    waterNeed: 'Moderate',
    sunlight: 'Full sun',
    growthRate: 'Moderate',
    heightRange: '10–20 m',
    co2PerYearKg: 22,
    description:
        'A beloved tropical evergreen offering sweet seasonal fruit alongside lush, cooling foliage.',
    benefits: ['Edible seasonal fruit', 'Pollinator friendly', 'Dense canopy'],
    bannerStart: Color(0xFF2E6B3E),
    bannerEnd: Color(0xFF7CB342),
    icon: Icons.eco_rounded,
  ),
  TreeSpecies(
    id: 'gulmohar',
    commonName: 'Gulmohar',
    scientificName: 'Delonix regia',
    category: TreeCategory.flowering,
    waterNeed: 'Low',
    sunlight: 'Full sun',
    growthRate: 'Fast',
    heightRange: '10–15 m',
    co2PerYearKg: 19,
    description:
        'Ornamental umbrella-shaped tree known for its vivid scarlet-orange summer blooms.',
    benefits: ['Vibrant seasonal blooms', 'Urban street shade', 'Low water'],
    bannerStart: Color(0xFF3E5F3D),
    bannerEnd: Color(0xFFD86D3A),
    icon: Icons.local_florist_rounded,
  ),
  TreeSpecies(
    id: 'peepal',
    commonName: 'Peepal',
    scientificName: 'Ficus religiosa',
    category: TreeCategory.native,
    waterNeed: 'Low',
    sunlight: 'Full sun',
    growthRate: 'Fast',
    heightRange: '18–28 m',
    co2PerYearKg: 28,
    description:
        'A revered native fig tree with heart-shaped leaves that rustle in the lightest breeze.',
    benefits: ['High oxygen release', 'Long lifespan', 'Supports wildlife'],
    bannerStart: Color(0xFF1F4D3A),
    bannerEnd: Color(0xFF4CAF50),
    icon: Icons.nature_rounded,
  ),
  TreeSpecies(
    id: 'jamun',
    commonName: 'Jamun',
    scientificName: 'Syzygium cumini',
    category: TreeCategory.fruit,
    waterNeed: 'Moderate',
    sunlight: 'Full sun',
    growthRate: 'Moderate',
    heightRange: '15–22 m',
    co2PerYearKg: 23,
    description:
        'Resilient avenue and orchard tree producing antioxidant-rich purple berries each summer.',
    benefits: ['Nutrient-rich fruit', 'Attracts birds', 'Erosion control'],
    bannerStart: Color(0xFF214A42),
    bannerEnd: Color(0xFF6A4C93),
    icon: Icons.spa_rounded,
  ),
  TreeSpecies(
    id: 'rain_tree',
    commonName: 'Rain Tree',
    scientificName: 'Samanea saman',
    category: TreeCategory.shade,
    waterNeed: 'Moderate',
    sunlight: 'Full sun',
    growthRate: 'Fast',
    heightRange: '15–25 m',
    co2PerYearKg: 29,
    description:
        'Fast-growing canopy tree whose leaflets fold at dusk and before rain, keeping parks cool.',
    benefits: ['Rapid shade cover', 'Nitrogen-fixing', 'Cooling microclimate'],
    bannerStart: Color(0xFF1B5E42),
    bannerEnd: Color(0xFF43A047),
    icon: Icons.park_outlined,
  ),
  TreeSpecies(
    id: 'amaltas',
    commonName: 'Amaltas',
    scientificName: 'Cassia fistula',
    category: TreeCategory.flowering,
    waterNeed: 'Low',
    sunlight: 'Full sun',
    growthRate: 'Moderate',
    heightRange: '8–14 m',
    co2PerYearKg: 17,
    description:
        'Also called the Golden Shower tree, famous for cascading yellow flower clusters in spring.',
    benefits: ['Pollinator magnet', 'Compact urban size', 'Drought resilient'],
    bannerStart: Color(0xFF2C5B3F),
    bannerEnd: Color(0xFFC9A227),
    icon: Icons.wb_sunny_rounded,
  ),
];
