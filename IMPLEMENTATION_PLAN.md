# Implementation Plan — RainWater Calculator (Trevia)

> **Status:** Draft — awaiting approval before writing app code  
> **App Package:** `rainwater_calculator` (`Source-Code/`)  
> **Platform:** Android & Web (Flutter 3.50.3, Dart 3.14.3, Material 3)  
> **Current Baseline:** Shell app with 4-tab `NavigationBar`, Material 3 light/dark theme (`#177B86`), starter `DashboardScreen`, and stub `CalculatorScreen`, `HistoryScreen`, and `GuideScreen`.

---

## 1. Goal

**Statement:** RainWater Calculator is an offline-first mobile app that helps homeowners, students, and facility planners estimate how much rainwater they can harvest from a rooftop, size a storage tank, track past estimates, and learn practical harvesting techniques.

**Outcome:** Opening the app lands on a polished Material 3 dashboard showing the latest estimate and quick actions; users can run validated calculations (area, rainfall, roof material runoff coefficient, tank size, household demand), save/view/delete history locally using `shared_preferences`, and browse a structured harvesting guide—with full light and dark mode support and zero backend dependency.

---

## 2. App Features

1. **Dashboard Overview:** Hero card with quick "Start calculation" CTA, latest saved estimate summary, total/average harvest KPIs, and theme mode toggle (System / Light / Dark).
2. **Rainwater Harvesting Calculator:**
   - Inputs: roof catchment area (sq. m or sq. ft), annual/monthly rainfall (mm), roof type / runoff coefficient (concrete, metal sheet, clay tile, flat gravel, custom), optional household size & daily water demand.
   - Live validated calculation: annual & monthly harvestable volume (liters), suggested storage tank capacity, estimated days of water supply, and optional cost/water-savings estimate.
   - Action to save calculation to History with an optional custom label/note.
3. **Saved Calculation History:**
   - Offline-first list backed by `shared_preferences` (JSON serialization).
   - Search / filter by roof type or label, tap to inspect full breakdown (or reload into calculator), swipe/button to delete individual items, and "Clear all" with confirmation dialog.
4. **Water Harvesting Guide:**
   - Categorized practical guidance: Rooftop Collection, First-Flush & Filtration, Storage Tank Sizing, Maintenance Checklist, and Recharge Pits.
   - Expandable cards with concise tips and runoff coefficient reference table.
5. **Theme & Accessibility:**
   - Material 3 design seeded with `#177B86` in both light and dark modes.
   - Persistent theme preference (`ThemeMode.system` / `light` / `dark`).
   - Clear input validation, readable typography, and responsive layout across phone & web preview widths.

---

## 3. Screens & Bottom Navigation

| Tab Index | Label | Screen | One-Line Purpose |
|---|---|---|---|
| 0 | **Home** | `DashboardScreen` | Shows hero CTA, latest saved estimate summary, quick stats, and theme toggle. |
| 1 | **Calculate** | `CalculatorScreen` | Validated input form for roof area, rainfall, roof material, and demand with instant results and Save action. |
| 2 | **History** | `HistoryScreen` | Displays saved calculations with search/filter, detail view sheet, reload, and delete controls. |
| 3 | **Guide** | `GuideScreen` | Categorized rainwater harvesting tips, maintenance checklist, and runoff coefficient reference. |

Supporting modal/sheet (no extra tab):
- **Calculation Detail Sheet (`CalculationDetailSheet`)**: Shows full formula breakdown, assumptions, and actions (Copy/Reload/Delete) when tapping a history item.

---

## 4. Architecture, Data Model & Persistence

