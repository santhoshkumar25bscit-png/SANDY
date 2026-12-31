import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Welcome screen navigates through auth to app shell', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('Welcome to FreshAid'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Create FreshAid Account'), findsOneWidget);
    expect(find.text('Complete Registration'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Continue as Guest'), findsOneWidget);
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Quick First Aid & Care Hub'), findsOneWidget);
    expect(find.byTooltip('Search Donations'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Donate Aid'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Donate Aid'));
    await tester.pumpAndSettle();

    expect(find.text('Donation Categories'), findsOneWidget);
    expect(find.text('Fresh Produce & Meals'), findsOneWidget);
    expect(find.text('New Donation'), findsOneWidget);

    await tester.tap(find.text('New Donation'));
    await tester.pumpAndSettle();

    expect(find.text('Donate Supplies'), findsOneWidget);
    expect(find.text('Submit Donation'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Food Donations'));
    await tester.pumpAndSettle();

    expect(find.text('Food Donation Management'), findsOneWidget);
    expect(find.text('Add Donation'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medicine Aid'));
    await tester.pumpAndSettle();

    expect(find.text('Medicine Donation Management'), findsOneWidget);
    expect(find.text('Add Medicine'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Donation Expiry Tracker'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Track Item'), findsOneWidget);
    expect(find.text('Expired'), findsWidgets);

    await tester.tap(find.text('Expired').first);
    await tester.pumpAndSettle();

    expect(find.text('Expired Donations'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Expiry Alerts'));
    await tester.pumpAndSettle();

    expect(find.text('Expiry Alerts'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency Request'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Requests'), findsOneWidget);
    expect(find.text('Post Request'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Available Aid'));
    await tester.pumpAndSettle();

    expect(find.text('Available Donations'), findsOneWidget);
    expect(find.text('Fresh Vegetable & Grain Packs'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('FreshAid Profile'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });
}
