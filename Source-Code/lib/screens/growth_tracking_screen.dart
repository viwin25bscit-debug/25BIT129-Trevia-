import 'package:material_ui/material_ui.dart';

import '../models/plantation_record.dart';
import '../models/tree_species.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';

/// Tracks planted and planned trees across the 5 TREVIA lifecycle statuses:
/// Planned, Newly Planted, Growing, Healthy, and Needs Attention.
class GrowthTrackingScreen extends StatefulWidget {
  const GrowthTrackingScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<GrowthTrackingScreen> createState() => _GrowthTrackingScreenState();
}

class _GrowthTrackingScreenState extends State<GrowthTrackingScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<PlantationRecord> _records;
  String _searchQuery = '';
  GrowthStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _records = List<PlantationRecord>.from(
      widget.storage?.loadPlantationRecords() ?? const [],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _treeCountForStatus(GrowthStatus status) {
    return _records
        .where((record) => record.status == status)
        .fold<int>(0, (sum, record) => sum + record.quantity);
  }

  int get _totalTrackedTrees =>
      _records.fold<int>(0, (sum, record) => sum + record.quantity);

  List<PlantationRecord> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      final matchesStatus =
          _statusFilter == null || record.status == _statusFilter;
      final matchesQuery = query.isEmpty ||
          record.speciesName.toLowerCase().contains(query) ||
          record.location.toLowerCase().contains(query) ||
          record.status.label.toLowerCase().contains(query) ||
          record.notes.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  bool get _hasFilters => _searchQuery.isNotEmpty || _statusFilter != null;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
    });
  }

  Future<void> _persistRecords() async {
    await widget.storage?.savePlantationRecords(_records);
  }

  Future<void> _openAddTrackedTreeSheet() async {
    final created = await showModalBottomSheet<PlantationRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddTrackedTreeSheet(),
    );
    if (created == null) {
      return;
    }
    setState(() {
      _records = [created, ..._records];
    });
    await _persistRecords();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tracking ${created.speciesName} (${created.status.label})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openUpdateStatusSheet(PlantationRecord record) async {
    final updated = await showModalBottomSheet<PlantationRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _UpdateGrowthStatusSheet(record: record),
    );
    if (updated == null) {
      return;
    }
    setState(() {
      _records = _records
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
    });
    await _persistRecords();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Updated ${updated.speciesName} to ${updated.status.label}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final records = _filteredRecords;
    final healthyCount = _treeCountForStatus(GrowthStatus.healthy);
    final attentionCount = _treeCountForStatus(GrowthStatus.needsAttention);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Growth Tracking'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: 'Add Tracked Tree',
              onPressed: _openAddTrackedTreeSheet,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
        bottom: _records.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(68),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        setState(() => _searchQuery = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search tracked trees, locations, or notes...',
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
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              itemCount: GrowthStatus.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = GrowthStatus.values[index];
                final isSelected = _statusFilter == status;
                return _GrowthStatusSummaryTile(
                  status: status,
                  count: _treeCountForStatus(status),
                  selected: isSelected,
                  onTap: () => setState(
                    () => _statusFilter = isSelected ? null : status,
                  ),
                );
              },
            ),
          ),
          if (_records.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                color: attentionCount > 0
                    ? colors.errorContainer.withValues(alpha: 0.5)
                    : colors.primaryContainer.withValues(alpha: 0.65),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        attentionCount > 0
                            ? Icons.warning_amber_rounded
                            : Icons.eco_rounded,
                        size: 20,
                        color: attentionCount > 0
                            ? colors.onErrorContainer
                            : colors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$_totalTrackedTrees tracked • $healthyCount healthy • $attentionCount need attention',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: attentionCount > 0
                                ? colors.onErrorContainer
                                : colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  ...GrowthStatus.values.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(status.label),
                        selected: _statusFilter == status,
                        onSelected: (selected) => setState(
                          () => _statusFilter = selected ? status : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Row(
                children: [
                  Text(
                    '${records.length} ${records.length == 1 ? 'entry' : 'entries'} shown',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (_hasFilters)
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
            ),
          ],
          Expanded(
            child: _records.isEmpty
                ? EmptyStateView(
                    icon: Icons.trending_up_rounded,
                    title: 'No trees tracked yet',
                    message:
                        'Add a tree to monitor progress from Planned to Healthy or flag trees that need attention.',
                    actionLabel: 'Add Tracked Tree',
                    onAction: _openAddTrackedTreeSheet,
                  )
                : records.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching trees',
                        message:
                            'Try another search term or clear your status filter.',
                        actionLabel: 'Clear filters',
                        onAction: _clearFilters,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final record = records[index];
                          return _GrowthTrackingCard(
                            record: record,
                            onUpdateStatus: () =>
                                _openUpdateStatusSheet(record),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

(Color bg, Color fg, IconData icon, double progress) _statusVisuals(
  GrowthStatus status,
  ColorScheme colors,
) {
  return switch (status) {
    GrowthStatus.planned => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        Icons.event_note_outlined,
        0.2,
      ),
    GrowthStatus.newlyPlanted => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        Icons.eco_outlined,
        0.4,
      ),
    GrowthStatus.growing => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.trending_up_rounded,
        0.7,
      ),
    GrowthStatus.healthy => (
        colors.primary,
        colors.onPrimary,
        Icons.verified_rounded,
        1.0,
      ),
    GrowthStatus.needsAttention => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.warning_amber_rounded,
        0.5,
      ),
  };
}

class _GrowthStatusSummaryTile extends StatelessWidget {
  const _GrowthStatusSummaryTile({
    required this.status,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final GrowthStatus status;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (bg, fg, icon, _) = _statusVisuals(status, colors);

    return SizedBox(
      width: 118,
      child: Card(
        color: selected ? bg : colors.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? BorderSide(color: fg.withValues(alpha: 0.5), width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: selected ? fg : colors.primary),
                    const Spacer(),
                    Text(
                      '$count',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected ? fg : colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  status.label,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? fg : colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GrowthTrackingCard extends StatelessWidget {
  const _GrowthTrackingCard({
    required this.record,
    required this.onUpdateStatus,
  });

  final PlantationRecord record;
  final VoidCallback onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (bg, fg, icon, progress) = _statusVisuals(record.status, colors);
    final updatedAt = record.lastUpdated ?? record.plantedDate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${record.speciesName} (${record.quantity})',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 13, color: fg),
                      const SizedBox(width: 4),
                      Text(
                        record.status.label,
                        style: TextStyle(
                          color: fg,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    record.location,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'Updated ${Formatters.shortDate(updatedAt)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: colors.surfaceContainer,
                valueColor: AlwaysStoppedAnimation<Color>(
                  record.status == GrowthStatus.needsAttention
                      ? colors.error
                      : colors.primary,
                ),
              ),
            ),
            if (record.heightCm != null || record.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              if (record.heightCm != null)
                Text(
                  'Height: ${record.heightCm!.toStringAsFixed(record.heightCm! % 1 == 0 ? 0 : 1)} cm • ${record.growthStage.label}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (record.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  record.notes.trim(),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onUpdateStatus,
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: const Text('Update Status'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateGrowthStatusSheet extends StatefulWidget {
  const _UpdateGrowthStatusSheet({required this.record});

  final PlantationRecord record;

  @override
  State<_UpdateGrowthStatusSheet> createState() =>
      _UpdateGrowthStatusSheetState();
}

class _UpdateGrowthStatusSheetState extends State<_UpdateGrowthStatusSheet> {
  final _formKey = GlobalKey<FormState>();
  late GrowthStatus _selectedStatus;
  late final TextEditingController _heightController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.record.status;
    _heightController = TextEditingController(
      text: widget.record.heightCm != null
          ? widget.record.heightCm!.toStringAsFixed(
              widget.record.heightCm! % 1 == 0 ? 0 : 1,
            )
          : '',
    );
    _notesController = TextEditingController(text: widget.record.notes);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final heightRaw = _heightController.text.trim();
    final updated = widget.record.copyWith(
      status: _selectedStatus,
      heightCm: heightRaw.isEmpty ? null : double.tryParse(heightRaw),
      clearHeight: heightRaw.isEmpty,
      notes: _notesController.text.trim(),
      lastUpdated: DateTime.now(),
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Update Growth Status',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.record.speciesName} (${widget.record.quantity}) • ${widget.record.location}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: GrowthStatus.values.map((status) {
                    return ChoiceChip(
                      label: Text(status.label),
                      selected: _selectedStatus == status,
                      onSelected: (_) =>
                          setState(() => _selectedStatus = status),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _heightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Height (cm) — optional',
                    prefixIcon: Icon(Icons.height_rounded),
                  ),
                  validator: (value) {
                    final raw = (value ?? '').trim();
                    if (raw.isEmpty) {
                      return null;
                    }
                    final parsed = double.tryParse(raw);
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid height';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Observation notes — optional',
                    hintText: 'Leaf health, watering needs, pests, or growth',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Update'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTrackedTreeSheet extends StatefulWidget {
  const _AddTrackedTreeSheet();

  @override
  State<_AddTrackedTreeSheet> createState() => _AddTrackedTreeSheetState();
}

class _AddTrackedTreeSheetState extends State<_AddTrackedTreeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  late String _selectedSpecies;
  GrowthStatus _selectedStatus = GrowthStatus.planned;

  static final List<String> _speciesOptions = [
    ...treeCatalogueData.map((tree) => tree.commonName),
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSpecies = _speciesOptions.first;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final now = DateTime.now();
    final record = PlantationRecord(
      id: now.microsecondsSinceEpoch.toString(),
      speciesName: _selectedSpecies,
      quantity: int.parse(_quantityController.text.trim()),
      plantedDate: now,
      location: _locationController.text.trim(),
      growthStage: _selectedStatus == GrowthStatus.planned
          ? GrowthStage.seedling
          : GrowthStage.sapling,
      status: _selectedStatus,
      notes: _notesController.text.trim(),
      lastUpdated: now,
    );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add Tracked Tree',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSpecies,
                  decoration: const InputDecoration(
                    labelText: 'Tree species',
                    prefixIcon: Icon(Icons.park_outlined),
                  ),
                  items: _speciesOptions
                      .map(
                        (name) => DropdownMenuItem<String>(
                          value: name,
                          child: Text(name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedSpecies = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<GrowthStatus>(
                  initialValue: _selectedStatus,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tracking status',
                    prefixIcon: Icon(Icons.track_changes_rounded),
                  ),
                  items: GrowthStatus.values
                      .map(
                        (status) => DropdownMenuItem<GrowthStatus>(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    prefixIcon: Icon(Icons.numbers_rounded),
                  ),
                  validator: (value) {
                    final parsed = int.tryParse((value ?? '').trim());
                    if (parsed == null || parsed < 1) {
                      return 'Enter >= 1';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g., South Garden Block',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes — optional',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Start Tracking'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