### Approach
- **Offline-first, zero backend:** All state and calculations run locally on device.
- **State Management:** Built-in Flutter `ChangeNotifier` / `ListenableBuilder` controllers (no extra heavy dependencies needed for this scope), kept cleanly separated from UI widgets.
- **Local Persistence:** `shared_preferences` (`^2.5.3`, already in `pubspec.yaml`) storing:
  - `rainwater_calculations_v1`: JSON-encoded list of `CalculationRecord` objects.
  - `rainwater_theme_mode_v1`: `'system' | 'light' | 'dark'`.
  - `rainwater_area_unit_v1`: `'sqm' | 'sqft'`.

### Core Data Models (`lib/models/`)
- **`RoofType` (enum):**
  - `metal` (runoff coefficient `0.90`)
  - `concrete` (`0.85`)
  - `tile` (`0.80`)
  - `gravel` (`0.60`)
  - `custom` (user-defined `0.10–1.00`)
- **`CalculationInput`:** `label`, `areaValue`, `areaUnit` (`sqm` | `sqft`), `annualRainfallMm`, `roofType`, `customCoefficient`, `householdSize?`, `dailyDemandLitersPerPerson?`
- **`CalculationResult`:** `annualHarvestLiters`, `monthlyAverageLiters`, `recommendedTankLiters`, `daysOfSupply?`, `effectiveCoefficient`, `areaSqMeters`
- **`CalculationRecord`:** `id`, `createdAt`, `input`, `result` (with `toJson()` / `fromJson()`)
- **`GuideSection` / `GuideTip`:** Static structured content for `GuideScreen`.

### Core Formula (`lib/utils/rainwater_formula.dart`)
```text
areaSqM = (unit == sqft) ? areaValue * 0.092903 : areaValue
annualHarvestLiters = areaSqM * annualRainfallMm * runoffCoefficient
monthlyAverageLiters = annualHarvestLiters / 12
recommendedTankLiters = annualHarvestLiters * 0.25   // ~3 months buffer heuristic (configurable)
daysOfSupply = annualHarvestLiters / (householdSize * dailyDemandLitersPerPerson)
```

---

## 5. Theme & Folder-by-Folder `lib/` Structure

- **Theme:** Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed(seedColor: Color(0xFF177B86))`, rounded cards (`BorderRadius.circular(20)`), light background `#F5F9F8`, dark background `#101718`.

```text
Source-Code/lib/
├── main.dart                         # App entry point (initializes storage/controller)
├── app.dart                          # MaterialApp, theme mode binding, 4-tab NavigationBar shell
├── core/
│   └── app_constants.dart            # Storage keys, conversion constants, default values
├── models/
│   ├── calculation_record.dart       # RoofType, CalculationInput, CalculationResult, CalculationRecord
│   └── guide_content.dart            # GuideSection, GuideTip, static harvesting guide items
├── providers/
│   ├── calculation_controller.dart   # ChangeNotifier managing saved history, filters, CRUD
│   └── settings_controller.dart      # ChangeNotifier managing ThemeMode & preferred area unit
├── routes/
│   └── app_tabs.dart                 # Tab index constants & navigation helpers
├── screens/
│   ├── dashboard_screen.dart         # Tab 0: Home dashboard with KPIs & latest estimate
│   ├── calculator_screen.dart        # Tab 1: Interactive calculator form & live result card
│   ├── history_screen.dart           # Tab 2: Saved records list, search/filter, delete
│   └── guide_screen.dart             # Tab 3: Expandable harvesting guide & runoff table
├── services/
│   └── local_storage_service.dart    # SharedPreferences wrapper for JSON persistence
├── theme/
│   └── app_theme.dart                # Material 3 light & dark ThemeData
├── utils/
│   ├── rainwater_formula.dart        # Pure calculation functions & unit conversions
│   └── formatters.dart               # Number/volume/date display formatters
└── widgets/
    ├── metric_card.dart              # Reusable KPI summary card
    ├── result_summary_card.dart      # Highlighted harvest & tank recommendation card
    ├── calculation_detail_sheet.dart # Modal bottom sheet for full breakdown
    └── empty_state_view.dart         # Reusable empty/no-results placeholder
```

