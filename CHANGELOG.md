# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [aa50d44] - 2026-12-31 15:05:12 IST

- **Progression**: `3cc646a` --> `fbca427` --> `aa50d44`
- **Old Commit Hash**: `3cc646a`
- **New Commit Hash**: `aa50d44`
- **Timestamp (IST)**: `2026-12-31 15:05:12 IST`
- **Commit Message**: `docs(readme): add APP ID 271, TREVIA features, end users, and technical workflow`

### Progression Summary
Replaced template placeholders in `README.md` with `APP ID: 271` and `APP NAME: TREVIA`.
Added structured sections for End Users, Key Features, and Technical Workflow (Mermaid architecture flowchart, 14 `SharedPreferences` storage keys, and analytics/CSV/PDF/backup pipeline).
Linked all 3 genuine screenshots (`01-app-shell.png`, `02-splash-screen.png`, `03-onboarding.png`) and the `v1.0.0` release APK/AAB artifacts with exact sizes.
Recorded real verification results (`flutter analyze` 0 issues, 22/22 tests passed, web/APK/AAB builds).

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [3cc646a] - 2026-12-31 14:57:47 IST

- **Progression**: `ed24a5e` --> `6f851c5` --> `3cc646a`
- **Old Commit Hash**: `ed24a5e`
- **New Commit Hash**: `3cc646a`
- **Timestamp (IST)**: `2026-12-31 14:57:47 IST`
- **Commit Message**: `chore(release): add TREVIA v1.0.0 release APK and AAB`

### Progression Summary
Built and verified release Android artifacts for TREVIA (`com.example.rainwater_calculator`, `1.0.0+1`).
Added `apk/trevia-1.0.0.apk` (`53,292,507` bytes / `50.8 MB`) and `apk/trevia-1.0.0.aab` (`52,648,480` bytes / `50.2 MB`) as explicitly requested.
Material Icons were tree-shaken by 98.9%; `flutter analyze` passed with 0 issues and all 22 tests passed.
Release builds are currently signed with the debug keystore configured in `android/app/build.gradle.kts`.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [ed24a5e] - 2026-12-31 14:45:48 IST

- **Progression**: `e36db63` --> `5d9dfcb` --> `ed24a5e`
- **Old Commit Hash**: `e36db63`
- **New Commit Hash**: `ed24a5e`
- **Timestamp (IST)**: `2026-12-31 14:45:48 IST`
- **Commit Message**: `test(screenshots): capture genuine splash and onboarding web screenshots`

### Progression Summary
Ran full static analysis (`flutter analyze`: 0 issues) and expanded Flutter tests (`flutter test -r expanded`: 22/22 passed across all workflows).
Verified web release compilation (`flutter build web` succeeded in 65.9s with tree-shaken Material Icons).
Captured genuine rendered screenshots from the live Flutter web build in Google Chrome: `assets/screenshots/02-splash-screen.png` (114.2 KB) and `assets/screenshots/03-onboarding.png` (19.7 KB).
No application source code files were modified in this commit.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [e36db63] - 2026-12-31 14:33:30 IST

- **Progression**: `ae0698d` --> `f6de7e1` --> `e36db63`
- **Old Commit Hash**: `ae0698d`
- **New Commit Hash**: `e36db63`
- **Timestamp (IST)**: `2026-12-31 14:33:30 IST`
- **Commit Message**: `polish(ui): add responsive layouts, accessible navigation, loading, and error states`

### Progression Summary
Added `Source-Code/lib/widgets/app_state_views.dart` with `ResponsiveBody` (`maxWidth: 760`), accessible `AppLoadingView`, and retryable `AppErrorView`.
Added a friendly `ErrorWidget.builder` fallback and guarded storage initialization error reporting in `main.dart`.
Set `alwaysShow` labels and descriptive tooltips on the 5-tab `NavigationBar` in `app.dart`, and wrapped dashboard, statistics, profile, settings, and export screens in `ResponsiveBody`.
Added loading/error state handling to `ExportBackupScreen` backup creation and 2 new widget tests in `test/widget_test.dart`; `flutter analyze` passed and 22/22 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [ae0698d] - 2026-12-31 14:25:07 IST

- **Progression**: `c1d6d36` --> `f3dac52` --> `ae0698d`
- **Old Commit Hash**: `c1d6d36`
- **New Commit Hash**: `ae0698d`
- **Timestamp (IST)**: `2026-12-31 14:25:07 IST`
- **Commit Message**: `feat(backup): add CSV/PDF exports and validated local backup/restore`

