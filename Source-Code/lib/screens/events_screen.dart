import 'package:material_ui/material_ui.dart';

import '../models/plantation_event.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';

/// Displays upcoming, ongoing, and completed plantation events with
/// search, status/category filters, RSVP toggles, and full create/edit/delete
/// event management persisted locally.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<PlantationEvent> _events;
  late Set<String> _joinedEventIds;
  String _searchQuery = '';
  EventStatus? _statusFilter;
  EventCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _events = widget.storage?.loadPlantationEvents() ??
        List<PlantationEvent>.from(plantationEventsData);
    _joinedEventIds =
        widget.storage?.loadJoinedEventIds() ?? <String>{'ev-1'};
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _countByStatus(EventStatus status) {
    return _events.where((event) => event.status == status).length;
  }

  List<PlantationEvent> get _filteredEvents {
    final query = _searchQuery.trim().toLowerCase();
    return _events.where((event) {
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

  Future<void> _openAddEventForm() async {
    final created = await showModalBottomSheet<PlantationEvent>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PlantationEventFormSheet(),
    );
    if (created == null) {
      return;
    }
    setState(() {
      _events = [created, ..._events];
    });
    await widget.storage?.savePlantationEvents(_events);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Created ${created.title}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openEditEventForm(PlantationEvent existing) async {
    final updated = await showModalBottomSheet<PlantationEvent>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PlantationEventFormSheet(existingEvent: existing),
    );
    if (updated == null) {
      return;
    }
    setState(() {
      _events = _events
          .map((event) => event.id == updated.id ? updated : event)
          .toList();
    });
    await widget.storage?.savePlantationEvents(_events);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated ${updated.title}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deleteEvent(PlantationEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete plantation event?'),
        content: Text(
          'Remove "${event.title}" from your events list?',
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
      _events = _events.where((e) => e.id != event.id).toList();
      _joinedEventIds.remove(event.id);
    });
    await widget.storage?.savePlantationEvents(_events);
    await widget.storage?.saveJoinedEventIds(_joinedEventIds);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${event.title}'),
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
              if (event.description.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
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
              const SizedBox(height: 20),
              if (event.status != EventStatus.completed) ...[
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
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _openEditEventForm(event);
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _deleteEvent(event);
                      },
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.error,
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                  ),
                ],
              ),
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: 'Add Event',
              onPressed: _openAddEventForm,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
        bottom: _events.isEmpty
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
      body: _events.isEmpty
          ? EmptyStateView(
              icon: Icons.event_note_outlined,
              title: 'No plantation events yet',
              message:
                  'Create your first upcoming, ongoing, or completed community event.',
              actionLabel: 'Add Event',
              onAction: _openAddEventForm,
            )
          : Column(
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
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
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
                      const VerticalDivider(
                        width: 12,
                        indent: 10,
                        endIndent: 10,
                      ),
                      ...EventCategory.values.map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(category.label),
                            selected: _categoryFilter == category,
                            onSelected: (selected) => setState(
                              () => _categoryFilter =
                                  selected ? category : null,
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
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final event = events[index];
                            return _EventCard(
                              event: event,
                              volunteerCount: _volunteerCountFor(event),
                              isJoined: _joinedEventIds.contains(event.id),
                              onToggleJoin: () => _toggleJoin(event),
                              onEdit: () => _openEditEventForm(event),
                              onDelete: () => _deleteEvent(event),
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

class _PlantationEventFormSheet extends StatefulWidget {
  const _PlantationEventFormSheet({this.existingEvent});

  final PlantationEvent? existingEvent;

  @override
  State<_PlantationEventFormSheet> createState() =>
      _PlantationEventFormSheetState();
}

class _PlantationEventFormSheetState extends State<_PlantationEventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _locationController;
  late final TextEditingController _organizerController;
  late final TextEditingController _targetVolunteersController;
  late final TextEditingController _targetTreesController;
  late final TextEditingController _treesPlantedController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _checklistController;

  late EventStatus _selectedStatus;
  late EventCategory _selectedCategory;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _dateController = TextEditingController(text: existing?.dateLabel ?? '');
    _timeController = TextEditingController(text: existing?.timeLabel ?? '');
    _locationController = TextEditingController(text: existing?.location ?? '');
    _organizerController =
        TextEditingController(text: existing?.organizer ?? '');
    _targetVolunteersController = TextEditingController(
      text: existing != null ? '${existing.targetVolunteers}' : '20',
    );
    _targetTreesController = TextEditingController(
      text: existing != null ? '${existing.targetTrees}' : '50',
    );
    _treesPlantedController = TextEditingController(
      text: existing != null ? '${existing.treesPlanted}' : '0',
    );
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _checklistController = TextEditingController(
      text: existing?.checklist.join('\n') ?? '',
    );
    _selectedStatus = existing?.status ?? EventStatus.upcoming;
    _selectedCategory = existing?.category ?? EventCategory.planting;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    _organizerController.dispose();
    _targetVolunteersController.dispose();
    _targetTreesController.dispose();
    _treesPlantedController.dispose();
    _descriptionController.dispose();
    _checklistController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      _dateController.text = Formatters.shortDate(picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final checklist = _checklistController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final existing = widget.existingEvent;
    final event = PlantationEvent(
      id: existing?.id ?? 'ev-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      dateLabel: _dateController.text.trim(),
      timeLabel: _timeController.text.trim(),
      location: _locationController.text.trim(),
      organizer: _organizerController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _selectedStatus,
      category: _selectedCategory,
      volunteers: existing?.volunteers ?? 0,
      targetVolunteers: int.parse(_targetVolunteersController.text.trim()),
      targetTrees: int.parse(_targetTreesController.text.trim()),
      treesPlanted: int.tryParse(_treesPlantedController.text.trim()) ?? 0,
      checklist: checklist,
    );
    Navigator.of(context).pop(event);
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
                  _isEditing ? 'Edit Event' : 'Create Event',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Event title',
                    hintText: 'e.g., West Meadow Planting',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter an event title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<EventStatus>(
                        initialValue: _selectedStatus,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: EventStatus.values
                            .map(
                              (status) => DropdownMenuItem<EventStatus>(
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<EventCategory>(
                        initialValue: _selectedCategory,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: EventCategory.values
                            .map(
                              (category) => DropdownMenuItem<EventCategory>(
                                value: category,
                                child: Text(category.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCategory = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateController,
                        decoration: InputDecoration(
                          labelText: 'Date',
                          hintText: 'Sat, 16 Jan',
                          suffixIcon: IconButton(
                            tooltip: 'Pick date',
                            onPressed: _pickDate,
                            icon: const Icon(Icons.calendar_today_outlined),
                          ),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return 'Enter date';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeController,
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          hintText: '7:00 AM – 10:00 AM',
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return 'Enter time';
                          }
                          return null;
                        },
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
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _organizerController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Organizer',
                    hintText: 'e.g., Ananya Nair',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Please enter an organizer name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _targetVolunteersController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Target volunteers',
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
                      child: TextFormField(
                        controller: _targetTreesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Target trees',
                        ),
                        validator: (value) {
                          final parsed = int.tryParse((value ?? '').trim());
                          if (parsed == null || parsed < 0) {
                            return 'Enter >= 0';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _treesPlantedController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Trees planted so far',
                    prefixIcon: Icon(Icons.park_outlined),
                  ),
                  validator: (value) {
                    final parsed = int.tryParse((value ?? '').trim());
                    if (parsed == null || parsed < 0) {
                      return 'Enter >= 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description — optional',
                    hintText: 'Share the goal and plan for this drive',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _checklistController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'What to bring (one per line) — optional',
                    hintText: 'Water bottle\nSun cap\nGloves',
                    prefixIcon: Icon(Icons.checklist_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_isEditing ? 'Update Event' : 'Create Event'),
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
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  final PlantationEvent event;
  final int volunteerCount;
  final bool isJoined;
  final VoidCallback onToggleJoin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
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
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit event',
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: colors.primary,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete event',
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                      size: 20,
                    ),
                  ),
                ],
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