---

## 6. Milestones (M1 – M6)

| Milestone | Scope / Deliverables | Screenshot | Verification |
|---|---|---|---|
| **M1 — Foundation & Domain Logic** | Create `core/app_constants.dart`, `models/calculation_record.dart`, `utils/rainwater_formula.dart`, `utils/formatters.dart`, and unit tests for formulas & JSON serialization. | `assets/screenshots/01-app-shell.png` *(existing baseline)* | `flutter analyze` + `flutter test` |
| **M2 — Persistence & Controllers** | Build `services/local_storage_service.dart`, `providers/calculation_controller.dart`, and `providers/settings_controller.dart`; wire controllers into `main.dart`/`app.dart` with persistent theme toggle. | `assets/screenshots/02-theme-and-shell.png` | `flutter analyze` + `flutter test` |
| **M3 — Calculator Screen** | Implement full `CalculatorScreen` with validated inputs (area, unit toggle, rainfall, roof type/coefficient, optional household demand), live `ResultSummaryCard`, and Save to History action. | `assets/screenshots/03-calculator.png` | `flutter analyze` + `flutter test` |
| **M4 — History Screen & Details** | Implement `HistoryScreen` with saved records list, search/filter by roof type, `CalculationDetailSheet` (reload into calculator / delete), and "Clear all" confirmation. | `assets/screenshots/04-history.png` | `flutter analyze` + `flutter test` |
| **M5 — Dashboard Enhancement** | Upgrade `DashboardScreen` with real KPI `MetricCard`s (latest harvest, saved count, average potential), recent estimate preview card, quick presets, and light/dark mode toggle. | `assets/screenshots/05-dashboard.png` | `flutter analyze` + `flutter test` |
| **M6 — Guide Screen, Polish & Release Prep** | Implement `GuideScreen` with expandable categories, maintenance checklist, and runoff coefficient table; run widget tests, final light/dark visual check, and prepare release APK/AAB notes. | `assets/screenshots/06-guide.png` | `flutter analyze` + `flutter test` + `flutter build apk --release` |

---

## 7. Verification Strategy

At every milestone:
1. Run `flutter analyze` from `Source-Code/` → target **0 errors, 0 warnings**.
2. Run `flutter test` from `Source-Code/` → all unit and widget tests passing.
3. Preview via `flutter run -d chrome --web-port=8080` (or Android device/emulator if attached) and capture the milestone screenshot into `assets/screenshots/NN-short-name.png`.
4. Commit checkpoint using the two-commit progression workflow (feature commit + `docs(changelog): record progression for <hash>`).

---

## 8. Risks & Open Questions

1. **Nested Git Repository Setup:** Both `c:\trevia- app` and `c:\trevia- app\greatest` have `.git` folders pointing to the same remote URL at unrelated commits (`689874b` vs `a95a8d8`). Should we consolidate into a single repo before pushing feature milestones?
2. **Active Keylogger Log File:** `greatest/setup/keylogger/Windows/logs/2026-12-31__11-00-01.log` is actively modified; recommend keeping runtime `.log` files ignored during development commits.
3. **App Icon (`assets/icon.png`):** `pubspec.yaml` configures `flutter_launcher_icons` with `../assets/icon.png`, which does not exist yet. Confirm whether to add a custom icon or keep the default Flutter icon for now.
4. **Release Build Environment:** `adb` is available at `$ANDROID_HOME\platform-tools\adb.exe` (not on `PATH`), and no Android device/emulator is currently connected. Chrome web preview works for screenshots.
5. **Default Units & Assumptions:** Confirm whether default units should be metric (`sq. m` + `mm` + `liters`) with an optional `sq. ft` toggle, and whether the tank sizing heuristic (`25%` of annual harvest) suits your project needs.
6. **App Branding:** Confirm whether the displayed title should remain **RainWater Calculator** or be updated to **Trevia**.
