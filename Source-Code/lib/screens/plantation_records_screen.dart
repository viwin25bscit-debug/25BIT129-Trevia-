import 'package:material_ui/material_ui.dart';

import '../models/plantation_record.dart';
import '../models/tree_species.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';

/// Offline-first screen for logging and viewing plantation records.
class PlantationRecordsScreen extends StatefulWidget {
  const PlantationRecordsScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<PlantationRecordsScreen> createState() =>
      _PlantationRecordsScreenState();
}

class _PlantationRecordsScreenState extends State<PlantationRecordsScreen> {
  late List<PlantationRecord> _records;

  @override
  void initState() {
    super.initState();
    _records = List<PlantationRecord>.from(
      widget.storage?.loadPlantationRecords() ?? const [],
    );
  }

  int get _totalPlanted =>
      _records.fold<int>(0, (sum, record) => sum + record.quantity);

  Future<void> _saveRecord(PlantationRecord record) async {
    setState(() {
      _records = [record, ..._records];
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Plantation Records')),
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
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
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
                        subtitle: 'Saved locally',
                        icon: Icons.fact_check_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._records.map((record) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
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
                                    color: colors.secondaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    record.growthStage.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.onSecondaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete record',
                                  onPressed: () => _deleteRecord(record),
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
                                  Formatters.shortDate(record.plantedDate),
                                  style: textTheme.bodySmall?.copyWith(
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
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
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
    );
  }
}

class _PlantationRecordFormSheet extends StatefulWidget {
  const _PlantationRecordFormSheet();

  @override
  State<_PlantationRecordFormSheet> createState() =>
      _PlantationRecordFormSheetState();
}

class _PlantationRecordFormSheetState
    extends State<_PlantationRecordFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _locationController = TextEditingController();
  final _heightController = TextEditingController();
  final _notesController = TextEditingController();

  late String _selectedSpecies;
  DateTime _selectedDate = DateTime.now();
  GrowthStage _selectedStage = GrowthStage.sapling;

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
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      speciesName: _selectedSpecies,
      quantity: quantity,
      plantedDate: _selectedDate,
      location: _locationController.text.trim(),
      growthStage: _selectedStage,
      heightCm: heightCm,
      notes: _notesController.text.trim(),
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
                  'New Plantation Record',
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
                    label: const Text('Save Record'),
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
