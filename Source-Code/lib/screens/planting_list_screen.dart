import 'package:material_ui/material_ui.dart';

import '../models/tree_species.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';

/// Screen for managing saved favourite trees and local planting quantities.
class PlantingListScreen extends StatefulWidget {
  const PlantingListScreen({
    super.key,
    required this.initialFavouriteIds,
    required this.initialQuantities,
    required this.onToggleFavourite,
    required this.onSetQuantity,
    required this.onClearPlan,
    required this.onOpenTree,
  });

  final Set<String> initialFavouriteIds;
  final Map<String, int> initialQuantities;
  final void Function(String treeId, bool isFavourite) onToggleFavourite;
  final void Function(String treeId, int quantity) onSetQuantity;
  final VoidCallback onClearPlan;
  final ValueChanged<TreeSpecies> onOpenTree;

  @override
  State<PlantingListScreen> createState() => _PlantingListScreenState();
}

class _PlantingListScreenState extends State<PlantingListScreen> {
  late Set<String> _favouriteIds;
  late Map<String, int> _quantities;

  @override
  void initState() {
    super.initState();
    _favouriteIds = Set<String>.from(widget.initialFavouriteIds);
    _quantities = Map<String, int>.from(widget.initialQuantities);
  }

  TreeSpecies? _findTree(String id) {
    for (final tree in treeCatalogueData) {
      if (tree.id == id) {
        return tree;
      }
    }
    return null;
  }

  int get _totalSaplings =>
      _quantities.values.fold<int>(0, (sum, count) => sum + count);

  int get _estimatedCo2Kg {
    var total = 0;
    _quantities.forEach((id, count) {
      final tree = _findTree(id);
      if (tree != null) {
        total += tree.co2PerYearKg * count;
      }
    });
    return total;
  }

  void _updateQuantity(String treeId, int nextQuantity) {
    setState(() {
      if (nextQuantity <= 0) {
        _quantities.remove(treeId);
      } else {
        _quantities[treeId] = nextQuantity;
      }
    });
    widget.onSetQuantity(treeId, nextQuantity <= 0 ? 0 : nextQuantity);
  }

  void _toggleFavourite(String treeId, bool nextValue) {
    setState(() {
      if (nextValue) {
        _favouriteIds.add(treeId);
      } else {
        _favouriteIds.remove(treeId);
      }
    });
    widget.onToggleFavourite(treeId, nextValue);
  }

  Future<void> _confirmClearPlan() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear planting list?'),
        content: const Text(
          'This removes all planned sapling quantities from your local list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _quantities.clear());
      widget.onClearPlan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final plannedTrees = _quantities.entries
        .map((entry) => (_findTree(entry.key), entry.value))
        .where((pair) => pair.$1 != null)
        .map((pair) => (pair.$1!, pair.$2))
        .toList();

    final favouriteTrees = treeCatalogueData
        .where((tree) => _favouriteIds.contains(tree.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favourites & Planting List'),
          actions: [
            if (plannedTrees.isNotEmpty)
              IconButton(
                tooltip: 'Clear planting list',
                onPressed: _confirmClearPlan,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Planting List ($_totalSaplings)'),
              Tab(text: 'Favourites (${favouriteTrees.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPlantingListTab(context, plannedTrees),
            _buildFavouritesTab(context, favouriteTrees),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantingListTab(
    BuildContext context,
    List<(TreeSpecies, int)> plannedTrees,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (plannedTrees.isEmpty) {
      return const EmptyStateView(
        icon: Icons.format_list_bulleted_add,
        title: 'Your planting list is empty',
        message:
            'Add trees from the catalogue or your favourites to plan sapling quantities.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: 'Total Saplings',
                value: '$_totalSaplings',
                subtitle: '${plannedTrees.length} species',
                icon: Icons.park_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                label: 'Est. CO₂ / year',
                value: '$_estimatedCo2Kg kg',
                subtitle: 'Projected offset',
                icon: Icons.cloud_done_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...plannedTrees.map((entry) {
          final tree = entry.$1;
          final quantity = entry.$2;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [tree.bannerStart, tree.bannerEnd],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(tree.icon, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tree.commonName,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${tree.category.label} • ${tree.co2PerYearKg * quantity} kg CO₂/yr',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Decrease quantity',
                      onPressed: () => _updateQuantity(tree.id, quantity - 1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$quantity',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Increase quantity',
                      onPressed: () => _updateQuantity(tree.id, quantity + 1),
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFavouritesTab(
    BuildContext context,
    List<TreeSpecies> favouriteTrees,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (favouriteTrees.isEmpty) {
      return const EmptyStateView(
        icon: Icons.favorite_border_rounded,
        title: 'No favourite trees saved',
        message:
            'Tap the heart icon on any tree to keep quick access to your top picks.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: favouriteTrees.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tree = favouriteTrees[index];
        final qty = _quantities[tree.id] ?? 0;

        return Card(
          child: ListTile(
            onTap: () => widget.onOpenTree(tree),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tree.bannerStart, tree.bannerEnd],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(tree.icon, color: Colors.white, size: 22),
            ),
            title: Text(
              tree.commonName,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              qty > 0
                  ? '${tree.category.label} • $qty planned'
                  : tree.category.label,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.tonal(
                  onPressed: () => _updateQuantity(tree.id, qty + 1),
                  child: Text(qty > 0 ? '+1 ($qty)' : '+ Plan'),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Remove from favourites',
                  onPressed: () => _toggleFavourite(tree.id, false),
                  icon: Icon(
                    Icons.favorite_rounded,
                    color: colors.error,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
