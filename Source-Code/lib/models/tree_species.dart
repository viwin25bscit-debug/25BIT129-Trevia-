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
    required this.plantingInstructions,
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
  final List<String> plantingInstructions;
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
    benefits: [
      'Natural air purification and cooling shade',
      'Eco-friendly pest repellent properties',
      'Thrives in hot, low-rainfall regions',
    ],
    plantingInstructions: [
      'Choose a sunny spot with well-draining soil at least 4 m from buildings.',
      'Dig a pit 60 cm wide and 60 cm deep; mix topsoil with compost.',
      'Place the sapling upright at soil level and backfill gently.',
      'Water deeply twice a week for the first 3 months, then reduce as roots establish.',
    ],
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
    benefits: [
      'Expansive shade canopy cools entire plazas and parks',
      'Exceptional annual CO₂ absorption capacity',
      'Provides nesting and food for birds and pollinators',
    ],
    plantingInstructions: [
      'Pick a large open area (parks or grounds) with generous room to spread.',
      'Dig a 75 cm pit and enrich with organic manure and coarse sand.',
      'Plant at the start of the monsoon or mild season for strong rooting.',
      'Mulch around the base and water regularly until aerial roots begin developing.',
    ],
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
    benefits: [
      'Produces nutrient-rich edible fruit every summer',
      'Attracts bees and beneficial pollinators during bloom',
      'Provides dense year-round evergreen shade',
    ],
    plantingInstructions: [
      'Select a sunny location with deep, loamy, well-draining soil.',
      'Dig a 60–90 cm pit two weeks before planting and blend compost into the soil.',
      'Position the grafted sapling with the graft union well above ground level.',
      'Water consistently while young, avoiding waterlogging near the trunk.',
    ],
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
    benefits: [
      'Brilliant seasonal flowers brighten avenues and campuses',
      'Wide umbrella canopy filters harsh afternoon sunlight',
      'Low water requirement once established',
    ],
    plantingInstructions: [
      'Plant in an open, sunny spot away from narrow pavements due to surface roots.',
      'Prepare a 60 cm pit with well-drained soil and a light layer of compost.',
      'Stake the young sapling to support straight upright growth in wind.',
      'Water deeply once or twice weekly during the first dry season.',
    ],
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
    benefits: [
      'High oxygen release and dust trapping foliage',
      'Very long lifespan anchoring local ecosystems',
      'Supports diverse birds, squirrels, and insects',
    ],
    plantingInstructions: [
      'Choose a spacious site well away from walls, drains, and overhead cables.',
      'Dig a 60 cm pit and loosen compacted subsoil for deep root growth.',
      'Set the sapling straight, firm the soil lightly, and create a watering basin.',
      'Water moderately during the first year; mature trees are highly resilient.',
    ],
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
    benefits: [
      'Harvests antioxidant-rich seasonal jamun berries',
      'Strong windbreak and soil erosion protection',
      'Attracts songbirds and urban wildlife',
    ],
    plantingInstructions: [
      'Pick a bright spot with deep soil that retains light moisture.',
      'Dig a 60 cm pit and mix in well-rotted compost before planting.',
      'Plant in early monsoon or mild temperatures and add organic mulch.',
      'Water regularly during dry spells in the first 2 years.',
    ],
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
    benefits: [
      'Rapid shade coverage for playgrounds and boulevards',
      'Nitrogen-fixing roots improve surrounding soil health',
      'Creates a noticeably cooler microclimate below',
    ],
    plantingInstructions: [
      'Provide a wide open area with full sun and deep soil.',
      'Dig a 75 cm pit and blend organic matter with native soil.',
      'Transplant carefully without disturbing the root ball; tie loosely to a stake.',
      'Water evenly through establishment and prune low branches for clearance.',
    ],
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
    benefits: [
      'Magnet for native bees and butterflies',
      'Compact height suits residential gardens and streets',
      'Highly drought resilient once established',
    ],
    plantingInstructions: [
      'Select a sunny location with well-draining soil.',
      'Dig a 50–60 cm pit and incorporate compost for balanced nutrition.',
      'Plant at root-collar depth and water thoroughly right after planting.',
      'Keep the base weed-free and reduce watering gradually after 6 months.',
    ],
    bannerStart: Color(0xFF2C5B3F),
    bannerEnd: Color(0xFFC9A227),
    icon: Icons.wb_sunny_rounded,
  ),
];
