import 'package:material_ui/material_ui.dart';

import '../models/tree_species.dart';

/// Full-screen detail view showing tree image banner, info, benefits,
/// step-by-step planting instructions, and favourite toggle.
class TreeDetailScreen extends StatefulWidget {
  const TreeDetailScreen({
    super.key,
    required this.tree,
    required this.isFavourite,
    required this.onToggleFavourite,
    this.initialQuantity = 0,
    this.onChangeQuantity,
  });

  final TreeSpecies tree;
  final bool isFavourite;
  final ValueChanged<bool> onToggleFavourite;
  final int initialQuantity;
  final ValueChanged<int>? onChangeQuantity;

  @override
  State<TreeDetailScreen> createState() => _TreeDetailScreenState();
}

class _TreeDetailScreenState extends State<TreeDetailScreen> {
  late bool _isFavourite;
  late int _quantity;

  @override
  void initState() {
    super.initState();
    _isFavourite = widget.isFavourite;
    _quantity = widget.initialQuantity;
  }

  void _updateQuantity(int nextValue) {
    final sanitized = nextValue < 0 ? 0 : nextValue;
    setState(() => _quantity = sanitized);
    widget.onChangeQuantity?.call(sanitized);
  }

  void _toggleFavourite() {
    final nextValue = !_isFavourite;
    setState(() => _isFavourite = nextValue);
    widget.onToggleFavourite(nextValue);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextValue
              ? '${widget.tree.commonName} added to favourites'
              : '${widget.tree.commonName} removed from favourites',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tree = widget.tree;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: tree.bannerStart,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: _isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: _toggleFavourite,
                icon: Icon(
                  _isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isFavourite ? const Color(0xFFFFCDD2) : Colors.white,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'tree-banner-${tree.id}',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [tree.bannerStart, tree.bannerEnd],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -28,
                        bottom: -24,
                        child: Icon(
                          tree.icon,
                          size: 210,
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            tree.icon,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tree.commonName,
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tree.scientificName,
                              style: textTheme.titleSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Chip(label: Text(tree.category.label)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tree.description,
                    style: textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _DetailMetric(
                        icon: Icons.water_drop_outlined,
                        label: 'Water',
                        value: tree.waterNeed,
                      ),
                      _DetailMetric(
                        icon: Icons.wb_sunny_outlined,
                        label: 'Sunlight',
                        value: tree.sunlight,
                      ),
                      _DetailMetric(
                        icon: Icons.speed_rounded,
                        label: 'Growth',
                        value: tree.growthRate,
                      ),
                      _DetailMetric(
                        icon: Icons.height_rounded,
                        label: 'Height',
                        value: tree.heightRange,
                      ),
                      _DetailMetric(
                        icon: Icons.cloud_done_outlined,
                        label: 'CO₂ / year',
                        value: '${tree.co2PerYearKg} kg',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Benefits',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: tree.benefits
                            .map(
                              (benefit) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.eco_rounded,
                                      size: 20,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        benefit,
                                        style: textTheme.bodyMedium?.copyWith(
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Planting Instructions',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(tree.plantingInstructions.length, (index) {
                    final step = tree.plantingInstructions[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: colors.primaryContainer,
                                child: Text(
                                  '${index + 1}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  step,
                                  style: textTheme.bodyMedium?.copyWith(
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              if (widget.onChangeQuantity != null) ...[
                if (_quantity == 0)
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _updateQuantity(1),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add to Plan'),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Decrease quantity',
                          onPressed: () => _updateQuantity(_quantity - 1),
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Text(
                          '$_quantity',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Increase quantity',
                          onPressed: () => _updateQuantity(_quantity + 1),
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: _toggleFavourite,
                  icon: Icon(
                    _isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                  label: Text(
                    _isFavourite ? 'Saved' : 'Favourite',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
