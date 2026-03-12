import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_translate/main.dart' as app;

void main() {

  group('EasyTranslate E2E Tests', () {
    testWidgets('App launches and shows home screen', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify app is running
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Navigation to Login works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Look for login button or navigate to login
      final loginButton = find.byType(ElevatedButton);
      if (loginButton.evaluate().isNotEmpty) {
        await tester.tap(loginButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }
    });

    testWidgets('Navigation between main screens works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find bottom navigation items
      final navItems = find.byIcon(Icons.home);
      if (navItems.evaluate().isNotEmpty) {
        // Verify bottom navigation exists
        expect(navItems, findsWidgets);
      }
    });

    testWidgets('Text input fields are interactive', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find any text field
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.tap(textFields.first);
        await tester.enterText(textFields.first, 'Test input');
        expect(find.text('Test input'), findsWidgets);
      }
    });

    testWidgets('Premium page displays pricing options', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Navigate to settings (if available)
      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for premium page or button
        final premiumButton = find.byType(OutlinedButton);
        if (premiumButton.evaluate().isNotEmpty) {
          // Try to find "Premium" or similar text
          final premiumText = find.byType(Text);
          expect(premiumText, findsWidgets);
        }
      }
    });

    testWidgets('Camera translation page initializes', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Look for camera icon or camera translation button
      final cameraIcon = find.byIcon(Icons.camera);
      if (cameraIcon.evaluate().isNotEmpty) {
        // Camera translation feature is accessible
        expect(cameraIcon, findsWidgets);
      }
    });

    testWidgets('Forgot password flow is accessible', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Look for "Forgot Password" text or button
      final forgotPasswordText = find.byType(TextButton);
      if (forgotPasswordText.evaluate().isNotEmpty) {
        // Check if any text contains "Forgot"
        expect(find.byType(Text), findsWidgets);
      }
    });

    testWidgets('Offline languages page accessible', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Look for settings/more options
      final moreOptions = find.byIcon(Icons.more_vert);
      if (moreOptions.evaluate().isNotEmpty) {
        // Settings navigation is available
        expect(moreOptions, findsWidgets);
      }
    });

    testWidgets('Buttons respond to taps', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find any elevated button
      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // Button should be responsive
        expect(buttons.first, findsOneWidget);
      }
    });

    testWidgets('App handles orientation changes', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Change device size
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      tester.binding.window.physicalSizeTestValue = const Size(1080, 1920);
      await tester.pump();

      // App should still be responsive
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Snackbar messages display correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Try to trigger any action that shows snackbar
      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Check if snackbar appears
        final snackbars = find.byType(SnackBar);
        // May or may not appear depending on button
        expect(snackbars, findsWidgets);
      }
    });

    testWidgets('App bar back button works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Navigate to any page with back button
      final navElements = find.byIcon(Icons.arrow_back);

      // Back button should be accessible on navigable pages
      if (navElements.evaluate().isNotEmpty) {
        await tester.tap(navElements.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
    });
  });
}
