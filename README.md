# TREVIA

> **APP ID:** `271`  
> **APP NAME:** `TREVIA`  
> **Package ID:** `com.example.rainwater_calculator`  
> **Platform:** Android & Web (Flutter)  
> **Latest Release:** `v1.0.0` — [`apk/trevia-1.0.0.apk`](apk/trevia-1.0.0.apk) (`50.82 MB`) | [`apk/trevia-1.0.0.aab`](apk/trevia-1.0.0.aab) (`50.21 MB`)  
> **Status:** `Completed (v1.0.0)`

---

## Description

**TREVIA** is an offline-first community tree planting, growth tracking, and sustainability planning application built with Flutter and Material 3. It helps users discover suitable native, shade, fruit, flowering, and medicinal trees, plan sapling quantities, log plantation records, organize community drives, and monitor tree health across five lifecycle stages—all stored privately on the device with zero mandatory backend. A Forest Green and Leaf Green design system with full light/dark theme support keeps the experience clear, accessible, and responsive across Android phones and Web previews.

---

## End Users

| User Group | How They Use TREVIA |
|---|---|
| **Community Volunteers & Citizens** | Browse the tree catalogue, save favourites, register for local planting drives (with duplicate-registration protection), and view community announcements. |
| **Event Coordinators & Organizers** | Create, edit, and delete upcoming/ongoing/completed plantation events, track volunteer targets vs. actual trees planted, and publish pinned updates to the community feed. |
| **Environmental Clubs, Schools & Campuses** | Log structured plantation records (species, quantity, date, location, height, notes), monitor sapling health from *Planned* to *Healthy*, and flag trees that *Need Attention*. |
| **Planners & Analysts** | View live planting totals, 5-status health donut charts, 6-month progress bars, top species rankings, and export CSV/PDF reports or validated JSON backups offline. |

---

## Key Features

- **Branded Splash & Onboarding:** Animated Forest Green → Leaf Green splash screen transitioning into a 3-page onboarding flow persisted locally on first launch.
- **Home Dashboard:** Displays season planting progress, 2×2 KPI metrics (`Trees Planted`, `Active Members`, `Upcoming Events`, `Est. CO₂ Offset`), interactive upcoming events, contributor strip, and recent activities.
- **5-Tab Bottom Navigation:** Accessible Material 3 `NavigationBar` with always-visible labels across **Home**, **Trees**, **Events**, **Community**, and **Profile**.
- **Searchable Tree Catalogue & Details:** 8 built-in species (*Neem, Banyan, Mango, Gulmohar, Peepal, Jamun, Rain Tree, Amaltas*) with live search, category filter chips, botanical banners, care metrics, benefits, numbered planting instructions, and persistent favourites.
- **Favourites & Planting List:** Dedicated manager with sapling quantity steppers (`−` / `+`), projected annual CO₂ totals, favourites tab, and clear-all confirmation.
- **Plantation Records & History:** Validated form to create, search, filter by growth stage, edit, and delete plantation records (species, quantity, date picker, location, growth stage, tracking status, height, notes).
- **Tree Growth Tracking:** Tracks trees across all 5 lifecycle statuses (**Planned**, **Newly Planted**, **Growing**, **Healthy**, **Needs Attention**) with tap-to-filter summary tiles, progress bars, and quick status updates.
- **Events Listing, Management & Participation:** Shows upcoming, ongoing, and completed events with status/category filters, create/edit/delete forms, participant lists, volunteer capacity guards, withdrawal confirmation, and case-insensitive duplicate registration blocking.
- **Offline Community Feed:** Local feed for announcements, plantation activities, milestones, and care tips with search, type/pinned/liked filters, pinned-first sorting, likes, pin toggles, and new post creation.
- **Statistics & Charts:** Custom `CustomPainter` **Tree Health Breakdown** donut chart, rolling 6-month **Monthly Progress** bar chart, and **Top Species** progress bars computed live from saved local data.
- **Editable Profile & Achievements:** Editable member profile (name, role, location, bio) with live planting totals, participation counters, and 6 dynamically unlocked achievement badges.
- **Settings, About & Privacy:** Live **System / Light / Dark** theme switcher, notification/reminder toggles, language selector (*English, Tamil, Hindi, Malayalam*), Privacy Policy dialog, Reset Local Data control, and open-source licenses viewer.
- **CSV / PDF Exports & Safe Backup/Restore:** Pure-Dart RFC-4180 CSV export, multi-page PDF 1.4 report generation (`trevia-plantation-report.pdf`), and schema-validated JSON backup snapshots with pre-restore confirmation.
- **UI Polish & Resilience:** Responsive `ResponsiveBody` (`maxWidth: 760`) for wide screens/Web, accessible `AppLoadingView` and retryable `AppErrorView`, friendly `ErrorWidget.builder` fallback, and guarded storage startup.

