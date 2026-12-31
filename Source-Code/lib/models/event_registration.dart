/// Supported volunteer roles during event registration.
const List<String> eventVolunteerRoles = [
  'Volunteer',
  'Team Lead',
  'Sapling Carrier',
  'Watering Crew',
  'Photographer',
];

/// Offline model representing a participant's registration for an event.
class EventRegistration {
  const EventRegistration({
    required this.id,
    required this.eventId,
    required this.participantName,
    required this.contact,
    required this.role,
    required this.registeredAt,
  });

  final String id;
  final String eventId;
  final String participantName;
  final String contact;
  final String role;
  final DateTime registeredAt;

  String get normalizedContact => contact.trim().toLowerCase();

  Map<String, Object?> toJson() => {
        'id': id,
        'eventId': eventId,
        'participantName': participantName,
        'contact': contact,
        'role': role,
        'registeredAt': registeredAt.toIso8601String(),
      };

  factory EventRegistration.fromJson(Map<String, Object?> json) {
    return EventRegistration(
      id: (json['id'] as String?) ?? '',
      eventId: (json['eventId'] as String?) ?? '',
      participantName: (json['participantName'] as String?) ?? 'Volunteer',
      contact: (json['contact'] as String?) ?? '',
      role: (json['role'] as String?) ?? eventVolunteerRoles.first,
      registeredAt:
          DateTime.tryParse((json['registeredAt'] as String?) ?? '') ??
              DateTime.now(),
    );
  }

  /// Returns true if [contact] is already registered for [eventId].
  static bool isDuplicate({
    required List<EventRegistration> existing,
    required String eventId,
    required String contact,
  }) {
    final normalized = contact.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }
    return existing.any(
      (registration) =>
          registration.eventId == eventId &&
          registration.normalizedContact == normalized,
    );
  }
}

/// Default offline registration seeded on first launch for `ev-1`.
List<EventRegistration> defaultEventRegistrations() => [
      EventRegistration(
        id: 'reg-default-ev-1',
        eventId: 'ev-1',
        participantName: 'TREVIA Member',
        contact: 'member@trevia.app',
        role: 'Volunteer',
        registeredAt: DateTime(2026, 12, 30, 9, 0),
      ),
    ];
