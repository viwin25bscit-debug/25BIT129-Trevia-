import 'package:material_ui/material_ui.dart';

/// Summary statistics shown on the TREVIA home dashboard.
class PlantingStats {
  const PlantingStats({
    required this.treesPlanted,
    required this.activeMembers,
    required this.upcomingEvents,
    required this.co2OffsetKg,
  });

  final int treesPlanted;
  final int activeMembers;
  final int upcomingEvents;
  final int co2OffsetKg;
}

/// Community tree-planting event entry.
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.location,
    required this.volunteers,
    required this.category,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String location;
  final int volunteers;
  final String category;
}

/// Featured community member entry.
class CommunityMember {
  const CommunityMember({
    required this.id,
    required this.name,
    required this.role,
    required this.treesPlanted,
    required this.initials,
  });

  final String id;
  final String name;
  final String role;
  final int treesPlanted;
  final String initials;
}

/// Recent community activity item.
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
}

/// Built-in sample data for TREVIA's offline-first dashboard.
abstract final class DashboardSampleData {
  static const stats = PlantingStats(
    treesPlanted: 1248,
    activeMembers: 86,
    upcomingEvents: 4,
    co2OffsetKg: 26208,
  );

  static const events = <CommunityEvent>[
    CommunityEvent(
      id: 'ev-1',
      title: 'East Park Sapling Drive',
      dateLabel: 'Sat, 2 Jan • 7:00 AM',
      location: 'East Community Park',
      volunteers: 32,
      category: 'Planting',
    ),
    CommunityEvent(
      id: 'ev-2',
      title: 'Riverside Clean & Mulch',
      dateLabel: 'Sun, 10 Jan • 6:30 AM',
      location: 'Greenway Riverbank',
      volunteers: 24,
      category: 'Maintenance',
    ),
    CommunityEvent(
      id: 'ev-3',
      title: 'Rainwater & Soil Workshop',
      dateLabel: 'Wed, 14 Jan • 4:00 PM',
      location: 'Eco Hub Hall',
      volunteers: 18,
      category: 'Workshop',
    ),
  ];

  static const members = <CommunityMember>[
    CommunityMember(
      id: 'm-1',
      name: 'Ananya Nair',
      role: 'Lead Coordinator',
      treesPlanted: 142,
      initials: 'AN',
    ),
    CommunityMember(
      id: 'm-2',
      name: 'Karthik Raj',
      role: 'Field Volunteer',
      treesPlanted: 118,
      initials: 'KR',
    ),
    CommunityMember(
      id: 'm-3',
      name: 'Meera Iyer',
      role: 'Soil Specialist',
      treesPlanted: 96,
      initials: 'MI',
    ),
    CommunityMember(
      id: 'm-4',
      name: 'Rohan Das',
      role: 'Water Planner',
      treesPlanted: 84,
      initials: 'RD',
    ),
  ];

  static const activities = <ActivityItem>[
    ActivityItem(
      id: 'act-1',
      title: '45 neem saplings planted',
      subtitle: 'North Campus Zone by 12 volunteers',
      timeAgo: '2h ago',
      icon: Icons.park_rounded,
    ),
    ActivityItem(
      id: 'act-2',
      title: 'New member joined TREVIA',
      subtitle: 'Divya Menon joined as Field Volunteer',
      timeAgo: '5h ago',
      icon: Icons.person_add_alt_1_rounded,
    ),
    ActivityItem(
      id: 'act-3',
      title: 'Drip watering check completed',
      subtitle: 'Lakefront Trail • 98% survival rate',
      timeAgo: '1d ago',
      icon: Icons.water_drop_rounded,
    ),
    ActivityItem(
      id: 'act-4',
      title: 'East Park drive reached 32 RSVPs',
      subtitle: 'Target: 50 volunteers before Saturday',
      timeAgo: '2d ago',
      icon: Icons.event_available_rounded,
    ),
  ];
}
