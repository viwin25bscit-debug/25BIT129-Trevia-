import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../services/export_backup_service.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/app_state_views.dart';
import '../widgets/metric_card.dart';

/// UI for exporting plantation records as CSV/PDF and creating, validating,
/// and restoring safe local JSON backups.
class ExportBackupScreen extends StatefulWidget {
  const ExportBackupScreen({
    super.key,
    this.storage,
    this.onDataRestored,
  });

  final LocalStorageService? storage;
  final VoidCallback? onDataRestored;

  @override
  State<ExportBackupScreen> createState() => _ExportBackupScreenState();
}

class _ExportBackupScreenState extends State<ExportBackupScreen> {
  String? _lastBackupJson;
  BackupSummary? _lastBackupSummary;
  PdfExportResult? _lastPdfResult;
  String? _lastCsvPreview;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadSavedSnapshot();
  }

  void _loadSavedSnapshot() {
    final saved = widget.storage?.loadLastBackupSnapshot();
    if (saved == null || saved.isEmpty) {
      return;
    }
    final validation = ExportBackupService.validateBackupJson(saved);
    if (validation.isValid) {
      _lastBackupJson = saved;
      _lastBackupSummary = validation.summary;
    }
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _copyText(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    _showSnack('$label copied to clipboard');
  }

  void _generateCsvExport() {
    final records = widget.storage?.loadPlantationRecords() ?? const [];
    final csv = ExportBackupService.generatePlantationRecordsCsv(records);
    setState(() => _lastCsvPreview = csv);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CSV Export Ready',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${records.length} ${records.length == 1 ? 'record' : 'records'} formatted as RFC-4180 CSV',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    csv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _copyText(csv, 'CSV export');
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy CSV'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _generatePdfExport() {
    final storage = widget.storage;
    final records = storage?.loadPlantationRecords() ?? const [];
    final profile = storage?.loadUserProfile();
    final result = ExportBackupService.generatePlantationReportPdf(
      records: records,
      profile: profile ?? const UserProfile(),
    );
    setState(() => _lastPdfResult = result);
    _showSnack(
      'Generated ${result.fileName} (${result.formattedSize}, ${result.pageCount} ${result.pageCount == 1 ? 'page' : 'pages'})',
    );
  }

  Future<void> _createLocalBackup() async {
    final storage = widget.storage;
    if (storage == null) {
      _showSnack('Local storage unavailable');
      return;
    }
    setState(() => _isBusy = true);
    try {
      final json = ExportBackupService.createBackupJson(storage);
      await storage.saveLastBackupSnapshot(json);
      final validation = ExportBackupService.validateBackupJson(json);
      if (!mounted) {
        return;
      }
      setState(() {
        _lastBackupJson = json;
        _lastBackupSummary = validation.summary;
      });
      _showSnack('Local backup snapshot saved securely');
    } catch (_) {
      _showSnack('Could not create backup snapshot. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _restoreSnapshot(String json, {required String sourceLabel}) async {
    final storage = widget.storage;
    if (storage == null) {
      _showSnack('Local storage unavailable');
      return;
    }
    final validation = ExportBackupService.validateBackupJson(json);
    if (!validation.isValid || validation.summary == null) {
      _showSnack(validation.errorMessage ?? 'Invalid backup data');
      return;
    }

    final summary = validation.summary!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Restore'),
        content: Text(
          'Restore backup from $sourceLabel (${Formatters.shortDate(summary.exportedAt)})?\n\n'
          '• Plantation records: ${summary.recordsCount}\n'
          '• Favourite trees: ${summary.favouritesCount}\n'
          '• Planned species: ${summary.plannedSpeciesCount}\n'
          '• Events: ${summary.eventsCount}\n'
          '• Registrations: ${summary.registrationsCount}\n'
          '• Community posts: ${summary.postsCount}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final result =
        await ExportBackupService.restoreFromBackupJson(storage, json);
    if (!result.isValid) {
      _showSnack(result.errorMessage ?? 'Restore failed');
      return;
    }
    widget.onDataRestored?.call();
    setState(_loadSavedSnapshot);
    _showSnack('Backup restored successfully');
  }

  Future<void> _openPasteRestoreSheet() async {
    final pasted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PasteBackupSheet(),
    );
    if (pasted != null && pasted.trim().isNotEmpty) {
      await _restoreSnapshot(pasted, sourceLabel: 'pasted JSON');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final records = widget.storage?.loadPlantationRecords() ?? const [];
    final events = widget.storage?.loadPlantationEvents() ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Backup')),
      body: _isBusy
          ? const AppLoadingView(message: 'Saving local backup snapshot...')
          : ResponsiveBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Records Ready',
                  value: '${records.length}',
                  subtitle: 'CSV & PDF export',
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Events Included',
                  value: '${events.length}',
                  subtitle: 'In local backup',
                  icon: Icons.event_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionHeader(
            title: 'Export Plantation Data',
            subtitle: 'Generate portable CSV and PDF reports offline',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.table_chart_outlined,
                      color: colors.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Export as CSV',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    _lastCsvPreview == null
                        ? 'Spreadsheet-ready RFC-4180 format'
                        : 'Last generated for ${records.length} records',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: _generateCsvExport,
                    child: const Text('Export'),
                  ),
                ),
                const Divider(indent: 68, endIndent: 16),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      Icons.picture_as_pdf_outlined,
                      color: colors.onSecondaryContainer,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Export as PDF Report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    _lastPdfResult == null
                        ? 'Formatted PDF 1.4 summary report'
                        : '${_lastPdfResult!.fileName} • ${_lastPdfResult!.formattedSize}',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: _generatePdfExport,
                    child: const Text('Generate'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(
            title: 'Safe Local Backup',
            subtitle: 'Validated JSON snapshots stored privately on device',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_lastBackupSummary == null)
                    Text(
                      'No local backup snapshot created yet.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: colors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Last backup: ${Formatters.shortDate(_lastBackupSummary!.exportedAt)}',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_lastBackupSummary!.recordsCount} records • '
                      '${_lastBackupSummary!.eventsCount} events • '
                      '${_lastBackupSummary!.favouritesCount} favourites • '
                      '${_lastBackupSummary!.postsCount} posts',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _createLocalBackup,
                      icon: const Icon(Icons.backup_outlined),
                      label: const Text('Create Backup Snapshot'),
                    ),
                  ),
                  if (_lastBackupJson != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _copyText(_lastBackupJson!, 'Backup JSON'),
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('Copy JSON'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () => _restoreSnapshot(
                              _lastBackupJson!,
                              sourceLabel: 'saved snapshot',
                            ),
                            icon: const Icon(Icons.restore_rounded, size: 18),
                            label: const Text('Restore Snapshot'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: const Text(
                'Restore from Backup JSON',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Validates schema before replacing any local data',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _openPasteRestoreSheet,
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PasteBackupSheet extends StatefulWidget {
  const _PasteBackupSheet();

  @override
  State<_PasteBackupSheet> createState() => _PasteBackupSheetState();
}

class _PasteBackupSheetState extends State<_PasteBackupSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validateAndSubmit() {
    final raw = _controller.text;
    final validation = ExportBackupService.validateBackupJson(raw);
    if (!validation.isValid) {
      setState(() => _error = validation.errorMessage);
      return;
    }
    Navigator.of(context).pop(raw);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Restore from Backup JSON',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Paste a TREVIA backup JSON payload below. It will be validated before anything is modified.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 6,
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                hintText: '{ "schemaVersion": 1, "app": "TREVIA", ... }',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _validateAndSubmit,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Validate & Restore'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
