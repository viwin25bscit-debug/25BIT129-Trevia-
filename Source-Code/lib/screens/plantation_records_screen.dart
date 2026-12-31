import 'package:material_ui/material_ui.dart';

import '../models/plantation_record.dart';
import '../models/tree_species.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';

/// Offline-first planting history screen supporting display, search,
/// growth-stage filtering, create, edit, and delete of plantation records.
class PlantationRecordsScreen extends StatefulWidget {
  const PlantationRecordsScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<PlantationRecordsScreen> createState() =>
      _PlantationRecordsScreenState();
}

class _PlantationRecordsScreenState extends State<PlantationRecordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<PlantationRecord> _records;
  String _searchQuery = '';
  GrowthStage? _stageFilter;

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

  int get _totalPlanted =>
      _records.fold<int>(0, (sum, record) => sum + record.quantity);

  List<PlantationRecord> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      final matchesStage =
          _stageFilter == null || record.growthStage == _stageFilter;
      final matchesQuery = query.isEmpty ||
          record.speciesName.toLowerCase().contains(query) ||
          record.location.toLowerCase().contains(query) ||
          record.growthStage.label.toLowerCase().contains(query) ||
          record.notes.toLowerCase().contains(query);
      return matchesStage && matchesQuery;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _stageFilter = null;
    });
  }

  Future<void> _saveRecord(PlantationRecord record) async {
    setState(() {
      _records = [record, ..._records];
    });
    await widget.storage?.savePlantationRecords(_records);
  }

  Future<void> _updateRecord(PlantationRecord updated) async {
    setState(() {
      _records = _records
          .map((record) => record.id == updated.id ? updated : record)
          .toList();
    });
    await widget.storage?.savePlantationRecords(_records);
  }

  Future<void> _deleteRecord(PlantationRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete plantation record?'),
        content: Text(
          'Remove ${record.quantity} ${record.speciesName} at ${record.location}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() {
      _records = _records.where((r) => r.id != record.id).toList();
    });
    await widget.storage?.savePlantationRecords(_records);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted ${record.speciesName} record')),
    );
  }

  Future<void> _openAddRecordForm() async {
    final created = await showModalBottomSheet<PlantationRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PlantationRecordFormSheet(),
    );
    if (created != null) {
      await _saveRecord(created);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${created.quantity} ${created.speciesName} record',
          ),
        ),
      );
    }
  }

  Future<void> _openEditRecordForm(PlantationRecord existing) async {
    final updated = await showModalBottomSheet<PlantationRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PlantationRecordFormSheet(existingRecord: existing),
    );
    if (updated != null) {
      await _updateRecord(updated);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated ${updated.speciesName} record'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredRecords;
    final hasFilters = _searchQuery.isNotEmpty || _stageFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plantation Records'),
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
                      hintText: 'Search by species, location, or notes...',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecordForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Record'),
      ),
      body: _records.isEmpty
          ? EmptyStateView(
              icon: Icons.assignment_outlined,
              title: 'No plantation records yet',
              message:
                  'Log tree species, quantity, date, location, and growth details to track your impact.',
              actionLabel: 'Add Record',
              onAction: _openAddRecordForm,
            )
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _stageFilter == null,
                          onSelected: (_) =>
                              setState(() => _stageFilter = null),
                        ),
                      ),
                      ...GrowthStage.values.map(
                        (stage) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(stage.label),
                            selected: _stageFilter == stage,
                            onSelected: (selected) => setState(
                              () => _stageFilter = selected ? stage : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No matching records',
                          message:
                              'Try another search term or clear your growth-stage filter.',
                          actionLabel: 'Clear filters',
                          onAction: _clearFilters,
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: MetricCard(
                                    label: 'Total Planted',
                                    value: '$_totalPlanted',
                                    subtitle: 'Saplings logged',
                                    icon: Icons.park_rounded,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: MetricCard(
                                    label: 'Records',
                                    value: '${_records.length}',
                                    subtitle: hasFilters
                                        ? '${filtered.length} matching'
                                        : 'Saved locally',
                                    icon: Icons.fact_check_rounded,
                                  ),
                                ),
                              ],
                            ),
                            if (hasFilters) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _clearFilters,
                                  child: const Text('Clear filters'),
                                ),
                              ),
                            ] else
                              const SizedBox(height: 16),
                            ...filtered.map((record) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${record.speciesName} (${record.quantity})',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    colors.secondaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                record.status.label,
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: colors
                                                      .onSecondaryContainer,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Edit record',
                                              onPressed: () =>
                                                  _openEditRecordForm(record),
                                              icon: Icon(
                                                Icons.edit_outlined,
                                                color: colors.primary,
                                                size: 20,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete record',
                                              onPressed: () =>
                                                  _deleteRecord(record),
                                              icon: Icon(
                                                Icons.delete_outline_rounded,
                                                color: colors.error,
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today_outlined,
                                              size: 14,
                                              color: colors.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              Formatters.shortDate(
                                                record.plantedDate,
                                              ),
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Icon(
                                              Icons.location_on_outlined,
                                              size: 14,
                                              color: colors.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                record.location,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (record.heightCm != null) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            'Height: ${record.heightCm!.toStringAsFixed(record.heightCm! % 1 == 0 ? 0 : 1)} cm',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                        if (record.notes.trim().isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            record.notes.trim(),
                                            style: textTheme.bodySmall?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

class _PlantationRecordFormSheet extends StatefulWidget {
  const _PlantationRecordFormSheet({this.existingRecord});

  final PlantationRecord? existingRecord;

  @override
  State<_PlantationRecordFormSheet> createState() =>
      _PlantationRecordFormSheetState();
}

class _PlantationRecordFormSheetState
    extends State<_PlantationRecordFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;
  late final TextEditingController _heightController;
  late final TextEditingController _notesController;

  late String _selectedSpecies;
  late DateTime _selectedDate;
  late GrowthStage _selectedStage;
  late GrowthStatus _selectedStatus;

  static final List<String> _speciesOptions = [
    ...treeCatalogueData.map((tree) => tree.commonName),
    'Other',
  ];

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRecord;
    _quantityController = TextEditingController(
      text: existing != null ? '${existing.quantity}' : '1',
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _heightController = TextEditingController(
      text: existing?.heightCm != null
          ? existing!.heightCm!.toStringAsFixed(
              existing.heightCm! % 1 == 0 ? 0 : 1,
            )
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedSpecies = existing != null &&
            _speciesOptions.contains(existing.speciesName)
        ? existing.speciesName
        : _speciesOptions.first;
    _selectedDate = existing?.plantedDate ?? DateTime.now();
    _selectedStage = existing?.growthStage ?? GrowthStage.sapling;
    _selectedStatus = existing?.status ?? GrowthStatus.newlyPlanted;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _locationController.dispose();
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final quantity = int.parse(_quantityController.text.trim());
    final heightRaw = _heightController.text.trim();
    final heightCm = heightRaw.isEmpty ? null : double.tryParse(heightRaw);

    final record = PlantationRecord(
      id: widget.existingRecord?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      speciesName: _selectedSpecies,
      quantity: quantity,
      plantedDate: _selectedDate,
      location: _locationController.text.trim(),
      growthStage: _selectedStage,
      status: _selectedStatus,
      heightCm: heightCm,
      notes: _notesController.text.trim(),
      lastUpdated: DateTime.now(),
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
                  _isEditing
                      ? 'Edit Plantation Record'
                      : 'New Plantation Record',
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date planted',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Text(Formatters.shortDate(_selectedDate)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g., East Community Park',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter a planting location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<GrowthStage>(
                  initialValue: _selectedStage,
                  decoration: const InputDecoration(
                    labelText: 'Growth stage',
                    prefixIcon: Icon(Icons.eco_outlined),
                  ),
                  items: GrowthStage.values
                      .map(
                        (stage) => DropdownMenuItem<GrowthStage>(
                          value: stage,
                          child: Text(stage.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStage = value);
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
                    labelText: 'Growth notes — optional',
                    hintText: 'Soil condition, watering schedule, observations',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_isEditing ? 'Update Record' : 'Save Record'),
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