---

## Workflow (Technical)

### 1. High-Level Architecture Flow

```mermaid
flowchart TD
    Main["main.dart (ErrorWidget.builder + LocalStorageService.create)"] --> App["RainWaterApp (ThemeMode + AppStage)"]
    App --> Splash["SplashScreen"]
    Splash --> Onboard{"Onboarding Complete?"}
    Onboard -- "No" --> OnboardUI["OnboardingScreen"]
    OnboardUI --> Shell["5-Tab NavigationBar Shell"]
    Onboard -- "Yes" --> Shell

    Shell --> Home["DashboardScreen"]
    Shell --> Trees["TreesScreen"]
    Shell --> Events["EventsScreen"]
    Shell --> Community["CommunityScreen"]
    Shell --> Profile["ProfileScreen"]

    Home --> Stats["StatisticsScreen (CustomPainter Charts)"]
    Trees --> Detail["TreeDetailScreen"]
    Trees --> Plan["PlantingListScreen"]
    Trees --> Records["PlantationRecordsScreen"]
    Trees --> Growth["GrowthTrackingScreen"]
    Profile --> Stats
    Profile --> Settings["SettingsScreen"]
    Settings --> Export["ExportBackupScreen (CSV / PDF / JSON Backup)"]

    Home & Trees & Events & Community & Profile & Records & Growth & Stats & Settings & Export --> Storage["LocalStorageService (SharedPreferences JSON)"]
```

### 2. Data & Persistence Workflow (Offline-First)

All runtime state is persisted locally in `SharedPreferences` via `LocalStorageService` (`Source-Code/lib/services/local_storage_service.dart`):

| Storage Key | Data Stored | Format |
|---|---|---|
| `trevia_onboarding_complete_v1` | First-launch onboarding completion | `bool` |
| `rainwater_theme_mode_v1` | Active theme (`system`, `light`, `dark`) | `String` |
| `trevia_favourite_trees_v1` | Saved favourite species IDs | `List<String>` |
| `trevia_planting_plan_v1` | Planned sapling quantities by tree ID | JSON `Map<String, int>` |
| `trevia_plantation_records_v1` | Plantation records & 5-status growth tracking | JSON `List<PlantationRecord>` |
| `trevia_plantation_events_v1` | Upcoming, ongoing, and completed events | JSON `List<PlantationEvent>` |
| `trevia_event_registrations_v1` | Event registrations (duplicate-checked by contact) | JSON `List<EventRegistration>` |
| `trevia_community_posts_v1` | Cached announcements, activities, tips & likes | JSON `List<CommunityPost>` |
| `trevia_user_profile_v1` | Editable member profile | JSON `UserProfile` |
| `trevia_notifications_enabled_v1` | Master notification preference | `bool` |
| `trevia_event_reminders_v1` | Event reminder toggle | `bool` |
| `trevia_watering_reminders_v1` | Watering & care reminder toggle | `bool` |
| `trevia_app_language_v1` | Display language preference | `String` |
| `trevia_last_backup_snapshot_v1` | Latest validated JSON backup snapshot | JSON `String` |

### 3. Analytics, Export & Backup Pipeline

1. **Analytics (`lib/utils/plantation_analytics.dart`):** Pure functional computation (`PlantationAnalytics.compute()`) derives planting totals, annual CO₂ offset, 5-status health counts, healthy rate %, species ranking, and a rolling 6-month bucket series directly from `PlantationRecord` lists.
2. **CSV Export (`lib/services/export_backup_service.dart`):** Formats records using RFC-4180 escaping (quoting fields containing commas, quotes, or newlines) for spreadsheet import.
3. **PDF 1.4 Report Export:** Pure-Dart PDF 1.4 generator produces valid multi-page binary bytes (`%PDF-1.4 ... %%EOF`) with member metadata, summary totals, formatted table rows, and notes.
4. **Safe Backup & Restore:** `validateBackupJson()` verifies JSON syntax, `app == "TREVIA"`, `schemaVersion`, and required `data` section **before** mutating any `SharedPreferences` key; restoring displays a confirmation dialog with record counts first.

### 4. Engineering & Release Workflow

1. **Static Analysis:** `flutter analyze` → `0` errors / warnings.
2. **Automated Testing:** `flutter test -r expanded` → `22/22` unit & widget tests passing.
3. **Web Verification & Screenshots:** `flutter build web` → headless Chrome rendering into `assets/screenshots/`.
4. **Release Builds:**
   - `flutter build apk --release` → `apk/trevia-1.0.0.apk` (`50.82 MB`)
   - `flutter build appbundle --release` → `apk/trevia-1.0.0.aab` (`50.21 MB`)
