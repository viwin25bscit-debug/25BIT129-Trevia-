import 'package:material_ui/material_ui.dart';

import '../models/tree_species.dart';
import '../services/local_storage_service.dart';
import '../widgets/empty_state_view.dart';
import 'growth_tracking_screen.dart';
import 'plantation_records_screen.dart';
import 'planting_list_screen.dart';
import 'tree_detail_screen.dart';

/// Searchable, filterable tree catalogue with persistent favourites and
/// navigation to [TreeDetailScreen].
class TreesScreen extends StatefulWidget {
  const TreesScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<TreesScreen> createState() => _TreesScreenState();
}

class _TreesScreenState extends State<TreesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _favouriteIds;
  late Map<String, int> _plantingQuantities;
  String _searchQuery = '';
  TreeCategory? _selectedCategory;
  bool _favouritesOnly = false;

  @override
  void initState() {
    super.initState();
    _favouriteIds = widget.storage?.loadFavouriteTreeIds() ?? <String>{};
    _plantingQuantities =
        widget.storage?.loadPlantingQuantities() ?? <String, int>{};
  }

  int get _totalPlannedSaplings =>
      _plantingQuantities.values.fold<int>(0, (sum, count) => sum + count);

  List<TreeSpecies> get _filteredTrees {
    final query = _searchQuery.trim().toLowerCase();
    return treeCatalogueData.where((tree) {
      final matchesFavourite =
          !_favouritesOnly || _favouriteIds.contains(tree.id);
      final matchesCategory =
          _selectedCategory == null || tree.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          tree.commonName.toLowerCase().contains(query) ||
          tree.scientificName.toLowerCase().contains(query) ||
          tree.category.label.toLowerCase().contains(query);
      return matchesFavourite && matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setFavourite(String treeId, bool isFavourite) {
    setState(() {
      if (isFavourite) {
        _favouriteIds.add(treeId);
      } else {
        _favouriteIds.remove(treeId);
      }
    });
    widget.storage?.saveFavouriteTreeIds(_favouriteIds);
  }

  void _setQuantity(String treeId, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _plantingQuantities.remove(treeId);
      } else {
        _plantingQuantities[treeId] = quantity;
      }
    });
    widget.storage?.savePlantingQuantities(_plantingQuantities);
  }

  void _clearPlan() {
    setState(() => _plantingQuantities.clear());
    widget.storage?.savePlantingQuantities(_plantingQuantities);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _favouritesOnly = false;
    });
  }

  void _openTreeDetails(TreeSpecies tree) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TreeDetailScreen(
          tree: tree,
          isFavourite: _favouriteIds.contains(tree.id),
          onToggleFavourite: (isFav) => _setFavourite(tree.id, isFav),
          initialQuantity: _plantingQuantities[tree.id] ?? 0,
          onChangeQuantity: (qty) => _setQuantity(tree.id, qty),
        ),
      ),
    );
  }

  void _openPlantingList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantingListScreen(
          initialFavouriteIds: _favouriteIds,
          initialQuantities: _plantingQuantities,
          onToggleFavourite: _setFavourite,
          onSetQuantity: _setQuantity,
          onClearPlan: _clearPlan,
          onOpenTree: _openTreeDetails,
        ),
      ),
    );
  }

  void _openPlantationRecords() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantationRecordsScreen(storage: widget.storage),
      ),
    );
  }

  void _openGrowthTracking() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GrowthTrackingScreen(storage: widget.storage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final trees = _filteredTrees;
    final totalPlanned = _totalPlannedSaplings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tree Catalogue'),
        actions: [
          IconButton(
            tooltip: 'Growth Tracking',
            onPressed: _openGrowthTracking,
            icon: const Icon(Icons.trending_up_rounded),
          ),
          IconButton(
            tooltip: 'Plantation Records',
            onPressed: _openPlantationRecords,
            icon: const Icon(Icons.assignment_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Favourites & Planting List',
              onPressed: _openPlantingList,
              icon: Badge(
                isLabelVisible: totalPlanned > 0,
                label: Text('$totalPlanned'),
                child: const Icon(Icons.playlist_add_check_rounded),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search trees by name or category...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null && !_favouritesOnly,
                    onSelected: (_) => setState(() {
                      _selectedCategory = null;
                      _favouritesOnly = false;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(
                      _favouritesOnly
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 16,
                    ),
                    label: Text(
                      _favouriteIds.isEmpty
                          ? 'Favourites'
                          : 'Favourites (${_favouriteIds.length})',
                    ),
                    selected: _favouritesOnly,
                    onSelected: (selected) =>
                        setState(() => _favouritesOnly = selected),
                  ),
                ),
                ...TreeCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: Row(
              children: [
                Text(
                  '${trees.length} species found',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_searchQuery.isNotEmpty ||
                    _selectedCategory != null ||
                    _favouritesOnly)
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear filters'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: trees.isEmpty
                ? EmptyStateView(
                    icon: _favouritesOnly
                        ? Icons.favorite_border_rounded
                        : Icons.search_off_rounded,
                    title: _favouritesOnly
                        ? 'No favourite trees yet'
                        : 'No matching trees',
                    message: _favouritesOnly
                        ? 'Tap the heart icon on any tree to save it to your favourites.'
                        : 'Try a different species name or reset your category filter.',
                    actionLabel: 'Clear filters',
                    onAction: _clearFilters,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: trees.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final tree = trees[index];
                      final isFav = _favouriteIds.contains(tree.id);
                      return _TreeCatalogueCard(
                        tree: tree,
                        isFavourite: isFav,
                        onToggleFavourite: () => _setFavourite(tree.id, !isFav),
                        onTap: () => _openTreeDetails(tree),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TreeCatalogueCard extends StatelessWidget {
  const _TreeCatalogueCard({
    required this.tree,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onTap,
  });

  final TreeSpecies tree;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TreeImageBanner(
              tree: tree,
              height: 124,
              isFavourite: isFavourite,
              onToggleFavourite: onToggleFavourite,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tree.commonName,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${tree.co2PerYearKg} kg CO₂/yr',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tree.scientificName,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoTag(
                        icon: Icons.water_drop_outlined,
                        text: '${tree.waterNeed} water',
                      ),
                      _InfoTag(
                        icon: Icons.speed_rounded,
                        text: '${tree.growthRate} growth',
                      ),
                      _InfoTag(
                        icon: Icons.height_rounded,
                        text: tree.heightRange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TreeImageBanner extends StatelessWidget {
  const _TreeImageBanner({
    required this.tree,
    required this.height,
    required this.isFavourite,
    required this.onToggleFavourite,
  });

  final TreeSpecies tree;
  final double height;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'tree-banner-${tree.id}',
      child: Container(
        height: height,
        width: double.infinity,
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
              right: -18,
              bottom: -18,
              child: Icon(
                tree.icon,
                size: height * 0.95,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(tree.icon, color: Colors.white, size: 32),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tree.category.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Material(
                color: Colors.black.withValues(alpha: 0.26),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: isFavourite
                      ? 'Remove from favourites'
                      : 'Add to favourites',
                  onPressed: onToggleFavourite,
                  icon: Icon(
                    isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color:
                        isFavourite ? const Color(0xFFFFCDD2) : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