### Progression Summary
Added `Source-Code/lib/services/export_backup_service.dart` with RFC-4180 CSV export, multi-page PDF 1.4 report generation, and schema-validated JSON backup/restore.
Added `lastBackupSnapshotStorageKey` in `app_constants.dart` and snapshot load/save helpers in `LocalStorageService`.
Created `Source-Code/lib/screens/export_backup_screen.dart` wired from `SettingsScreen` with CSV preview/copy, PDF generation, backup snapshot creation, and validated paste/restore confirmation.
Added unit tests (`test/export_backup_test.dart`) and a widget test (`test/widget_test.dart`); `flutter analyze` passed and 20/20 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [c1d6d36] - 2026-12-31 13:21:55 IST

- **Progression**: `7f1cffa` --> `d40ffd6` --> `c1d6d36`
- **Old Commit Hash**: `7f1cffa`
- **New Commit Hash**: `c1d6d36`
- **Timestamp (IST)**: `2026-12-31 13:21:55 IST`
- **Commit Message**: `feat(settings): add theme, notifications, language, privacy, and about screen`

### Progression Summary
Added `appTitle: 'TREVIA'`, `appVersion: '1.0.0'`, notification/language storage keys in `app_constants.dart`, and corresponding helpers plus `resetLocalData()` in `LocalStorageService`.
Created `Source-Code/lib/screens/settings_screen.dart` with live `SegmentedButton<ThemeMode>`, notification switches, language picker dialog, Privacy Policy dialog, Reset Local Data confirmation, and About TREVIA section.
Wired persisted `ThemeMode` into `app.dart` and added a Settings & About button in `ProfileScreen`.
Added a widget test in `Source-Code/test/widget_test.dart` covering theme switching, language selection, privacy, and version info; `flutter analyze` passed and 15/15 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [7f1cffa] - 2026-12-31 13:11:31 IST

- **Progression**: `7330a6e` --> `f0737d1` --> `7f1cffa`
- **Old Commit Hash**: `7330a6e`
- **New Commit Hash**: `7f1cffa`
- **Timestamp (IST)**: `2026-12-31 13:11:31 IST`
- **Commit Message**: `feat(profile): add editable profile with planting totals, participation, and achievements`

### Progression Summary
Added `UserProfile` and `ProfileAchievement` models with JSON serialization in `Source-Code/lib/models/user_profile.dart`.
Added `userProfileStorageKey` in `app_constants.dart` and `loadUserProfile()` / `saveUserProfile()` in `LocalStorageService`, wired into `app.dart`.
Implemented `Source-Code/lib/screens/profile_screen.dart` with a branded profile header, live planting totals, participation metrics, 6 dynamic achievements, Statistics shortcut, and validated Edit Profile sheet.
Updated `Source-Code/test/widget_test.dart` covering profile stats, achievements, and editing; `flutter analyze` passed and 14/14 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [7330a6e] - 2026-12-31 13:04:43 IST

- **Progression**: `75cab0d` --> `9337afd` --> `7330a6e`
- **Old Commit Hash**: `75cab0d`
- **New Commit Hash**: `7330a6e`
- **Timestamp (IST)**: `2026-12-31 13:04:43 IST`
- **Commit Message**: `feat(stats): add planting totals, health donut chart, and monthly progress bars`

### Progression Summary
Added `Source-Code/lib/utils/plantation_analytics.dart` computing live totals, CO₂ offset, 5-status health breakdown, healthy rate %, top species, and rolling 6-month progress from saved data.
Created `Source-Code/lib/screens/statistics_screen.dart` with KPI cards, custom `CustomPainter` donut and bar charts, top species bars, refresh control, and an empty state CTA.
Added a Statistics & Charts button in `DashboardScreen` and passed `storage` from `app.dart`.
Added unit tests (`test/plantation_analytics_test.dart`) and a widget test (`test/widget_test.dart`); `flutter analyze` passed and 13/13 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [75cab0d] - 2026-12-31 12:55:33 IST

- **Progression**: `58b78c2` --> `1d34fb7` --> `75cab0d`
- **Old Commit Hash**: `58b78c2`
- **New Commit Hash**: `75cab0d`
- **Timestamp (IST)**: `2026-12-31 12:55:33 IST`
- **Commit Message**: `feat(tracking): add tree growth tracking across five lifecycle statuses`

