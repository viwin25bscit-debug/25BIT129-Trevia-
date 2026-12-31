/// Lifecycle status for a TREVIA plantation event.
enum EventStatus {
  upcoming('Upcoming'),
  ongoing('Ongoing'),
  completed('Completed');

  const EventStatus(this.label);

  final String label;

  static EventStatus fromName(String? value) {
    return EventStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => EventStatus.upcoming,
    );
  }
}

/// Activity category for filtering plantation events.
enum EventCategory {
  planting('Planting'),
  maintenance('Maintenance'),
  workshop('Workshop'),
  survey('Survey');

  const EventCategory(this.label);

  final String label;

  static EventCategory fromName(String? value) {
    return EventCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => EventCategory.planting,
    );
  }
}

/// Offline model representing a community plantation event.
class PlantationEvent {
  const PlantationEvent({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    required this.organizer,
    required this.description,
    required this.status,
    required this.category,
    required this.volunteers,
    required this.targetVolunteers,
    required this.targetTrees,
    this.treesPlanted = 0,
    this.checklist = const [],
  });

  final String id;
  final String title;
  final String dateLabel;
  final String timeLabel;
  final String location;
  final String organizer;
  final String description;
  final EventStatus status;
  final EventCategory category;
  final int volunteers;
  final int targetVolunteers;
  final int targetTrees;
  final int treesPlanted;
  final List<String> checklist;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'dateLabel': dateLabel,
        'timeLabel': timeLabel,
        'location': location,
        'organizer': organizer,
        'description': description,
        'status': status.name,
        'category': category.name,
        'volunteers': volunteers,
        'targetVolunteers': targetVolunteers,
        'targetTrees': targetTrees,
        'treesPlanted': treesPlanted,
        'checklist': checklist,
      };

  factory PlantationEvent.fromJson(Map<String, Object?> json) {
    final rawChecklist = json['checklist'];
    final checklist = rawChecklist is List
        ? rawChecklist.whereType<String>().toList()
        : const <String>[];

    return PlantationEvent(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Untitled event',
      dateLabel: (json['dateLabel'] as String?) ?? '',
      timeLabel: (json['timeLabel'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      organizer: (json['organizer'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      status: EventStatus.fromName(json['status'] as String?),
      category: EventCategory.fromName(json['category'] as String?),
      volunteers: (json['volunteers'] as num?)?.toInt() ?? 0,
      targetVolunteers: (json['targetVolunteers'] as num?)?.toInt() ?? 1,
      targetTrees: (json['targetTrees'] as num?)?.toInt() ?? 0,
      treesPlanted: (json['treesPlanted'] as num?)?.toInt() ?? 0,
      checklist: checklist,
    );
  }
}

/// Built-in offline dataset of upcoming, ongoing, and completed events.
const List<PlantationEvent> plantationEventsData = [
  PlantationEvent(
    id: 'ev-1',
    title: 'East Park Sapling Drive',
    dateLabel: 'Sat, 2 Jan',
    timeLabel: '7:00 AM – 10:30 AM',
    location: 'East Community Park',
    organizer: 'Ananya Nair',
    description:
        'Weekend community drive to plant native neem, banyan, and amaltas saplings along the eastern jogging loop.',
    status: EventStatus.upcoming,
    category: EventCategory.planting,
    volunteers: 32,
    targetVolunteers: 50,
    targetTrees: 120,
    checklist: [
      'Reusable water bottle and sun cap',
      'Sturdy closed-toe shoes',
      'Gardening gloves (spares provided)',
    ],
  ),
  PlantationEvent(
    id: 'ev-2',
    title: 'Riverside Clean & Mulch',
    dateLabel: 'Sun, 10 Jan',
    timeLabel: '6:30 AM – 9:30 AM',
    location: 'Greenway Riverbank',
    organizer: 'Karthik Raj',
    description:
        'Clear invasive weeds, apply organic mulch around young saplings, and reinforce bamboo tree guards.',
    status: EventStatus.upcoming,
    category: EventCategory.maintenance,
    volunteers: 24,
    targetVolunteers: 35,
    targetTrees: 80,
    checklist: [
      'Breathable outdoor clothes',
      'Hand trowel if available',
      'Small towel and water bottle',
    ],
  ),
  PlantationEvent(
    id: 'ev-3',
    title: 'Rainwater & Soil Workshop',
    dateLabel: 'Wed, 14 Jan',
    timeLabel: '4:00 PM – 6:00 PM',
    location: 'Eco Hub Hall',
    organizer: 'Meera Iyer',
    description:
        'Hands-on session covering rooftop rainwater recharge pits, compost ratios, and dry-season sapling care.',
    status: EventStatus.upcoming,
    category: EventCategory.workshop,
    volunteers: 18,
    targetVolunteers: 30,
    targetTrees: 0,
    checklist: [
      'Notebook or phone for notes',
      'Optional soil sample from your yard',
    ],
  ),
  PlantationEvent(
    id: 'ev-4',
    title: 'North Campus Drip Setup',
    dateLabel: 'Today • Live',
    timeLabel: '8:00 AM – 5:00 PM',
    location: 'North Campus Zone',
    organizer: 'Rohan Das',
    description:
        'Installing gravity-fed drip watering lines for 65 recently planted mango and jamun saplings across the north lawn.',
    status: EventStatus.ongoing,
    category: EventCategory.maintenance,
    volunteers: 19,
    targetVolunteers: 25,
    targetTrees: 65,
    treesPlanted: 45,
    checklist: [
      'Check-in at Gate 2 volunteer desk',
      'Safety gloves provided on site',
    ],
  ),
  PlantationEvent(
    id: 'ev-5',
    title: 'Hillside Survival Survey',
    dateLabel: '30 Dec – 1 Jan',
    timeLabel: '6:30 AM – 11:00 AM',
    location: 'Cedar Ridge Trail',
    organizer: 'Meera Iyer',
    description:
        'Logging height, canopy health, and soil moisture readings across last monsoon plantation blocks.',
    status: EventStatus.ongoing,
    category: EventCategory.survey,
    volunteers: 14,
    targetVolunteers: 20,
    targetTrees: 150,
    treesPlanted: 112,
    checklist: [
      'Charged phone for TREVIA records',
      'Measuring tape and trail shoes',
    ],
  ),
  PlantationEvent(
    id: 'ev-6',
    title: 'Lakefront Canopy Drive',
    dateLabel: 'Sun, 20 Dec',
    timeLabel: '6:30 AM – 10:00 AM',
    location: 'Lakefront Trail',
    organizer: 'Ananya Nair',
    description:
        'Successfully planted shade and native species along the southern promenade with 98% first-week survival.',
    status: EventStatus.completed,
    category: EventCategory.planting,
    volunteers: 44,
    targetVolunteers: 40,
    targetTrees: 100,
    treesPlanted: 108,
  ),
  PlantationEvent(
    id: 'ev-7',
    title: 'School Courtyard Greening',
    dateLabel: 'Sat, 12 Dec',
    timeLabel: '7:30 AM – 11:00 AM',
    location: 'Oakwood Public School',
    organizer: 'Karthik Raj',
    description:
        'Partnered with students and parents to create a shaded fruit and flowering corner with labelled tree cards.',
    status: EventStatus.completed,
    category: EventCategory.planting,
    volunteers: 36,
    targetVolunteers: 30,
    targetTrees: 50,
    treesPlanted: 54,
  ),
];
