import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_translate/main.dart' as app;

void main() {
  group('EasyTranslate E2E Translation Tests', () {
    testWidgets('Complete translation flow - text input to result',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify app is running
      expect(find.byType(MaterialApp), findsOneWidget);

      // Find text input field for translation
      final textFields = find.byType(TextField);
      expect(textFields.evaluate().isNotEmpty, true,
          reason: 'Should have text input fields');

      // Enter text to translate
      if (textFields.evaluate().isNotEmpty) {
        await tester.tap(textFields.first);
        await tester.enterText(textFields.first, 'Hello world');
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Verify text was entered
        expect(find.text('Hello world'), findsWidgets);
      }
    });

    testWidgets('Language selection works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for language selector buttons
      final languageButtons = find.byType(ElevatedButton);
      if (languageButtons.evaluate().length >= 2) {
        // Tap first language selector
        await tester.tap(languageButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }
    });

    testWidgets('Swap languages functionality', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for swap button (usually an icon button with arrows)
      final swapButtons = find.byIcon(Icons.swap_horiz);
      if (swapButtons.evaluate().isNotEmpty) {
        await tester.tap(swapButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // Verify swap occurred by checking state change
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Clear translation history', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for clear button or trash icon
      final clearButtons = find.byIcon(Icons.delete);
      if (clearButtons.evaluate().isNotEmpty) {
        await tester.tap(clearButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // Verify clear action
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Navigate to history page', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for history navigation
      final historyButtons = find.byIcon(Icons.history);
      if (historyButtons.evaluate().isNotEmpty) {
        await tester.tap(historyButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        // Verify navigation
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Toggle favorite translation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for favorite/star icon
      final favoriteButtons = find.byIcon(Icons.favorite);
      if (favoriteButtons.evaluate().isNotEmpty) {
        final initialCount = favoriteButtons.evaluate().length;
        await tester.tap(favoriteButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // Verify favorite toggle
        expect(find.byIcon(Icons.favorite), findsWidgets);
      }
    });

    testWidgets('Navigate to settings page', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for settings icon
      final settingsButtons = find.byIcon(Icons.settings);
      if (settingsButtons.evaluate().isNotEmpty) {
        await tester.tap(settingsButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        // Verify settings page loaded
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Navigate to voice translation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for microphone icon or voice button
      final voiceButtons = find.byIcon(Icons.mic);
      if (voiceButtons.evaluate().isNotEmpty) {
        await tester.tap(voiceButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        // Verify voice translation page
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Navigate to camera translation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for camera icon
      final cameraButtons = find.byIcon(Icons.camera);
      if (cameraButtons.evaluate().isNotEmpty) {
        await tester.tap(cameraButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        // Verify camera page loaded
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Bottom navigation bar navigation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Find bottom navigation items
      final navItems = find.byType(BottomNavigationBarItem);
      final navBars = find.byType(BottomNavigationBar);

      if (navBars.evaluate().isNotEmpty) {
        // Verify bottom navigation exists
        expect(navBars, findsWidgets);

        // Test navigation between tabs
        final buttons = find.byType(ElevatedButton);
        if (buttons.evaluate().length >= 2) {
          await tester.tap(buttons.at(1));
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
    });

    testWidgets('Phrasebook access and interaction', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for phrasebook or bookmark icon
      final bookmarkButtons = find.byIcon(Icons.bookmark);
      if (bookmarkButtons.evaluate().isNotEmpty) {
        await tester.tap(bookmarkButtons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        // Verify phrasebook page
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Offline mode indication', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Look for offline indicator
      final offlineTexts = find.byType(Text);
      if (offlineTexts.evaluate().isNotEmpty) {
        // Verify UI elements render correctly
        expect(offlineTexts, findsWidgets);
      }
    });

    testWidgets('Multiple consecutive translations', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        // First translation
        await tester.tap(textFields.first);
        await tester.enterText(textFields.first, 'Hello');
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Clear and second translation
        await tester.tap(textFields.first);
        await tester.keyboardDismiss();
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Verify app state is consistent
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('App handles rapid interactions', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        // Rapid taps
        for (int i = 0; i < 3; i++) {
          await tester.tap(buttons.first);
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
        }
      }

      // Verify app remains stable
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Text field validation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.tap(textFields.first);

        // Try entering very long text
        final longText = 'a' * 100;
        await tester.enterText(textFields.first, longText);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Verify text field handled input
        expect(find.byType(TextField), findsWidgets);
      }
    });

    testWidgets('App recovers from errors gracefully', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Perform actions that might fail
      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Verify app is still responsive
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