### Progression Summary
Added `GrowthStatus` (`Planned`, `Newly Planted`, `Growing`, `Healthy`, `Needs Attention`), `lastUpdated`, and `copyWith()` to `Source-Code/lib/models/plantation_record.dart`.
Created `Source-Code/lib/screens/growth_tracking_screen.dart` with 5 status summary tiles, health overview banner, search, status filter chips, progress bars, Update Status sheet, and Add Tracked Tree sheet.
Wired a Growth Tracking shortcut into `TreesScreen` and synced `GrowthStatus` badges/editing inside `PlantationRecordsScreen`.
Added a widget test in `Source-Code/test/widget_test.dart` covering all 5 statuses; `flutter analyze` passed and 11/11 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [58b78c2] - 2026-12-31 12:48:27 IST

- **Progression**: `9476267` --> `6363584` --> `58b78c2`
- **Old Commit Hash**: `9476267`
- **New Commit Hash**: `58b78c2`
- **Timestamp (IST)**: `2026-12-31 12:48:27 IST`
- **Commit Message**: `feat(community): add offline-friendly community feed for announcements and activities`

### Progression Summary
Added `Source-Code/lib/models/community_post.dart` with `CommunityPostType`, `CommunityPost`, JSON serialization, `initialsFromName()`, and 5 offline default posts.
Added `communityPostsStorageKey` in `app_constants.dart` and `loadCommunityPosts()` / `saveCommunityPosts()` in `LocalStorageService`, wired into `app.dart`.
Implemented `Source-Code/lib/screens/community_screen.dart` with offline banner, search, type/pinned/liked filters, pinned-first sorting, likes, pin toggles, delete confirmation, and a New Post sheet.
Added a widget test in `Source-Code/test/widget_test.dart` covering filtering, publishing, and liking; `flutter analyze` passed and 10/10 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [9476267] - 2026-12-31 12:43:22 IST

- **Progression**: `7639b4a` --> `da92d18` --> `9476267`
- **Old Commit Hash**: `7639b4a`
- **New Commit Hash**: `9476267`
- **Timestamp (IST)**: `2026-12-31 12:43:22 IST`
- **Commit Message**: `feat(events): add registration, withdrawal, and duplicate prevention`

### Progression Summary
Added `Source-Code/lib/models/event_registration.dart` with `EventRegistration`, volunteer role options, JSON serialization, `isDuplicate()` contact normalization, and default seed helper.
Added `eventRegistrationsStorageKey` in `app_constants.dart` and `loadEventRegistrations()` / `saveEventRegistrations()` in `LocalStorageService`.
Updated `Source-Code/lib/screens/events_screen.dart` with a validated registration sheet, case-insensitive duplicate blocking, withdrawal confirmations, `My Events` filter chip, participant list, capacity guard, and orphan cleanup on event delete.
Updated `Source-Code/test/widget_test.dart` covering registration, duplicate blocking, and withdrawal; `flutter analyze` passed and 9/9 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [7639b4a] - 2026-12-31 12:38:48 IST

- **Progression**: `452c3bf` --> `0194fe4` --> `7639b4a`
- **Old Commit Hash**: `452c3bf`
- **New Commit Hash**: `7639b4a`
- **Timestamp (IST)**: `2026-12-31 12:38:48 IST`
- **Commit Message**: `feat(events): add create, edit, and delete event management`

### Progression Summary
Added `fromName`, `toJson()`, and `fromJson()` serialization to `EventStatus`, `EventCategory`, and `PlantationEvent` in `Source-Code/lib/models/plantation_event.dart`.
Added `plantationEventsStorageKey` in `app_constants.dart` and `loadPlantationEvents()` / `savePlantationEvents()` persistence methods in `LocalStorageService`.
Updated `Source-Code/lib/screens/events_screen.dart` with an `Add Event` `AppBar` action, validated `_PlantationEventFormSheet` (create & edit), and card/detail-sheet edit and delete flows with confirmation dialog and RSVP cleanup.
Added a widget test in `Source-Code/test/widget_test.dart` covering create, edit, and delete flows; `flutter analyze` passed and 8/8 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [452c3bf] - 2026-12-31 12:32:37 IST

- **Progression**: `4ade9b8` --> `6598a11` --> `452c3bf`
- **Old Commit Hash**: `4ade9b8`
- **New Commit Hash**: `452c3bf`
- **Timestamp (IST)**: `2026-12-31 12:32:37 IST`
- **Commit Message**: `feat(events): add plantation events listing with status and category filters`

