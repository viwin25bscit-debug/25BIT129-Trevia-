import 'package:material_ui/material_ui.dart';

import '../models/event_registration.dart';
import '../models/plantation_event.dart';
import '../services/local_storage_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';

/// Displays upcoming, ongoing, and completed plantation events with
/// search, status/category filters, local create/edit/delete management,
/// and participant registration/withdrawal with duplicate prevention.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<PlantationEvent> _events;
  late List<EventRegistration> _registrations;
  String _searchQuery = '';
  EventStatus? _statusFilter;
  EventCategory? _categoryFilter;
  bool _registeredOnly = false;

  @override
  void initState() {
    super.initState();
    _events = widget.storage?.loadPlantationEvents() ??
        List<PlantationEvent>.from(plantationEventsData);
    _registrations = widget.storage?.loadEventRegistrations() ??
        defaultEventRegistrations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventRegistration> _registrationsFor(String eventId) {
    return _registrations.where((r) => r.eventId == eventId).toList();
  }

  bool _isRegistered(String eventId) => _registrationsFor(eventId).isNotEmpty;

  int get _registeredEventCount {
    final activeIds = _registrations.map((r) => r.eventId).toSet();
    return _events.where((event) => activeIds.contains(event.id)).length;
  }

  int _countByStatus(EventStatus status) {
    return _events.where((event) => event.status == status).length;
  }

  List<PlantationEvent> get _filteredEvents {
    final query = _searchQuery.trim().toLowerCase();
    return _events.where((event) {
      final matchesRegistered = !_registeredOnly || _isRegistered(event.id);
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
      return matchesRegistered &&
          matchesStatus &&
          matchesCategory &&
          matchesQuery;
    }).toList();
  }

  bool get _hasFilters =>
      _searchQuery.isNotEmpty ||
      _statusFilter != null ||
      _categoryFilter != null ||
      _registeredOnly;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = null;
      _categoryFilter = null;
      _registeredOnly = false;
    });
  }

  int _volunteerCountFor(PlantationEvent event) {
    if (event.status == EventStatus.completed) {
      return event.volunteers;
    }
    final localCount = _registrationsFor(event.id).length;
    final baseCount = event.id == 'ev-1'
        ? (event.volunteers > 0 ? event.volunteers - 1 : 0)
        : event.volunteers;
    return baseCount + localCount;
  }

  bool _isEventFull(PlantationEvent event) {
    if (event.status == EventStatus.completed) {
      return false;
    }
    return _volunteerCountFor(event) >= event.targetVolunteers;
  }

  Future<void> _persistRegistrations() async {
    await widget.storage?.saveEventRegistrations(_registrations);
    final joinedIds = _registrations.map((r) => r.eventId).toSet();
    await widget.storage?.saveJoinedEventIds(joinedIds);
  }

  Future<void> _openRegistrationForm(PlantationEvent event) async {
    if (event.status == EventStatus.completed) {
      return;
    }
    if (_isEventFull(event)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${event.title} has reached volunteer capacity'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final created = await showModalBottomSheet<EventRegistration>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EventRegistrationSheet(
        event: event,
        existingRegistrations: _registrations,
      ),
    );
    if (created == null) {
      return;
    }

    // Final duplicate safeguard before mutating state.
    if (EventRegistration.isDuplicate(
      existing: _registrations,
      eventId: event.id,
      contact: created.contact,
    )) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${created.contact} is already registered for ${event.title}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _registrations = [created, ..._registrations];
    });
    await _persistRegistrations();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Registered ${created.participantName} for ${event.title}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmWithdrawRegistration(
    PlantationEvent event,
    EventRegistration registration,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw registration?'),
        content: Text(
          'Withdraw ${registration.participantName} (${registration.contact}) from "${event.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    setState(() {
      _registrations =
          _registrations.where((r) => r.id != registration.id).toList();
    });
    await _persistRegistrations();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Withdrew ${registration.participantName} from ${event.title}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleRegisteredTap(PlantationEvent event) {
    final regs = _registrationsFor(event.id);
    if (regs.isEmpty) {
      _openRegistrationForm(event);
      return;
    }
    if (regs.length == 1) {
      _confirmWithdrawRegistration(event, regs.first);
      return;
    }
    _showEventDetails(event);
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
      _registrations =
          _registrations.where((r) => r.eventId != event.id).toList();
    });
    await widget.storage?.savePlantationEvents(_events);
    await _persistRegistrations();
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
    final eventRegistrations = _registrationsFor(event.id);
    final volunteerCount = _volunteerCountFor(event);
    final isFull = _isEventFull(event);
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
              if (event.status != EventStatus.completed) ...[
                const SizedBox(height: 18),
                Text(
                  'Registered Participants (${eventRegistrations.length})',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (eventRegistrations.isEmpty)
                  Text(
                    'No local registrations yet. Tap Register to join.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                else
                  ...eventRegistrations.map(
                    (reg) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: Icon(
                            Icons.person_rounded,
                            size: 18,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          reg.participantName,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${reg.role} • ${reg.contact}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _confirmWithdrawRegistration(event, reg);
                          },
                          child: Text(
                            'Withdraw',
                            style: TextStyle(color: colors.error),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: isFull
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            _openRegistrationForm(event);
                          },
                    icon: const Icon(Icons.how_to_reg_rounded),
                    label: Text(
                      isFull
                          ? 'Event Full'
                          : eventRegistrations.isEmpty
                              ? (event.status == EventStatus.ongoing
                                  ? 'Register for Live Event'
                                  : 'Register for Event')
                              : 'Register Participant',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ] else
                const SizedBox(height: 20),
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
    final registeredCount = _registeredEventCount;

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
                          selected: _statusFilter == null && !_registeredOnly,
                          onSelected: (_) => setState(() {
                            _statusFilter = null;
                            _registeredOnly = false;
                          }),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: const Icon(
                            Icons.how_to_reg_rounded,
                            size: 16,
                          ),
                          label: Text(
                            registeredCount > 0
                                ? 'My Events ($registeredCount)'
                                : 'My Events',
                          ),
                          selected: _registeredOnly,
                          onSelected: (selected) =>
                              setState(() => _registeredOnly = selected),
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
                          icon: _registeredOnly
                              ? Icons.how_to_reg_outlined
                              : Icons.event_busy_rounded,
                          title: _registeredOnly
                              ? 'No registered events'
                              : 'No matching events',
                          message: _registeredOnly
                              ? 'Register for an upcoming or ongoing event to see it here.'
                              : 'Try a different keyword or reset your status and category filters.',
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
                              isRegistered: _isRegistered(event.id),
                              isFull: _isEventFull(event),
                              onRegister: () => _openRegistrationForm(event),
                              onRegisteredTap: () =>
                                  _handleRegisteredTap(event),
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

class _EventRegistrationSheet extends StatefulWidget {
  const _EventRegistrationSheet({
    required this.event,
    required this.existingRegistrations,
  });

  final PlantationEvent event;
  final List<EventRegistration> existingRegistrations;

  @override
  State<_EventRegistrationSheet> createState() =>
      _EventRegistrationSheetState();
}

class _EventRegistrationSheetState extends State<_EventRegistrationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  String _selectedRole = eventVolunteerRoles.first;
  String? _duplicateError;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  bool _isValidContact(String raw) {
    final trimmed = raw.trim();
    if (trimmed.contains('@')) {
      final parts = trimmed.split('@');
      return parts.length == 2 &&
          parts.first.isNotEmpty &&
          parts.last.contains('.');
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 7;
  }

  void _submit() {
    setState(() => _duplicateError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final contact = _contactController.text.trim();
    if (EventRegistration.isDuplicate(
      existing: widget.existingRegistrations,
      eventId: widget.event.id,
      contact: contact,
    )) {
      setState(() {
        _duplicateError =
            'Already registered with this email or phone for ${widget.event.title}.';
      });
      return;
    }

    final registration = EventRegistration(
      id: 'reg-${DateTime.now().microsecondsSinceEpoch}',
      eventId: widget.event.id,
      participantName: _nameController.text.trim(),
      contact: contact,
      role: _selectedRole,
      registeredAt: DateTime.now(),
    );
    Navigator.of(context).pop(registration);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
                  'Register for Event',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.event.title} • ${widget.event.dateLabel}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Participant name',
                    hintText: 'e.g., Divya Menon',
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
                  controller: _contactController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_duplicateError != null) {
                      setState(() => _duplicateError = null);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Email or phone',
                    hintText: 'e.g., name@example.com or 9876543210',
                    prefixIcon: Icon(Icons.contact_mail_outlined),
                  ),
                  validator: (value) {
                    final raw = (value ?? '').trim();
                    if (raw.isEmpty) {
                      return 'Please enter an email or phone number';
                    }
                    if (!_isValidContact(raw)) {
                      return 'Enter a valid email or phone number';
                    }
                    if (EventRegistration.isDuplicate(
                      existing: widget.existingRegistrations,
                      eventId: widget.event.id,
                      contact: raw,
                    )) {
                      return 'Already registered with this email or phone';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRole,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Volunteer role',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  items: eventVolunteerRoles
                      .map(
                        (role) => DropdownMenuItem<String>(
                          value: role,
                          child: Text(role),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedRole = value);
                    }
                  },
                ),
                if (_duplicateError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _duplicateError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.how_to_reg_rounded),
                    label: const Text('Confirm Registration'),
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
    required this.isRegistered,
    required this.isFull,
    required this.onRegister,
    required this.onRegisteredTap,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  final PlantationEvent event;
  final int volunteerCount;
  final bool isRegistered;
  final bool isFull;
  final VoidCallback onRegister;
  final VoidCallback onRegisteredTap;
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
                  else if (isRegistered)
                    FilledButton.tonalIcon(
                      onPressed: onRegisteredTap,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Registered'),
                    )
                  else if (isFull)
                    const OutlinedButton(
                      onPressed: null,
                      child: Text('Full'),
                    )
                  else
                    OutlinedButton(
                      onPressed: onRegister,
                      child: const Text('Register'),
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
