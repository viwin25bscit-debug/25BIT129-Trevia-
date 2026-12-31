import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Splash transitions to onboarding and then app shell', (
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

    // Skip onboarding into main shell.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('TREVIA'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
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
}