### Progression Summary
Added `Source-Code/lib/models/plantation_event.dart` with `EventStatus`, `EventCategory`, `PlantationEvent`, and 7 offline upcoming, ongoing, and completed events.
Implemented `Source-Code/lib/screens/events_screen.dart` with live search, status summary tiles, status/category `FilterChip` filters, progress bars, RSVP toggles, and event detail bottom sheets.
Added persistent joined-event storage (`joinedEventsStorageKey`, `loadJoinedEventIds`, `saveJoinedEventIds`) in `app_constants.dart` and `LocalStorageService`, wired into `app.dart`.
Added a widget test in `Source-Code/test/widget_test.dart` covering status filtering, joining a live event, and viewing details; `flutter analyze` passed and 7/7 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [4ade9b8] - 2026-12-31 12:26:07 IST

- **Progression**: `2ee5acf` --> `e713220` --> `4ade9b8`
- **Old Commit Hash**: `2ee5acf`
- **New Commit Hash**: `4ade9b8`
- **Timestamp (IST)**: `2026-12-31 12:26:07 IST`
- **Commit Message**: `feat(records): add search, filter, edit, and delete for planting history`

### Progression Summary
Upgraded `Source-Code/lib/screens/plantation_records_screen.dart` with live search across species, location, growth stage, and notes.
Added growth-stage `FilterChip` filters (`All`, `Seedling`, `Sapling`, `Established`, `Mature`), matching counts, clear filters, and distinct empty states.
Added record editing via the pre-filled `_PlantationRecordFormSheet` (`Update Record`) and deletion feedback via `SnackBar`.
Expanded `Source-Code/test/widget_test.dart` to verify search, edit, and delete flows; `flutter analyze` passed and 6/6 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [2ee5acf] - 2026-12-31 12:22:56 IST

- **Progression**: `7524816` --> `931d151` --> `2ee5acf`
- **Old Commit Hash**: `7524816`
- **New Commit Hash**: `2ee5acf`
- **Timestamp (IST)**: `2026-12-31 12:22:56 IST`
- **Commit Message**: `feat(records): add plantation records form with local persistence`

### Progression Summary
Added `GrowthStage` and `PlantationRecord` models with JSON serialization in `Source-Code/lib/models/plantation_record.dart`.
Added `loadPlantationRecords()` and `savePlantationRecords()` persistence methods in `LocalStorageService`.
Created `PlantationRecordsScreen` with KPI cards, saved record history, delete confirmation, and a validated Add Record form (species, quantity, date picker, location, growth stage, height, notes).
Added a Plantation Records shortcut in `TreesScreen` and a widget test in `test/widget_test.dart`; `flutter analyze` passed and 6/6 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [7524816] - 2026-12-31 12:18:36 IST

- **Progression**: `56b2af3` --> `4715d95` --> `7524816`
- **Old Commit Hash**: `56b2af3`
- **New Commit Hash**: `7524816`
- **Timestamp (IST)**: `2026-12-31 12:18:36 IST`
- **Commit Message**: `feat(trees): add local favourites and planting quantity manager`

### Progression Summary
Added `plantingPlanStorageKey` in `app_constants.dart` and JSON quantity persistence (`loadPlantingQuantities` / `savePlantingQuantities`) in `LocalStorageService`.
Created `PlantingListScreen` with Planting List and Favourites tabs, total saplings and CO₂ KPI cards, quantity steppers, and a Clear All confirmation dialog.
Integrated `Add to Plan` / inline quantity controls into `TreeDetailScreen` and a badged Planting List shortcut button into `TreesScreen`.
Updated `test/widget_test.dart` to cover quantity updates and `PlantingListScreen`; `flutter analyze` passed and 5/5 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [56b2af3] - 2026-12-31 12:14:24 IST

- **Progression**: `4e887e5` --> `6cef7a2` --> `56b2af3`
- **Old Commit Hash**: `4e887e5`
- **New Commit Hash**: `56b2af3`
- **Timestamp (IST)**: `2026-12-31 12:14:24 IST`
- **Commit Message**: `feat(trees): add tree detail screen, planting instructions, and persistent favourites`

