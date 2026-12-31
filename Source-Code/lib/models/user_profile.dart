/// Offline model for the user's editable TREVIA profile.
class UserProfile {
  const UserProfile({
    this.name = 'TREVIA Member',
    this.role = 'Community Volunteer',
    this.location = 'Coimbatore, IN',
    this.bio =
        'Passionate about urban greenery, native trees, and rainwater harvesting.',
  });

  final String name;
  final String role;
  final String location;
  final String bio;

  String get initials {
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

  UserProfile copyWith({
    String? name,
    String? role,
    String? location,
    String? bio,
  }) {
    return UserProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      location: location ?? this.location,
      bio: bio ?? this.bio,
    );
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'role': role,
        'location': location,
        'bio': bio,
      };

  factory UserProfile.fromJson(Map<String, Object?> json) {
    return UserProfile(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'TREVIA Member',
      role: (json['role'] as String?)?.trim().isNotEmpty == true
          ? (json['role'] as String).trim()
          : 'Community Volunteer',
      location: (json['location'] as String?)?.trim() ?? '',
      bio: (json['bio'] as String?)?.trim() ?? '',
    );
  }
}

/// Achievement badge derived dynamically from locally saved TREVIA progress.
class ProfileAchievement {
  const ProfileAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
    required this.progressLabel,
  });

  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
  final String progressLabel;
}
