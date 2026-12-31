import 'package:material_ui/material_ui.dart';

import '../models/plantation_record.dart';
import '../models/user_profile.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_views.dart';
import '../widgets/metric_card.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

/// Editable TREVIA user profile showing live planting totals, event/community
/// participation, and unlocked achievements derived from saved data.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.storage,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final LocalStorageService? storage;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.storage?.loadUserProfile() ?? const UserProfile();
  }

  Future<void> _openEditProfileSheet() async {
    final updated = await showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(profile: _profile),
    );
    if (updated == null) {
      return;
    }
    setState(() => _profile = updated);
    await widget.storage?.saveUserProfile(updated);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openStatistics() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatisticsScreen(storage: widget.storage),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          storage: widget.storage,
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged ?? (_) {},
        ),
      ),
    );
  }

  List<ProfileAchievement> _buildAchievements({
    required int totalPlanted,
    required int uniqueSpecies,
    required int healthyTrees,
    required int registeredEvents,
    required int favouritesCount,
    required int postsCount,
  }) {
    return [
      ProfileAchievement(
        id: 'first-sapling',
        title: 'First Sapling',
        description: 'Log your first planted tree in TREVIA.',
        isUnlocked: totalPlanted >= 1,
        progressLabel: '${totalPlanted.clamp(0, 1)} / 1',
      ),
      ProfileAchievement(
        id: 'green-guardian',
        title: 'Green Guardian',
        description: 'Plant 10 or more trees in total.',
        isUnlocked: totalPlanted >= 10,
        progressLabel: '${totalPlanted.clamp(0, 10)} / 10',
      ),
      ProfileAchievement(
        id: 'species-explorer',
        title: 'Species Explorer',
        description: 'Log 3 different tree species.',
        isUnlocked: uniqueSpecies >= 3,
        progressLabel: '${uniqueSpecies.clamp(0, 3)} / 3',
      ),
      ProfileAchievement(
        id: 'event-volunteer',
        title: 'Event Volunteer',
        description: 'Register for at least 1 plantation event.',
        isUnlocked: registeredEvents >= 1,
        progressLabel: '${registeredEvents.clamp(0, 1)} / 1',
      ),
      ProfileAchievement(
        id: 'tree-caretaker',
        title: 'Tree Caretaker',
        description: 'Track at least 1 tree as Healthy.',
        isUnlocked: healthyTrees >= 1,
        progressLabel: '${healthyTrees.clamp(0, 1)} / 1',
      ),
      ProfileAchievement(
        id: 'community-voice',
        title: 'Community Voice',
        description: 'Save a favourite tree or share a feed update.',
        isUnlocked: favouritesCount >= 1 || postsCount >= 1,
        progressLabel: '${(favouritesCount + postsCount).clamp(0, 1)} / 1',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final storage = widget.storage;

    final records = storage?.loadPlantationRecords() ?? const [];
    final quantities = storage?.loadPlantingQuantities() ?? const {};
    final favourites = storage?.loadFavouriteTreeIds() ?? const {};
    final registrations = storage?.loadEventRegistrations() ?? const [];
    final posts = storage?.loadCommunityPosts() ?? const [];
    final events = storage?.loadPlantationEvents() ?? const [];

    final totalPlanted =
        records.fold<int>(0, (sum, record) => sum + record.quantity);
    final uniqueSpecies = records.map((r) => r.speciesName).toSet().length;
    final healthyTrees = records
        .where((r) => r.status == GrowthStatus.healthy)
        .fold<int>(0, (sum, r) => sum + r.quantity);
    final plannedSaplings =
        quantities.values.fold<int>(0, (sum, qty) => sum + qty);
    final registeredEventIds = registrations.map((r) => r.eventId).toSet();
    final registeredEventTitles = events
        .where((e) => registeredEventIds.contains(e.id))
        .map((e) => e.title)
        .toList();

    final achievements = _buildAchievements(
      totalPlanted: totalPlanted,
      uniqueSpecies: uniqueSpecies,
      healthyTrees: healthyTrees,
      registeredEvents: registeredEventIds.length,
      favouritesCount: favourites.length,
      postsCount: posts.length,
    );
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Statistics & Charts',
            onPressed: _openStatistics,
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          IconButton(
            tooltip: 'Edit profile',
            onPressed: _openEditProfileSheet,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Settings & About',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.forestGreen,
                  AppTheme.deepLeafGreen,
                  AppTheme.leafGreen,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      child: Text(
                        _profile.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _profile.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _profile.role,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_profile.location.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.white70,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _profile.location,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (_profile.bio.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    _profile.bio,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _openEditProfileSheet,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.forestGreen,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _ProfileSectionHeader(
            title: 'Planting Totals',
            subtitle: 'Live impact from your saved records',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Trees Planted',
                  value: '$totalPlanted',
                  subtitle: '$uniqueSpecies species',
                  icon: Icons.park_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Healthy Trees',
                  value: '$healthyTrees',
                  subtitle: 'Thriving status',
                  icon: Icons.verified_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Records Logged',
                  value: '${records.length}',
                  subtitle: 'Saved locally',
                  icon: Icons.assignment_turned_in_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Planned Saplings',
                  value: '$plannedSaplings',
                  subtitle: '${favourites.length} favourites',
                  icon: Icons.playlist_add_check_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _ProfileSectionHeader(
            title: 'Participation',
            subtitle: 'Your events, favourites, and community activity',
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.event_available_rounded,
                      color: colors.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Registered Events',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    registeredEventTitles.isEmpty
                        ? 'No active event registrations yet'
                        : registeredEventTitles.join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${registeredEventIds.length}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                ),
                const Divider(indent: 68, endIndent: 16),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      Icons.favorite_rounded,
                      color: colors.onSecondaryContainer,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Favourite Trees',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Saved for quick planting plans'),
                  trailing: Text(
                    '${favourites.length}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                ),
                const Divider(indent: 68, endIndent: 16),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.tertiaryContainer,
                    child: Icon(
                      Icons.forum_rounded,
                      color: colors.onTertiaryContainer,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Community Feed Posts',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Announcements & activities cached'),
                  trailing: Text(
                    '${posts.length}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _ProfileSectionHeader(
            title: 'Achievements',
            subtitle: '$unlockedCount of ${achievements.length} unlocked',
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: achievements.isEmpty
                  ? 0
                  : unlockedCount / achievements.length,
              minHeight: 8,
              backgroundColor: colors.surfaceContainer,
            ),
          ),
          const SizedBox(height: 12),
          ...achievements.map((achievement) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: achievement.isUnlocked
                    ? colors.primaryContainer.withValues(alpha: 0.55)
                    : colors.surfaceContainerLow,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: achievement.isUnlocked
                        ? colors.primary
                        : colors.surfaceContainer,
                    child: Icon(
                      achievement.isUnlocked
                          ? Icons.emoji_events_rounded
                          : Icons.lock_outline_rounded,
                      size: 20,
                      color: achievement.isUnlocked
                          ? colors.onPrimary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    achievement.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    achievement.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  trailing: Text(
                    achievement.isUnlocked
                        ? 'Unlocked'
                        : achievement.progressLabel,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: achievement.isUnlocked
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      ),
    );
  }
}

class _ProfileSectionHeader extends StatelessWidget {
  const _ProfileSectionHeader({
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

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _locationController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _roleController = TextEditingController(text: widget.profile.role);
    _locationController = TextEditingController(text: widget.profile.location);
    _bioController = TextEditingController(text: widget.profile.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      location: _locationController.text.trim(),
      bio: _bioController.text.trim(),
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
                  'Edit Profile',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Role / title',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter a role';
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
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Profile'),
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