### Progression Summary
Added full-screen `TreeDetailScreen` with collapsible botanical `Hero` banner, care metrics, benefits card, numbered planting instructions, and bottom favourite toggle.
Extended `TreeSpecies` in `tree_species.dart` with 4 practical planting instruction steps for all 8 species.
Added persistent favourites storage via `LocalStorageService` and wired heart toggles plus a `Favourites` filter chip into `TreesScreen` and `app.dart`.
Added a widget test in `test/widget_test.dart` covering the detail view and favourites filter; `flutter analyze` passed and 5/5 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [4e887e5] - 2026-12-31 12:10:24 IST

- **Progression**: `05f33a7` --> `c81aa0d` --> `4e887e5`
- **Old Commit Hash**: `05f33a7`
- **New Commit Hash**: `4e887e5`
- **Timestamp (IST)**: `2026-12-31 12:10:24 IST`
- **Commit Message**: `feat(trees): add searchable tree catalogue with categories and filters`

### Progression Summary
Added `Source-Code/lib/models/tree_species.dart` with `TreeCategory`, `TreeSpecies`, and 8 offline species across Shade, Fruit, Flowering, Medicinal, and Native categories.
Implemented the searchable, filterable `TreesScreen` with live search, category `FilterChip` bar, offline botanical image banners, CO₂/care tags, and detail bottom sheets.
Updated `Source-Code/test/widget_test.dart` with a widget test verifying category filtering and search results.
Verified `flutter analyze` passed with no issues found and `flutter test` passed (4/4 tests).

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [05f33a7] - 2026-12-31 12:06:28 IST

- **Progression**: `3a6d5cb` --> `f5ff9e6` --> `05f33a7`
- **Old Commit Hash**: `3a6d5cb`
- **New Commit Hash**: `05f33a7`
- **Timestamp (IST)**: `2026-12-31 12:06:28 IST`
- **Commit Message**: `feat(nav): add Home, Trees, Events, Community, and Profile bottom navigation`

### Progression Summary
Updated `Source-Code/lib/routes/app_tabs.dart` with constants for the 5 TREVIA tabs (`home`, `trees`, `events`, `community`, `profile`).
Added starter screens for `TreesScreen`, `EventsScreen`, `CommunityScreen`, and `ProfileScreen` using the reusable `EmptyStateView`.
Updated `Source-Code/lib/app.dart` to render the 5-tab Material 3 `NavigationBar` with `IndexedStack` while preserving earlier screen files.
Updated `Source-Code/test/widget_test.dart` to verify all 5 tab labels and tab switching; `flutter analyze` passed and 3/3 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [3a6d5cb] - 2026-12-31 12:03:33 IST

- **Progression**: `4d3ca9a` --> `0653e15` --> `3a6d5cb`
- **Old Commit Hash**: `4d3ca9a`
- **New Commit Hash**: `3a6d5cb`
- **Timestamp (IST)**: `2026-12-31 12:03:33 IST`
- **Commit Message**: `feat(dashboard): add planting stats, events, members, and recent activities`

### Progression Summary
Added `Source-Code/lib/models/dashboard_data.dart` with immutable models and offline sample data for planting stats, events, members, and activities.
Rebuilt `Source-Code/lib/screens/dashboard_screen.dart` with the TREVIA header, season progress hero card, 2×2 `MetricCard` grid, interactive event RSVP cards, contributor strip, and recent activity feed.
Updated `Source-Code/test/widget_test.dart` to verify all dashboard sections render and scroll correctly.
Verified `flutter analyze` passed with no issues found and `flutter test` passed (2/2 tests).

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [4d3ca9a] - 2026-12-31 11:58:48 IST

- **Progression**: `e8482ac` --> `a87a8e4` --> `4d3ca9a`
- **Old Commit Hash**: `e8482ac`
- **New Commit Hash**: `4d3ca9a`
- **Timestamp (IST)**: `2026-12-31 11:58:48 IST`
- **Commit Message**: `feat(onboarding): add branded TREVIA splash screen and onboarding flow`

### Progression Summary
Added the branded `SplashScreen` with Forest Green to Leaf Green gradient, animated emblem, and automatic handoff timer.
Added a 3-page `OnboardingScreen` explaining TREVIA with Skip, Next, and Get started controls and dot indicators.
Persisted onboarding completion in `LocalStorageService` and wired the splash → onboarding → home shell flow in `main.dart` and `app.dart`.
Updated `test/widget_test.dart` to verify both the intro transition and direct shell navigation; `flutter analyze` passed and 2/2 tests passed.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [e8482ac] - 2026-12-31 11:55:07 IST

