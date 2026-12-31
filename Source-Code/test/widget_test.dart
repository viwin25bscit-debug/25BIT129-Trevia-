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
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  testWidgets('App shell renders navigation when intro is skipped', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp(skipIntro: true));
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
