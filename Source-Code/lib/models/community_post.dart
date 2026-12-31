/// Type classification for entries in the TREVIA community feed.
enum CommunityPostType {
  announcement('Announcement'),
  activity('Activity'),
  milestone('Milestone'),
  tip('Care Tip');

  const CommunityPostType(this.label);

  final String label;

  static CommunityPostType fromName(String? value) {
    return CommunityPostType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => CommunityPostType.activity,
    );
  }
}

/// Offline-first model representing a community announcement or activity post.
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.authorName,
    required this.authorRole,
    required this.authorInitials,
    required this.createdAt,
    this.location,
    this.treesCount,
    this.isPinned = false,
    this.likes = 0,
    this.isLiked = false,
  });

  final String id;
  final CommunityPostType type;
  final String title;
  final String body;
  final String authorName;
  final String authorRole;
  final String authorInitials;
  final DateTime createdAt;
  final String? location;
  final int? treesCount;
  final bool isPinned;
  final int likes;
  final bool isLiked;

  CommunityPost copyWith({
    bool? isPinned,
    int? likes,
    bool? isLiked,
  }) {
    return CommunityPost(
      id: id,
      type: type,
      title: title,
      body: body,
      authorName: authorName,
      authorRole: authorRole,
      authorInitials: authorInitials,
      createdAt: createdAt,
      location: location,
      treesCount: treesCount,
      isPinned: isPinned ?? this.isPinned,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'body': body,
        'authorName': authorName,
        'authorRole': authorRole,
        'authorInitials': authorInitials,
        'createdAt': createdAt.toIso8601String(),
        'location': location,
        'treesCount': treesCount,
        'isPinned': isPinned,
        'likes': likes,
        'isLiked': isLiked,
      };

  factory CommunityPost.fromJson(Map<String, Object?> json) {
    return CommunityPost(
      id: (json['id'] as String?) ?? '',
      type: CommunityPostType.fromName(json['type'] as String?),
      title: (json['title'] as String?) ?? 'Community update',
      body: (json['body'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'TREVIA Member',
      authorRole: (json['authorRole'] as String?) ?? 'Volunteer',
      authorInitials: (json['authorInitials'] as String?) ?? 'TM',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      location: json['location'] as String?,
      treesCount: (json['treesCount'] as num?)?.toInt(),
      isPinned: (json['isPinned'] as bool?) ?? false,
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      isLiked: (json['isLiked'] as bool?) ?? false,
    );
  }
}

/// Built-in offline feed entries for announcements and plantation activities.
List<CommunityPost> defaultCommunityPosts() => [
      CommunityPost(
        id: 'post-1',
        type: CommunityPostType.announcement,
        title: 'East Park Sapling Drive — Volunteer Check-in',
        body:
            'Please arrive by 6:45 AM at the East Gate kiosk this Saturday. Gloves, watering cans, and organic compost bags are already stocked on site.',
        authorName: 'Ananya Nair',
        authorRole: 'Lead Coordinator',
        authorInitials: 'AN',
        location: 'East Community Park',
        treesCount: 120,
        createdAt: DateTime(2026, 12, 31, 9, 30),
        isPinned: true,
        likes: 28,
      ),
      CommunityPost(
        id: 'post-2',
        type: CommunityPostType.activity,
        title: '45 Neem Saplings Planted in North Campus',
        body:
            'Twelve volunteers completed pit digging, soil enrichment, and bamboo guard installation along the shaded walkway before noon.',
        authorName: 'Karthik Raj',
        authorRole: 'Field Volunteer',
        authorInitials: 'KR',
        location: 'North Campus Zone',
        treesCount: 45,
        createdAt: DateTime(2026, 12, 31, 8, 15),
        likes: 19,
      ),
      CommunityPost(
        id: 'post-3',
        type: CommunityPostType.milestone,
        title: '98% Survival Rate on Lakefront Trail',
        body:
            'Our December inspection confirmed 106 of 108 saplings planted along the southern promenade are thriving with strong new shoots.',
        authorName: 'Meera Iyer',
        authorRole: 'Soil Specialist',
        authorInitials: 'MI',
        location: 'Lakefront Trail',
        treesCount: 106,
        createdAt: DateTime(2026, 12, 30, 17, 0),
        likes: 34,
      ),
      CommunityPost(
        id: 'post-4',
        type: CommunityPostType.tip,
        title: 'Mulching Tip for Dry Winter Weeks',
        body:
            'Spread a 5 cm ring of dry leaves around each sapling base—keeping 5 cm clear of the stem—to cut evaporation by nearly half.',
        authorName: 'Rohan Das',
        authorRole: 'Water Planner',
        authorInitials: 'RD',
        createdAt: DateTime(2026, 12, 29, 14, 20),
        likes: 16,
      ),
      CommunityPost(
        id: 'post-5',
        type: CommunityPostType.announcement,
        title: 'January Soil & Rainwater Workshop Open',
        body:
            'Spots are open for the hands-on Eco Hub session on recharge pits and compost ratios. Register directly from the Events tab.',
        authorName: 'Divya Menon',
        authorRole: 'Community Host',
        authorInitials: 'DM',
        location: 'Eco Hub Hall',
        createdAt: DateTime(2026, 12, 28, 11, 0),
        likes: 12,
      ),
    ];

/// Computes compact uppercase initials (up to 2 letters) from a display name.
String initialsFromName(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return 'TM';
  }
  if (parts.length == 1) {
    final first = parts.first;
    return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
