import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/calculation_record.dart';
import '../models/community_post.dart';
import '../models/event_registration.dart';
import '../models/plantation_event.dart';
import '../models/plantation_record.dart';
import '../models/user_profile.dart';

/// Offline-first persistence wrapper around [SharedPreferences].
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  List<CalculationRecord> loadCalculations() {
    final raw = _prefs.getString(AppConstants.calculationsStorageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => CalculationRecord.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveCalculations(List<CalculationRecord> records) async {
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs.setString(AppConstants.calculationsStorageKey, encoded);
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeStorageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(AppConstants.themeModeStorageKey, mode.name);
  }

  AreaUnit loadAreaUnit() {
    final raw = _prefs.getString(AppConstants.areaUnitStorageKey);
    return AreaUnit.fromName(raw);
  }

  Future<void> saveAreaUnit(AreaUnit unit) async {
    await _prefs.setString(AppConstants.areaUnitStorageKey, unit.name);
  }

  bool loadOnboardingComplete() {
    return _prefs.getBool(AppConstants.onboardingCompleteStorageKey) ?? false;
  }

  Future<void> saveOnboardingComplete(bool completed) async {
    await _prefs.setBool(AppConstants.onboardingCompleteStorageKey, completed);
  }

  Set<String> loadFavouriteTreeIds() {
    final list = _prefs.getStringList(AppConstants.favouriteTreesStorageKey);
    return list == null ? <String>{} : list.toSet();
  }

  Future<void> saveFavouriteTreeIds(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.favouriteTreesStorageKey,
      ids.toList(),
    );
  }

  Map<String, int> loadPlantingQuantities() {
    final raw = _prefs.getString(AppConstants.plantingPlanStorageKey);
    if (raw == null || raw.isEmpty) {
      return <String, int>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <String, int>{};
      }
      final result = <String, int>{};
      decoded.forEach((key, value) {
        if (key is String && value is num && value.toInt() > 0) {
          result[key] = value.toInt();
        }
      });
      return result;
    } on FormatException {
      return <String, int>{};
    }
  }

  Future<void> savePlantingQuantities(Map<String, int> quantities) async {
    final cleaned = <String, int>{};
    quantities.forEach((key, value) {
      if (value > 0) {
        cleaned[key] = value;
      }
    });
    await _prefs.setString(
      AppConstants.plantingPlanStorageKey,
      jsonEncode(cleaned),
    );
  }

  List<PlantationRecord> loadPlantationRecords() {
    final raw = _prefs.getString(AppConstants.plantationRecordsStorageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => PlantationRecord.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> savePlantationRecords(List<PlantationRecord> records) async {
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs.setString(AppConstants.plantationRecordsStorageKey, encoded);
  }

  Set<String> loadJoinedEventIds() {
    final list = _prefs.getStringList(AppConstants.joinedEventsStorageKey);
    return list == null ? <String>{'ev-1'} : list.toSet();
  }

  Future<void> saveJoinedEventIds(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.joinedEventsStorageKey,
      ids.toList(),
    );
  }

  List<PlantationEvent> loadPlantationEvents() {
    final raw = _prefs.getString(AppConstants.plantationEventsStorageKey);
    if (raw == null) {
      return List<PlantationEvent>.from(plantationEventsData);
    }
    if (raw.isEmpty) {
      return <PlantationEvent>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<PlantationEvent>.from(plantationEventsData);
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => PlantationEvent.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return List<PlantationEvent>.from(plantationEventsData);
    }
  }

  Future<void> savePlantationEvents(List<PlantationEvent> events) async {
    final encoded = jsonEncode(events.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.plantationEventsStorageKey, encoded);
  }

  List<EventRegistration> loadEventRegistrations() {
    final raw = _prefs.getString(AppConstants.eventRegistrationsStorageKey);
    if (raw == null) {
      return defaultEventRegistrations();
    }
    if (raw.isEmpty) {
      return <EventRegistration>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return defaultEventRegistrations();
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => EventRegistration.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return defaultEventRegistrations();
    }
  }

  Future<void> saveEventRegistrations(
    List<EventRegistration> registrations,
  ) async {
    final encoded = jsonEncode(registrations.map((r) => r.toJson()).toList());
    await _prefs.setString(AppConstants.eventRegistrationsStorageKey, encoded);
  }

  List<CommunityPost> loadCommunityPosts() {
    final raw = _prefs.getString(AppConstants.communityPostsStorageKey);
    if (raw == null) {
      return defaultCommunityPosts();
    }
    if (raw.isEmpty) {
      return <CommunityPost>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return defaultCommunityPosts();
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => CommunityPost.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return defaultCommunityPosts();
    }
  }

  Future<void> saveCommunityPosts(List<CommunityPost> posts) async {
    final encoded = jsonEncode(posts.map((p) => p.toJson()).toList());
    await _prefs.setString(AppConstants.communityPostsStorageKey, encoded);
  }

  UserProfile loadUserProfile() {
    final raw = _prefs.getString(AppConstants.userProfileStorageKey);
    if (raw == null || raw.isEmpty) {
      return const UserProfile();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const UserProfile();
      }
      return UserProfile.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    } on FormatException {
      return const UserProfile();
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(
      AppConstants.userProfileStorageKey,
      jsonEncode(profile.toJson()),
    );
  }

  bool loadNotificationsEnabled() =>
      _prefs.getBool(AppConstants.notificationsEnabledStorageKey) ?? true;

  Future<void> saveNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(AppConstants.notificationsEnabledStorageKey, enabled);
  }

  bool loadEventReminders() =>
      _prefs.getBool(AppConstants.eventRemindersStorageKey) ?? true;

  Future<void> saveEventReminders(bool enabled) async {
    await _prefs.setBool(AppConstants.eventRemindersStorageKey, enabled);
  }

  bool loadWateringReminders() =>
      _prefs.getBool(AppConstants.wateringRemindersStorageKey) ?? true;

  Future<void> saveWateringReminders(bool enabled) async {
    await _prefs.setBool(AppConstants.wateringRemindersStorageKey, enabled);
  }

  String loadAppLanguage() =>
      _prefs.getString(AppConstants.appLanguageStorageKey) ?? 'English';

  Future<void> saveAppLanguage(String language) async {
    await _prefs.setString(AppConstants.appLanguageStorageKey, language);
  }

  String? loadLastBackupSnapshot() =>
      _prefs.getString(AppConstants.lastBackupSnapshotStorageKey);

  Future<void> saveLastBackupSnapshot(String json) async {
    await _prefs.setString(AppConstants.lastBackupSnapshotStorageKey, json);
  }

  Future<void> resetLocalData() async {
    const keys = [
      AppConstants.favouriteTreesStorageKey,
      AppConstants.plantingPlanStorageKey,
      AppConstants.plantationRecordsStorageKey,
      AppConstants.plantationEventsStorageKey,
      AppConstants.eventRegistrationsStorageKey,
      AppConstants.joinedEventsStorageKey,
      AppConstants.communityPostsStorageKey,
      AppConstants.userProfileStorageKey,
    ];
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}