5. **Version Control:** Two-commit progression workflow (feature commit + separate `docs(changelog): record progression for <hash>` commit) pushed to `origin/main`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.3`, Dart `3.14.3` |
| **UI & Design** | Material 3 (`material_ui`), Forest Green (`#1B4D3E`) & Leaf Green (`#4CAF50`), Light/Dark themes |
| **Charts & Visualization** | Custom Flutter `CustomPainter` (Donut & Bar charts) |
| **State Management** | Stateful widgets & `ChangeNotifier` controllers |
| **Local Storage** | `shared_preferences` (`^2.5.3`) — offline-first JSON persistence |
| **Exports & Backup** | Pure-Dart RFC-4180 CSV, PDF 1.4 generator, schema-validated JSON snapshots |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter_lints` (`^6.0.0`) |
| **Version Control** | Git, GitHub (two-commit progression workflow) |

---

## Screenshots

| App Shell | Splash Screen | Onboarding (Dark Mode) |
| :---: | :---: | :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) | ![Splash Screen](assets/screenshots/02-splash-screen.png) | ![Onboarding](assets/screenshots/03-onboarding.png) |

---

## Latest Release & Artifacts

- **Version:** `v1.0.0+1`
- **APK File:** [`apk/trevia-1.0.0.apk`](apk/trevia-1.0.0.apk) (`53,292,507` bytes / `50.82 MB`)
- **AAB File:** [`apk/trevia-1.0.0.aab`](apk/trevia-1.0.0.aab) (`52,648,480` bytes / `50.21 MB`)
- **Material Icons Tree-Shaking:** `98.9%` size reduction (`1,645,184 B` → `17,972 B`)
- **Changelog:** See [CHANGELOG.md](CHANGELOG.md) for the full commit-by-commit progression history.

---

## Project Structure

```text
.
├── Source-Code/                    # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
│   ├── lib/
│   │   ├── core/                   # App constants & storage keys
│   │   ├── models/                 # Immutable data models & JSON serialization
│   │   ├── providers/              # ChangeNotifier controllers
│   │   ├── routes/                 # Bottom navigation tab indices
│   │   ├── screens/                # Splash, Onboarding, Dashboard, Trees, Events, Community, Profile, Stats, Settings, Export
│   │   ├── services/               # LocalStorageService & ExportBackupService
│   │   ├── theme/                  # Material 3 Forest/Leaf Green light & dark themes
│   │   ├── utils/                  # Formula, formatters & PlantationAnalytics
│   │   └── widgets/                # MetricCard, EmptyStateView, ResponsiveBody, Loading & Error views
│   └── test/                       # 22 unit & widget tests
├── apk/                            # Release APK & AAB builds (v1.0.0)
├── assets/screenshots/             # Genuine rendered screenshots
├── .agents/                        # Commit progression changelog builder skill
├── setup/                          # Setup scripts & workflow docs
├── IMPLEMENTATION_PLAN.md          # Original architectural plan
├── CHANGELOG.md                    # Two-commit progression history
└── README.md                       # Project overview & technical documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (`3.50.3` stable or newer)
- Android SDK & JDK 17 (for Android builds)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone https://github.com/viwin25bscit-debug/25BIT129-Trevia-.git
cd 25BIT129-Trevia-

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run on Chrome (Web) or connected Android device
flutter run -d chrome
# or: flutter run
```

### Build Release Artifacts
```bash
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | `PASS` — No issues found |
| Unit & Widget Tests | `flutter test -r expanded` | `PASS` — 22/22 tests passed |
| Web Release Build | `flutter build web` | `PASS` — Built `build\web` (`65.9s`) |
| Android Release APK | `flutter build apk --release` | `PASS` — `50.82 MB` (`apk/trevia-1.0.0.apk`) |
| Android Release AAB | `flutter build appbundle --release` | `PASS` — `50.21 MB` (`apk/trevia-1.0.0.aab`) |

---

## Known Notes & Future Scope

- **Release Signing:** Currently uses the debug signing key in `android/app/build.gradle.kts`; configure a release keystore before Play Store publication.
- **Package ID:** `applicationId` remains `com.example.rainwater_calculator` for template compatibility; can be refactored to `com.example.trevia` in a future major release.
- **App Icon:** Optional custom `assets/icon.png` can be added to replace the default Flutter launcher icon via `dart run flutter_launcher_icons`.
- **Cloud Sync:** All data is currently offline-first; future enhancements can add optional cloud synchronization and multi-user authentication.

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
