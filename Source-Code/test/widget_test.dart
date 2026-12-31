import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/plantation_record.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:rainwater_calculator/widgets/app_state_views.dart';

void main() {
  testWidgets('Splash transitions to onboarding and then 5-tab app shell', (
    tester,
  ) async {
    await tester.pumpWidget(
      const RainWaterApp(splashDuration: Duration(milliseconds: 100)),
    );

    // Branded splash screen appears first.
    expect(find.text('TREVIA'), findsOneWidget);
    expect(find.text('Smart Rainwater Harvesting Planner'), findsOneWidget);

    // Advance past splash delay into onboarding.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.text('Measure Your Roof'), findsOneWidget);

    // Skip onboarding into main 5-tab shell.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Dashboard renders stats, events, members, and activities', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    expect(find.text('Planting Statistics'), findsOneWidget);
    expect(find.text('1,248'), findsOneWidget);
    expect(find.text('Upcoming Events'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Active Members'), 300);
    expect(find.text('Active Members'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Recent Activities'), 300);
    expect(find.text('Recent Activities'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between all 5 tabs', (tester) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));

    await tester.tap(find.text('Trees'));
    await tester.pumpAndSettle();
    expect(find.text('Tree Catalogue'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Plantation Events'), findsOneWidget);

    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('TREVIA Community'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('TREVIA Member'), findsOneWidget);
  });

  testWidgets('Tree catalogue supports search and category filtering', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Trees'));
    await tester.pumpAndSettle();

    expect(find.text('Neem'), findsOneWidget);

    // Filter by category chip.
    await tester.tap(find.widgetWithText(FilterChip, 'Fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Neem'), findsNothing);

    // Search narrows down further.
    await tester.enterText(find.byType(TextField), 'Mango');
    await tester.pumpAndSettle();
    expect(find.text('1 species found'), findsOneWidget);
  });

  testWidgets('Tree detail screen shows benefits, instructions, and favourites',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Trees'));
    await tester.pumpAndSettle();

    // Open Neem detail screen.
    await tester.tap(find.text('Neem'));
    await tester.pumpAndSettle();
    expect(find.text('Benefits'), findsOneWidget);
    expect(find.text('Planting Instructions'), findsOneWidget);
    expect(find.text('Favourite'), findsOneWidget);
    expect(find.text('Add to Plan'), findsOneWidget);

    // Toggle favourite, add to planting plan, and increment quantity.
    await tester.tap(find.text('Favourite'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Add to Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Favourites & Planting List screen and verify saved state.
    await tester.tap(find.byTooltip('Favourites & Planting List'));
    await tester.pumpAndSettle();
    expect(find.text('Total Saplings'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('Neem'), findsOneWidget);

    await tester.tap(find.text('Favourites (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Neem'), findsOneWidget);
  });

  testWidgets('Plantation records form saves and displays records', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Trees'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Plantation Records'));
    await tester.pumpAndSettle();
    expect(find.text('No plantation records yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Record'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity'),
      '5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'North Campus Zone',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Height (cm) — optional'),
      '85',
    );
    await tester.ensureVisible(find.text('Save Record'));
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();

    expect(find.text('Neem (5)'), findsOneWidget);
    expect(find.text('North Campus Zone'), findsOneWidget);
    expect(find.text('Height: 85 cm'), findsOneWidget);

    // Search filters records cleanly.
    await tester.enterText(
      find.widgetWithText(TextField, 'Search by species, location, or notes...'),
      'North Campus',
    );
    await tester.pumpAndSettle();
    expect(find.text('Neem (5)'), findsOneWidget);

    // Edit existing record.
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Plantation Record'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'East Park Gate',
    );
    await tester.ensureVisible(find.text('Update Record'));
    await tester.tap(find.text('Update Record'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('East Park Gate'), findsOneWidget);

    // Delete record with confirmation.
    await tester.tap(find.byTooltip('Delete record'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No plantation records yet'), findsOneWidget);
  });

  testWidgets('Events screen filters upcoming, ongoing, and completed events', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    expect(find.text('Plantation Events'), findsOneWidget);
    expect(find.text('East Park Sapling Drive'), findsOneWidget);

    // Filter to ongoing events.
    await tester.tap(find.widgetWithText(FilterChip, 'Ongoing'));
    await tester.pumpAndSettle();
    expect(find.text('North Campus Drip Setup'), findsOneWidget);
    expect(find.text('East Park Sapling Drive'), findsNothing);

    // Register for live ongoing event.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Register').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Participant name'),
      'Riya Verma',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone'),
      'riya@trevia.org',
    );
    await tester.ensureVisible(find.text('Confirm Registration'));
    await tester.tap(find.text('Confirm Registration'));
    await tester.pumpAndSettle();
    expect(find.text('Registered'), findsWidgets);

    // Filter to completed events.
    await tester.tap(find.widgetWithText(FilterChip, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Lakefront Canopy Drive'), findsOneWidget);
    expect(find.text('North Campus Drip Setup'), findsNothing);

    // Open event detail sheet.
    await tester.tap(find.text('Lakefront Canopy Drive'));
    await tester.pumpAndSettle();
    expect(find.text('Organizer: Ananya Nair'), findsOneWidget);
  });

  testWidgets('Events screen supports creating, editing, and deleting events', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    // Create a new event.
    await tester.tap(find.byTooltip('Add Event'));
    await tester.pumpAndSettle();
    expect(find.text('Create Event'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Event title'),
      'West Meadow Planting',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date'),
      'Mon, 18 Jan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Time'),
      '7:00 AM – 9:30 AM',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'West Meadow Park',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Organizer'),
      'Divya Menon',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create Event'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Event'));
    await tester.pumpAndSettle();

    expect(find.text('West Meadow Planting'), findsOneWidget);
    expect(find.text('West Meadow Park'), findsOneWidget);

    // Edit the created event.
    await tester.tap(find.byTooltip('Edit event').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Event'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'South Ridge Park',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Update Event'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Update Event'));
    await tester.pumpAndSettle();

    expect(find.text('South Ridge Park'), findsOneWidget);

    // Delete the created event with confirmation.
    await tester.tap(find.byTooltip('Delete event').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('West Meadow Planting'), findsNothing);
  });

  testWidgets(
      'Events screen handles registration, duplicate blocking, and withdrawal',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    // Open pre-seeded registered event details.
    await tester.tap(find.text('East Park Sapling Drive'));
    await tester.pumpAndSettle();
    expect(find.text('Registered Participants (1)'), findsOneWidget);
    expect(find.text('TREVIA Member'), findsOneWidget);

    // Attempt duplicate registration with different casing & whitespace.
    await tester.ensureVisible(find.text('Register Participant'));
    await tester.tap(find.text('Register Participant'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Participant name'),
      'Duplicate User',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone'),
      '  MEMBER@TREVIA.APP  ',
    );
    await tester.ensureVisible(find.text('Confirm Registration'));
    await tester.tap(find.text('Confirm Registration'));
    await tester.pumpAndSettle();
    expect(
      find.text('Already registered with this email or phone'),
      findsOneWidget,
    );

    // Register with a unique contact.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Participant name'),
      'Divya Menon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone'),
      'divya@trevia.org',
    );
    await tester.ensureVisible(find.text('Confirm Registration'));
    await tester.tap(find.text('Confirm Registration'));
    await tester.pumpAndSettle();
    expect(
      find.text('33 / 50 volunteers joined'),
      findsOneWidget,
    );

    // Withdraw Divya Menon from details sheet.
    await tester.tap(find.text('East Park Sapling Drive'));
    await tester.pumpAndSettle();
    expect(find.text('Registered Participants (2)'), findsOneWidget);
    await tester.ensureVisible(find.text('Withdraw').first);
    await tester.tap(find.text('Withdraw').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Withdraw'));
    await tester.pumpAndSettle();
    expect(
      find.text('32 / 50 volunteers joined'),
      findsOneWidget,
    );
  });

  testWidgets('Community feed filters posts, publishes updates, and likes', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();

    expect(find.text('TREVIA Community'), findsOneWidget);
    expect(
      find.text('East Park Sapling Drive — Volunteer Check-in'),
      findsOneWidget,
    );

    // Filter to Activity posts only.
    await tester.tap(find.widgetWithText(FilterChip, 'Activity'));
    await tester.pumpAndSettle();
    expect(
      find.text('45 Neem Saplings Planted in North Campus'),
      findsOneWidget,
    );
    expect(
      find.text('East Park Sapling Drive — Volunteer Check-in'),
      findsNothing,
    );

    // Clear filters and publish a new offline update.
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New Post'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Headline'),
      'West Park Mulching Done',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Update details'),
      'Completed organic mulching around 30 saplings today.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location (optional)'),
      'West Park',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saplings (optional)'),
      '30',
    );
    await tester.ensureVisible(find.text('Publish Post'));
    await tester.tap(find.text('Publish Post'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Activity'));
    await tester.pumpAndSettle();
    expect(find.text('West Park Mulching Done'), findsOneWidget);
    expect(find.text('30 saplings'), findsOneWidget);

    // Wait for publish SnackBar to dismiss, then toggle like on the new post.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0').first);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('Growth tracking manages all 5 tree statuses', (tester) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.tap(find.text('Trees'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Growth Tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Growth Tracking'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Newly Planted'), findsOneWidget);
    expect(find.text('Growing'), findsOneWidget);
    expect(find.text('Healthy'), findsOneWidget);
    expect(find.text('Needs Attention'), findsOneWidget);

    // Add a tracked tree starting at Planned.
    await tester.tap(find.byTooltip('Add Tracked Tree'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'South Garden Block',
    );
    await tester.ensureVisible(find.text('Start Tracking'));
    await tester.tap(find.text('Start Tracking'));
    await tester.pumpAndSettle();
    expect(find.text('Neem (1)'), findsOneWidget);

    // Update status to Needs Attention with notes.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Status'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Needs Attention'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Observation notes — optional'),
      'Needs extra watering',
    );
    await tester.ensureVisible(find.text('Save Update'));
    await tester.tap(find.text('Save Update'));
    await tester.pumpAndSettle();

    expect(find.text('Needs extra watering'), findsOneWidget);
    expect(find.textContaining('1 need attention'), findsOneWidget);

    // Update status to Healthy and verify filter chip.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Status'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Healthy'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Update'));
    await tester.tap(find.text('Save Update'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 healthy'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Healthy'));
    await tester.pumpAndSettle();
    expect(find.text('Neem (1)'), findsOneWidget);
  });

  testWidgets('Statistics screen renders totals and charts from saved data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    await storage.savePlantationRecords([
      PlantationRecord(
        id: 'stat-1',
        speciesName: 'Neem',
        quantity: 6,
        plantedDate: DateTime.now(),
        location: 'East Park',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.healthy,
      ),
      PlantationRecord(
        id: 'stat-2',
        speciesName: 'Mango',
        quantity: 4,
        plantedDate: DateTime.now(),
        location: 'South Garden',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.growing,
      ),
    ]);

    await tester.pumpWidget(RainWaterApp(storage: storage, skipIntro: true));
    await tester.tap(find.byTooltip('Statistics & Charts'));
    await tester.pumpAndSettle();

    expect(find.text('Statistics & Charts'), findsOneWidget);
    expect(find.text('Planting Totals'), findsOneWidget);
    expect(find.text('10'), findsWidgets);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('Tree Health Breakdown'), findsOneWidget);
    final statsScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Monthly Progress'),
      300,
      scrollable: statsScroll,
    );
    expect(find.text('Monthly Progress'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Top Species'),
      300,
      scrollable: statsScroll,
    );
    expect(find.text('Top Species'), findsOneWidget);
  });

  testWidgets('Profile screen displays stats, achievements, and edits profile',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    await storage.savePlantationRecords([
      PlantationRecord(
        id: 'prof-1',
        speciesName: 'Neem',
        quantity: 12,
        plantedDate: DateTime.now(),
        location: 'North Zone',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.healthy,
      ),
    ]);

    await tester.pumpWidget(RainWaterApp(storage: storage, skipIntro: true));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('TREVIA Member'), findsOneWidget);
    expect(find.text('Planting Totals'), findsOneWidget);
    expect(find.text('12'), findsWidgets);

    // Edit profile and verify updated name & location.
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Aarav Sharma',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Chennai, IN',
    );
    await tester.ensureVisible(find.text('Save Profile'));
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Chennai, IN'), findsOneWidget);

    // Scroll down to verify Achievements section and unlocked badges.
    final profileScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('First Sapling'),
      300,
      scrollable: profileScroll,
    );
    expect(find.text('First Sapling'), findsOneWidget);
    expect(find.text('Unlocked'), findsWidgets);
  });

  testWidgets(
      'Settings screen updates theme, notifications, language, and shows about info',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();

    await tester.pumpWidget(RainWaterApp(storage: storage, skipIntro: true));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & About'));
    await tester.pumpAndSettle();

    expect(find.text('Settings & About'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    // Switch theme to Dark.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(storage.loadThemeMode(), ThemeMode.dark);

    // Scroll to Language & select Tamil.
    final settingsScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('App Language'),
      300,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.text('App Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pumpAndSettle();
    expect(find.text('தமிழ் (Tamil)'), findsOneWidget);

    // Scroll to Privacy & About sections.
    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      300,
      scrollable: settingsScroll,
    );
    expect(find.text('Privacy Policy'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1.0.0'),
      300,
      scrollable: settingsScroll,
    );
    expect(find.text('1.0.0'), findsOneWidget);
  });

  testWidgets('Export & Backup screen generates CSV, PDF, and local backup', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    await storage.savePlantationRecords([
      PlantationRecord(
        id: 'exp-1',
        speciesName: 'Neem',
        quantity: 3,
        plantedDate: DateTime.now(),
        location: 'East Park',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.healthy,
      ),
    ]);

    await tester.pumpWidget(RainWaterApp(storage: storage, skipIntro: true));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings & About'));
    await tester.pumpAndSettle();

    final settingsScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Export & Backup'),
      300,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.text('Export & Backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export & Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Export & Backup'), findsOneWidget);
    expect(find.text('Export as CSV'), findsOneWidget);
    expect(find.text('Export as PDF Report'), findsOneWidget);

    // Generate CSV preview sheet.
    await tester.tap(find.widgetWithText(FilledButton, 'Export'));
    await tester.pumpAndSettle();
    expect(find.text('CSV Export Ready'), findsOneWidget);
    await tester.tap(find.text('Copy CSV'));
    await tester.pumpAndSettle();

    // Generate PDF report.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Generate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('trevia-plantation-report.pdf'), findsWidgets);

    // Create safe local backup snapshot.
    await tester.ensureVisible(find.text('Create Backup Snapshot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Backup Snapshot'));
    await tester.pumpAndSettle();
    expect(find.text('Restore Snapshot'), findsOneWidget);
  });

  testWidgets('UI polish state views support accessibility, loading, and retry',
      (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppLoadingView(message: 'Loading your trees...'),
        ),
      ),
    );
    expect(find.text('Loading your trees...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorView(
            title: 'Sync failed',
            message: 'Please retry loading local records.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('Sync failed'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(retried, isTrue);
  });

  testWidgets('Dashboard adapts cleanly inside ResponsiveBody on wide screens',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    await tester.pumpAndSettle();

    expect(find.byType(ResponsiveBody), findsOneWidget);
    expect(find.text('Planting Statistics'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