- **Progression**: `d9303d4` --> `84dbfd0` --> `e8482ac`
- **Old Commit Hash**: `d9303d4`
- **New Commit Hash**: `e8482ac`
- **Timestamp (IST)**: `2026-12-31 11:55:07 IST`
- **Commit Message**: `feat(theme): apply TREVIA Material 3 forest green and leaf green design system`

### Progression Summary
Updated `Source-Code/lib/theme/app_theme.dart` with TREVIA's Material 3 Forest Green (`#1B4D3E`) and Leaf Green (`#4CAF50` / `#2E7D32`) palette.
Configured both light (`#F3F7F4`) and dark (`#0E1512`) `ColorScheme` definitions with accessible surface and container contrast.
Styled AppBar, Card, NavigationBar, FilledButton, OutlinedButton, InputDecoration, Chip, Divider, and SnackBar themes consistently.
Verified `flutter analyze` passed with no issues found and `flutter test` passed (1/1 test).

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [d9303d4] - 2026-12-31 11:50:36 IST

- **Progression**: `85ca87b` --> `a7cd201` --> `d9303d4`
- **Old Commit Hash**: `85ca87b`
- **New Commit Hash**: `d9303d4`
- **Timestamp (IST)**: `2026-12-31 11:50:36 IST`
- **Commit Message**: `feat(architecture): add models, services, controllers, and reusable widgets`

### Progression Summary
Added the modular Flutter architecture under `Source-Code/lib/`: `core/app_constants.dart`, `routes/app_tabs.dart`, `models/calculation_record.dart`, and `models/guide_content.dart`.
Added pure calculation and formatting helpers in `utils/rainwater_formula.dart` and `utils/formatters.dart`.
Added offline-first persistence (`services/local_storage_service.dart`) and `ChangeNotifier` controllers (`calculation_controller.dart`, `settings_controller.dart`).
Added reusable UI components (`MetricCard`, `ResultSummaryCard`, `EmptyStateView`, `CalculationDetailSheet`) and verified `flutter analyze` passed with no issues.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [85ca87b] - 2026-12-31 11:45:09 IST

- **Progression**: `f7529dc` --> `85ca87b`
- **Old Commit Hash**: `f7529dc`
- **New Commit Hash**: `85ca87b`
- **Timestamp (IST)**: `2026-12-31 11:45:09 IST`
- **Commit Message**: `chore: verify flutter setup and update pubspec.lock`

### Progression Summary
Verified the existing Flutter project in `Source-Code/` with Android and Web support while preserving all existing files.
Ran `flutter pub get`, updating `Source-Code/pubspec.lock` (resolved `flutter_launcher_icons 0.14.4` and transitive dependencies).
Verified `flutter analyze` passed with no issues found and `flutter test` passed (1/1 test).
No application source files in `lib/` were modified in this commit.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
No new log files were staged in this commit.
The contents of the keylogger log files were not read.

---

## [687f7aa] - 2026-12-31 11:30:00 IST

- **Progression**: `190f930` --> `823eda0` --> `687f7aa`
- **Old Commit Hash**: `190f930`
- **New Commit Hash**: `687f7aa`
- **Timestamp (IST)**: `2026-12-31 11:30:00 IST`
- **Commit Message**: `docs: add implementation plan`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md` defining the RainWater Calculator (Trevia) goals, features, and 4-tab navigation screens.
Documented the offline-first architecture, data models, `shared_preferences` storage keys, and Material 3 light/dark theme structure.
Laid out milestones M1 through M6 with screenshot targets, verification commands, and open questions before coding.
No application source code files were modified in this commit.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
`2026-12-31__11-00-01.log` has newer local modifications from the active session and was left unstaged.
The contents of the keylogger log files were not read.

---

## [190f930] - 2026-12-31 11:26:33 IST

- **Progression**: `a95a8d8` --> `190f930`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `190f930`
- **Timestamp (IST)**: `2026-12-31 11:26:33 IST`
- **Commit Message**: `first commit`

### Progression Summary
Completed a read-only repository audit checking folders, tools, git status, and required files.
Committed the two untracked keylogger session log files inside `setup/keylogger/Windows/logs/`.
No source code or configuration files were modified in this commit.
This is the primary commit prior to recording the changelog progression entry.

### Keylogger Report
Two log files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-53-09.log` and `2026-12-31__11-00-01.log`.
Both files were added to Git as part of commit `190f930`.
The contents of the keylogger log files were not read.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
