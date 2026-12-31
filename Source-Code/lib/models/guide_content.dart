/// A single practical tip within a rainwater harvesting guide section.
class GuideTip {
  const GuideTip({required this.title, required this.description});

  final String title;
  final String description;
}

/// Categorized collection of harvesting tips displayed in the Guide screen.
class GuideSection {
  const GuideSection({
    required this.id,
    required this.title,
    required this.summary,
    required this.tips,
  });

  final String id;
  final String title;
  final String summary;
  final List<GuideTip> tips;
}

/// Built-in offline guide content for rainwater harvesting basics.
const List<GuideSection> defaultGuideSections = [
  GuideSection(
    id: 'collection',
    title: 'Rooftop Collection',
    summary: 'Maximize clean runoff from your catchment surface.',
    tips: [
      GuideTip(
        title: 'Choose smooth roofing materials',
        description:
            'Metal sheets and concrete roofs yield 85–90% runoff compared to rough gravel surfaces.',
      ),
      GuideTip(
        title: 'Keep gutters sloped properly',
        description:
            'A steady slope prevents standing water, mosquito breeding, and debris buildup.',
      ),
    ],
  ),
  GuideSection(
    id: 'filtration',
    title: 'First-Flush & Filtration',
    summary: 'Keep dust, leaves, and contaminants out of your storage tank.',
    tips: [
      GuideTip(
        title: 'Install a first-flush diverter',
        description:
            'Divert the initial 1–2 mm of each storm to flush dust and bird droppings away from the tank.',
      ),
      GuideTip(
        title: 'Use a mesh leaf screen',
        description:
            'A stainless-steel mesh guard at the downspout inlet blocks twigs and insects.',
      ),
    ],
  ),
  GuideSection(
    id: 'storage',
    title: 'Storage & Sizing',
    summary: 'Match tank capacity to rainfall patterns and household demand.',
    tips: [
      GuideTip(
        title: 'Start with a 25% annual buffer',
        description:
            'Sizing a tank near 25% of annual harvestable volume balances dry-spell coverage and cost.',
      ),
      GuideTip(
        title: 'Block sunlight from tanks',
        description:
            'Opaque or shaded tanks prevent algae growth and keep stored water cooler.',
      ),
    ],
  ),
  GuideSection(
    id: 'maintenance',
    title: 'Maintenance Checklist',
    summary: 'Simple seasonal checks keep your system efficient year-round.',
    tips: [
      GuideTip(
        title: 'Clean gutters before monsoon',
        description:
            'Clear fallen leaves and inspect brackets before peak rainy months begin.',
      ),
      GuideTip(
        title: 'Inspect overflow & recharge pits',
        description:
            'Route excess water safely into a garden bed or groundwater recharge pit.',
      ),
    ],
  ),
];
