import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_views.dart';
import 'export_backup_screen.dart';

/// Settings and About screen covering theme, notifications, language,
/// privacy controls, and TREVIA app information.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.storage,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final LocalStorageService? storage;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<String> _supportedLanguages = [
    'English',
    'தமிழ் (Tamil)',
    'हिन्दी (Hindi)',
    'മലയാളം (Malayalam)',
  ];

  late ThemeMode _themeMode;
  late bool _notificationsEnabled;
  late bool _eventReminders;
  late bool _wateringReminders;
  late String _language;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.themeMode;
    _notificationsEnabled =
        widget.storage?.loadNotificationsEnabled() ?? true;
    _eventReminders = widget.storage?.loadEventReminders() ?? true;
    _wateringReminders = widget.storage?.loadWateringReminders() ?? true;
    _language = widget.storage?.loadAppLanguage() ?? 'English';
  }

  void _updateThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.onThemeModeChanged(mode);
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    setState(() => _notificationsEnabled = enabled);
    await widget.storage?.saveNotificationsEnabled(enabled);
  }

  Future<void> _setEventReminders(bool enabled) async {
    setState(() => _eventReminders = enabled);
    await widget.storage?.saveEventReminders(enabled);
  }

  Future<void> _setWateringReminders(bool enabled) async {
    setState(() => _wateringReminders = enabled);
    await widget.storage?.saveWateringReminders(enabled);
  }

  Future<void> _selectLanguage() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Language'),
        children: _supportedLanguages
            .map(
              (lang) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(lang),
                child: Row(
                  children: [
                    Icon(
                      lang == _language
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 20,
                      color: lang == _language
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Text(lang),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (chosen == null || chosen == _language) {
      return;
    }
    setState(() => _language = chosen);
    await widget.storage?.saveAppLanguage(chosen);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language preference saved: $chosen'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'TREVIA is an offline-first application.\n\n'
          '• All plantation records, events, registrations, favourites, community posts, and profile details are stored locally on your device.\n'
          '• No personal data is uploaded to external servers or shared with third parties.\n'
          '• You can clear your saved local data at any time from Privacy & Data.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmResetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset local app data?'),
        content: const Text(
          'This removes saved plantation records, favourites, planting plans, custom events, and profile edits from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await widget.storage?.resetLocalData();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Local app data has been reset'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & About')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const _SettingsSectionHeader(
            title: 'Appearance',
            subtitle: 'Choose your preferred Material 3 theme',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Mode',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 18),
                          label: Text('System'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                          label: Text('Light'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {_themeMode},
                      onSelectionChanged: (selection) =>
                          _updateThemeMode(selection.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionHeader(
            title: 'Notifications',
            subtitle: 'Local reminder preferences',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text(
                    'Enable notifications',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Allow local alerts and reminders'),
                  value: _notificationsEnabled,
                  onChanged: _setNotificationsEnabled,
                ),
                const Divider(indent: 56, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.event_outlined),
                  title: const Text('Event reminders'),
                  subtitle: const Text('Upcoming plantation drives & RSVPs'),
                  value: _notificationsEnabled && _eventReminders,
                  onChanged: _notificationsEnabled ? _setEventReminders : null,
                ),
                const Divider(indent: 56, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.water_drop_outlined),
                  title: const Text('Watering & care reminders'),
                  subtitle: const Text('Check-ins for newly planted saplings'),
                  value: _notificationsEnabled && _wateringReminders,
                  onChanged:
                      _notificationsEnabled ? _setWateringReminders : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionHeader(
            title: 'Language',
            subtitle: 'Display language preference',
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text(
                'App Language',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(_language),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _selectLanguage,
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionHeader(
            title: 'Privacy & Data',
            subtitle: 'Offline-first local storage controls',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text(
                    'Privacy Policy',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'All data stays privately on your device',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _showPrivacyDialog,
                ),
                const Divider(indent: 56, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.import_export_rounded),
                  title: const Text(
                    'Export & Backup',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'CSV/PDF reports & safe local backup/restore',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExportBackupScreen(
                        storage: widget.storage,
                        onDataRestored: () {
                          final nextTheme = widget.storage?.loadThemeMode();
                          if (nextTheme != null) {
                            _updateThemeMode(nextTheme);
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const Divider(indent: 56, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: colors.error,
                  ),
                  title: Text(
                    'Reset local data',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.error,
                    ),
                  ),
                  subtitle: const Text('Clear saved records & custom changes'),
                  onTap: _confirmResetData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionHeader(
            title: 'About TREVIA',
            subtitle: 'Application information',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.forestGreen,
                  AppTheme.deepLeafGreen,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TREVIA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Community Tree Planting & Growth Tracker',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                const _AboutRow(
                  label: 'App Name',
                  value: AppConstants.appTitle,
                ),
                const Divider(indent: 16, endIndent: 16),
                const _AboutRow(
                  label: 'Version',
                  value: AppConstants.appVersion,
                ),
                const Divider(indent: 16, endIndent: 16),
                const _AboutRow(
                  label: 'Platform',
                  value: 'Android & Web (Flutter)',
                ),
                const Divider(indent: 16, endIndent: 16),
                const _AboutRow(
                  label: 'Storage Mode',
                  value: 'Offline-first local',
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  title: const Text(
                    'Open-source licenses',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: AppConstants.appTitle,
                    applicationVersion: AppConstants.appVersion,
                  ),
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

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({
    required this.title,
    required this.subtitle,
  });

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

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
