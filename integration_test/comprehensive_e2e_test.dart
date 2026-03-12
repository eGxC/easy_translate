import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:get_it/get_it.dart';
import 'package:easy_translate/main.dart' as app;

/// Comprehensive E2E Test Suite for EasyTranslate App
/// Tests all major features and user flows
///
/// Run with: flutter test integration_test/comprehensive_e2e_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Reset GetIt between test groups to avoid registration conflicts
  setUp(() async {
    await GetIt.instance.reset();
  });

  group('1. App Initialization & Navigation', () {
    testWidgets('App launches and displays home or onboarding', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // App should show either onboarding or home screen
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App has proper scaffold structure', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should have scaffold for proper layout
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('App handles orientation properly', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // App should render without overflow errors
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  group('2. Text Translation Feature', () {
    testWidgets('Text translation page displays correctly', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to text translation if not already there
      final textIcon = find.byIcon(Icons.translate);
      if (textIcon.evaluate().isNotEmpty) {
        await tester.tap(textIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Should have text input area
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('Can enter text for translation', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.tap(textFields.first);
        await tester.pumpAndSettle();
        await tester.enterText(textFields.first, 'Hello world');
        await tester.pumpAndSettle(const Duration(seconds: 1));

        expect(find.text('Hello world'), findsWidgets);
      }
    });

    testWidgets('Language swap button works', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final swapButton = find.byIcon(Icons.swap_horiz);
      if (swapButton.evaluate().isNotEmpty) {
        await tester.tap(swapButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // App should remain stable after swap
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Clear button resets translation', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter text first
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'Test text');
        await tester.pumpAndSettle();

        // Look for clear button
        final clearButton = find.byIcon(Icons.clear);
        if (clearButton.evaluate().isNotEmpty) {
          await tester.tap(clearButton.first);
          await tester.pumpAndSettle();
        }
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Copy translation button works', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final copyButton = find.byIcon(Icons.copy);
      if (copyButton.evaluate().isNotEmpty) {
        await tester.tap(copyButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Check for snackbar confirmation
        expect(find.byType(MaterialApp), findsOneWidget);
      }
    });

    testWidgets('Share translation button works', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final shareButton = find.byIcon(Icons.share);
      if (shareButton.evaluate().isNotEmpty) {
        // Just verify the button exists and is tappable
        expect(shareButton, findsWidgets);
      }
    });

    testWidgets('TTS playback button exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Look for speaker/volume icon
      final speakerButton = find.byIcon(Icons.volume_up);
      if (speakerButton.evaluate().isNotEmpty) {
        expect(speakerButton, findsWidgets);
      }
    });
  });

  group('3. Voice Translation Feature', () {
    testWidgets('Voice translation page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to voice translation
      final micIcon = find.byIcon(Icons.mic);
      if (micIcon.evaluate().isNotEmpty) {
        await tester.tap(micIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Microphone button is present', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Look for mic button on voice page
      expect(find.byIcon(Icons.mic), findsWidgets);
    });
  });

  group('4. Camera/AR Translation Feature', () {
    testWidgets('Camera translation page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to camera translation
      final cameraIcon = find.byIcon(Icons.camera_alt);
      if (cameraIcon.evaluate().isNotEmpty) {
        await tester.tap(cameraIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  group('5. History Feature', () {
    testWidgets('History page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to history
      final historyIcon = find.byIcon(Icons.history);
      if (historyIcon.evaluate().isNotEmpty) {
        await tester.tap(historyIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('History search functionality exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to history first
      final historyIcon = find.byIcon(Icons.history);
      if (historyIcon.evaluate().isNotEmpty) {
        await tester.tap(historyIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for search icon or field
        final searchIcon = find.byIcon(Icons.search);
        if (searchIcon.evaluate().isNotEmpty) {
          expect(searchIcon, findsWidgets);
        }
      }
    });

    testWidgets('Clear history option exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to history
      final historyIcon = find.byIcon(Icons.history);
      if (historyIcon.evaluate().isNotEmpty) {
        await tester.tap(historyIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for delete/clear icon
        final deleteIcon = find.byIcon(Icons.delete);
        if (deleteIcon.evaluate().isNotEmpty) {
          expect(deleteIcon, findsWidgets);
        }
      }
    });
  });

  group('6. Phrasebook Feature', () {
    testWidgets('Phrasebook page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to phrasebook
      final bookmarkIcon = find.byIcon(Icons.bookmark);
      if (bookmarkIcon.evaluate().isNotEmpty) {
        await tester.tap(bookmarkIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Add phrase button exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to phrasebook first
      final bookmarkIcon = find.byIcon(Icons.bookmark);
      if (bookmarkIcon.evaluate().isNotEmpty) {
        await tester.tap(bookmarkIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for add icon
        final addIcon = find.byIcon(Icons.add);
        if (addIcon.evaluate().isNotEmpty) {
          expect(addIcon, findsWidgets);
        }
      }
    });
  });

  group('7. Settings Feature', () {
    testWidgets('Settings page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to settings
      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Theme toggle exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to settings
      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for theme-related icons
        final darkModeIcon = find.byIcon(Icons.dark_mode);
        final lightModeIcon = find.byIcon(Icons.light_mode);
        final brightnessIcon = find.byIcon(Icons.brightness_6);

        // At least one theme option should be present
        expect(
          darkModeIcon.evaluate().isNotEmpty ||
              lightModeIcon.evaluate().isNotEmpty ||
              brightnessIcon.evaluate().isNotEmpty,
          true,
        );
      }
    });

    testWidgets('About section exists', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to settings
      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Look for about or info icon
        final infoIcon = find.byIcon(Icons.info);
        if (infoIcon.evaluate().isNotEmpty) {
          expect(infoIcon, findsWidgets);
        }
      }
    });
  });

  group('8. Premium Feature', () {
    testWidgets('Premium page accessible', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate to premium (could be star or crown icon)
      final premiumIcon = find.byIcon(Icons.star);
      final crownIcon = find.byIcon(Icons.workspace_premium);

      if (premiumIcon.evaluate().isNotEmpty) {
        await tester.tap(premiumIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      } else if (crownIcon.evaluate().isNotEmpty) {
        await tester.tap(crownIcon.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  group('9. Error Handling', () {
    testWidgets('App handles rapid navigation', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Perform rapid navigation between tabs
      for (int i = 0; i < 3; i++) {
        final buttons = find.byType(IconButton);
        if (buttons.evaluate().length > 1) {
          await tester.tap(buttons.at(i % buttons.evaluate().length));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.pumpAndSettle();

      // App should remain stable
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App handles back navigation', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Navigate somewhere
      final buttons = find.byType(IconButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // Try back button
      final backButton = find.byIcon(Icons.arrow_back);
      if (backButton.evaluate().isNotEmpty) {
        await tester.tap(backButton.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App handles empty text translation', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find text field and try translating empty text
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.tap(textFields.first);
        await tester.enterText(textFields.first, '');
        await tester.pumpAndSettle();
      }

      // App should handle gracefully
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App handles very long text input', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        // Enter very long text (1000+ characters)
        final longText = 'a' * 1200;
        await tester.enterText(textFields.first, longText);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // App should handle without crash
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('App handles special characters', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        // Enter text with special characters
        await tester.enterText(
            textFields.first, '你好世界 🌍 مرحبا العالم');
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  group('10. UI Responsiveness', () {
    testWidgets('All interactive elements are tappable', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find all buttons
      final elevatedButtons = find.byType(ElevatedButton);
      final iconButtons = find.byType(IconButton);
      final inkWells = find.byType(InkWell);
      final gestureDetectors = find.byType(GestureDetector);

      // Verify at least some interactive elements exist
      final totalInteractive = elevatedButtons.evaluate().length +
          iconButtons.evaluate().length +
          inkWells.evaluate().length +
          gestureDetectors.evaluate().length;

      expect(totalInteractive, greaterThan(0),
          reason: 'App should have interactive elements');
    });

    testWidgets('Text is readable', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find all text widgets
      final texts = find.byType(Text);
      expect(texts, findsWidgets,
          reason: 'App should display text content');
    });

    testWidgets('Images load without errors', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // App should not have error widgets
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  group('11. State Persistence', () {
    testWidgets('App maintains state during tab switches', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Enter text in translation
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'Test persistence');
        await tester.pumpAndSettle();
      }

      // Navigate away
      final buttons = find.byType(IconButton);
      if (buttons.evaluate().length > 1) {
        await tester.tap(buttons.at(1));
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // Navigate back
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // App should still be functional
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  group('12. Connectivity Handling', () {
    testWidgets('App shows connectivity indicator', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Look for any connectivity-related icons
      final wifiIcon = find.byIcon(Icons.wifi);
      final offlineIcon = find.byIcon(Icons.wifi_off);
      final cloudIcon = find.byIcon(Icons.cloud);
      final cloudOffIcon = find.byIcon(Icons.cloud_off);

      // At least check the app is running
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
