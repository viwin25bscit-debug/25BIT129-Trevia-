import 'package:material_ui/material_ui.dart';

import '../models/plantation_event.dart';
import '../services/local_storage_service.dart';
import '../widgets/empty_state_view.dart';

/// Displays upcoming, ongoing, and completed plantation events with
/// search, status filters, category filters, RSVP toggles, and details sheets.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _joinedEventIds;
  String _searchQuery = '';
  EventStatus? _statusFilter;
  EventCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _joinedEventIds =
        widget.storage?.loadJoinedEventIds() ?? <String>{'ev-1'};
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _countByStatus(EventStatus status) {
    return plantationEventsData
        .where((event) => event.status == status)
        .length;
  }

  List<PlantationEvent> get _filteredEvents {
    final query = _searchQuery.trim().toLowerCase();
    return plantationEventsData.where((event) {
      final matchesStatus =
          _statusFilter == null || event.status == _statusFilter;
      final matchesCategory =
          _categoryFilter == null || event.category == _categoryFilter;
      final matchesQuery = query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.organizer.toLowerCase().contains(query) ||
          event.category.label.toLowerCase().contains(query) ||
          event.status.label.toLowerCase().contains(query);
      return matchesStatus && matchesCategory && matchesQuery;
    }).toList();
  }

  bool get _hasFilters =>
      _searchQuery.isNotEmpty ||
      _statusFilter != null ||
      _categoryFilter != null;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
      _categoryFilter = null;
    });
  }

  int _volunteerCountFor(PlantationEvent event) {
    final isJoined = _joinedEventIds.contains(event.id);
    if (event.status == EventStatus.completed) {
      return event.volunteers;
    }
    if (event.id == 'ev-1') {
      return isJoined ? event.volunteers : event.volunteers - 1;
    }
    return event.volunteers + (isJoined ? 1 : 0);
  }

  void _toggleJoin(PlantationEvent event) {
    if (event.status == EventStatus.completed) {
      return;
    }
    final alreadyJoined = _joinedEventIds.contains(event.id);
    setState(() {
      if (alreadyJoined) {
        _joinedEventIds.remove(event.id);
      } else {
        _joinedEventIds.add(event.id);
      }
    });
    widget.storage?.saveJoinedEventIds(_joinedEventIds);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadyJoined
              ? 'Removed RSVP for ${event.title}'
              : 'Joined ${event.title}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showEventDetails(PlantationEvent event) {
    final isJoined = _joinedEventIds.contains(event.id);
    final volunteerCount = _volunteerCountFor(event);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _StatusBadge(status: event.status),
                  const SizedBox(width: 8),
                  _CategoryPill(category: event.category),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                event.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event.description,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              _DetailInfoRow(
                icon: Icons.calendar_today_outlined,
                label: '${event.dateLabel} • ${event.timeLabel}',
              ),
              const SizedBox(height: 8),
              _DetailInfoRow(
                icon: Icons.location_on_outlined,
                label: event.location,
              ),
              const SizedBox(height: 8),
              _DetailInfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Organizer: ${event.organizer}',
              ),
              const SizedBox(height: 8),
              _DetailInfoRow(
                icon: Icons.groups_outlined,
                label: event.status == EventStatus.completed
                    ? '$volunteerCount volunteers participated'
                    : '$volunteerCount / ${event.targetVolunteers} volunteers joined',
              ),
              if (event.targetTrees > 0) ...[
                const SizedBox(height: 8),
                _DetailInfoRow(
                  icon: Icons.park_outlined,
                  label: event.status == EventStatus.completed
                      ? '${event.treesPlanted} trees planted (Goal: ${event.targetTrees})'
                      : event.status == EventStatus.ongoing
                          ? '${event.treesPlanted} / ${event.targetTrees} trees completed'
                          : 'Target: ${event.targetTrees} trees',
                ),
              ],
              if (event.checklist.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'What to Bring',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ...event.checklist.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(item, style: textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (event.status != EventStatus.completed) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: isJoined
                      ? OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _toggleJoin(event);
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Going — Tap to Leave'),
                        )
                      : FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _toggleJoin(event);
                          },
                          icon: const Icon(Icons.event_available_rounded),
                          label: Text(
                            event.status == EventStatus.ongoing
                                ? 'Join Live Event'
                                : 'Join Event',
                          ),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final events = _filteredEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plantation Events'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search events, locations, or organizers...',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: EventStatus.values.map((status) {
                final isSelected = _statusFilter == status;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: status == EventStatus.completed ? 0 : 8,
                    ),
                    child: _StatusSummaryTile(
                      label: status.label,
                      count: _countByStatus(status),
                      selected: isSelected,
                      onTap: () => setState(
                        () => _statusFilter = isSelected ? null : status,
                      ),
                    ),
                  ),
                );
              }).toList(),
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
                ...EventStatus.values.map(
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
                const VerticalDivider(width: 12, indent: 10, endIndent: 10),
                ...EventCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category.label),
                      selected: _categoryFilter == category,
                      onSelected: (selected) => setState(
                        () => _categoryFilter = selected ? category : null,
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
                  '${events.length} ${events.length == 1 ? 'event' : 'events'} shown',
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
          Expanded(
            child: events.isEmpty
                ? EmptyStateView(
                    icon: Icons.event_busy_rounded,
                    title: 'No matching events',
                    message:
                        'Try a different keyword or reset your status and category filters.',
                    actionLabel: 'Clear filters',
                    onAction: _clearFilters,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: events.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return _EventCard(
                        event: event,
                        volunteerCount: _volunteerCountFor(event),
                        isJoined: _joinedEventIds.contains(event.id),
                        onToggleJoin: () => _toggleJoin(event),
                        onTap: () => _showEventDetails(event),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummaryTile extends StatelessWidget {
  const _StatusSummaryTile({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color:
                      selected ? colors.onPrimaryContainer : colors.onSurface,
                ),
              ),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.volunteerCount,
    required this.isJoined,
    required this.onToggleJoin,
    required this.onTap,
  });

  final PlantationEvent event;
  final int volunteerCount;
  final bool isJoined;
  final VoidCallback onToggleJoin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCompleted = event.status == EventStatus.completed;
    final progressValue = isCompleted
        ? (event.targetTrees > 0
            ? (event.treesPlanted / event.targetTrees).clamp(0.0, 1.0)
            : 1.0)
        : (event.targetVolunteers > 0
            ? (volunteerCount / event.targetVolunteers).clamp(0.0, 1.0)
            : 0.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _StatusBadge(status: event.status),
                  const SizedBox(width: 8),
                  _CategoryPill(category: event.category),
                  const Spacer(),
                  Text(
                    event.dateLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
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
                      event.location,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    event.timeLabel,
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
                  value: progressValue,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainer,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isCompleted
                          ? '${event.treesPlanted} trees planted • $volunteerCount volunteers'
                          : '$volunteerCount / ${event.targetVolunteers} volunteers joined',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isCompleted)
                    Icon(
                      Icons.verified_rounded,
                      size: 20,
                      color: colors.primary,
                    )
                  else if (isJoined)
                    FilledButton.tonalIcon(
                      onPressed: onToggleJoin,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Going'),
                    )
                  else
                    OutlinedButton(
                      onPressed: onToggleJoin,
                      child: const Text('Join'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final EventStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (status) {
      EventStatus.upcoming => (
          colors.secondaryContainer,
          colors.onSecondaryContainer,
          Icons.schedule_rounded,
        ),
      EventStatus.ongoing => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          Icons.bolt_rounded,
        ),
      EventStatus.completed => (
          colors.surfaceContainer,
          colors.onSurfaceVariant,
          Icons.check_circle_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category});

  final EventCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
