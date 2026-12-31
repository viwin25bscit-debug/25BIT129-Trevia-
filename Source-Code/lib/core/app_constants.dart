/// Shared application constants, storage keys, and default calculation values.
abstract final class AppConstants {
  static const String appTitle = 'TREVIA';
  static const String appVersion = '1.0.0';

  // Local storage keys (SharedPreferences).
  static const String calculationsStorageKey = 'rainwater_calculations_v1';
  static const String themeModeStorageKey = 'rainwater_theme_mode_v1';
  static const String areaUnitStorageKey = 'rainwater_area_unit_v1';
  static const String onboardingCompleteStorageKey =
      'trevia_onboarding_complete_v1';
  static const String favouriteTreesStorageKey = 'trevia_favourite_trees_v1';
  static const String plantingPlanStorageKey = 'trevia_planting_plan_v1';
  static const String plantationRecordsStorageKey =
      'trevia_plantation_records_v1';
  static const String plantationEventsStorageKey =
      'trevia_plantation_events_v1';
  static const String eventRegistrationsStorageKey =
      'trevia_event_registrations_v1';
  static const String joinedEventsStorageKey = 'trevia_joined_events_v1';
  static const String communityPostsStorageKey = 'trevia_community_posts_v1';
  static const String userProfileStorageKey = 'trevia_user_profile_v1';
  static const String notificationsEnabledStorageKey =
      'trevia_notifications_enabled_v1';
  static const String eventRemindersStorageKey = 'trevia_event_reminders_v1';
  static const String wateringRemindersStorageKey =
      'trevia_watering_reminders_v1';
  static const String appLanguageStorageKey = 'trevia_app_language_v1';
  static const String lastBackupSnapshotStorageKey =
      'trevia_last_backup_snapshot_v1';

  // Unit conversion factors.
  static const double sqFtToSqM = 0.092903;
  static const double sqMToSqFt = 10.763910;

  // Heuristic defaults.
  static const double tankBufferFraction = 0.25; // ~3 months of annual harvest
  static const double minCustomCoefficient = 0.10;
  static const double maxCustomCoefficient = 1.00;
  static const double defaultRoofAreaSqM = 100.0;
  static const double defaultAnnualRainfallMm = 800.0;
  static const double defaultDailyDemandLitersPerPerson = 135.0;
}
