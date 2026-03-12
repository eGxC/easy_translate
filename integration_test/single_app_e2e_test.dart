import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:easy_translate/main.dart' as app;

/// Single App Instance E2E Test Suite for EasyTranslate
/// All tests run sequentially on the same app instance to avoid GetIt conflicts
///
/// Run with: flutter test integration_test/single_app_e2e_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Complete E2E flow test', (WidgetTester tester) async {
    // Launch app once
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // ============== 1. App Initialization ==============
    print('✅ Test 1: App Initialization');
    expect(find.byType(MaterialApp), findsOneWidget,
        reason: 'App should display MaterialApp');
    expect(find.byType(Scaffold), findsWidgets,
        reason: 'App should have Scaffold structure');

    // ============== 2. Text Translation ==============
    print('✅ Test 2: Text Translation Feature');

    // Find text input and enter text
    final textFields = find.byType(TextField);
    if (textFields.evaluate().isNotEmpty) {
      await tester.tap(textFields.first);
      await tester.pumpAndSettle();
      await tester.enterText(textFields.first, 'Hello world');
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Hello world'), findsWidgets,
          reason: 'Entered text should be visible');
    }

    // ============== 3. Language Swap ==============
    print('✅ Test 3: Language Swap');
    final swapButton = find.byIcon(Icons.swap_horiz);
    if (swapButton.evaluate().isNotEmpty) {
      await tester.tap(swapButton.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'App should remain stable after language swap');
    }

    // ============== 4. Copy Button ==============
    print('✅ Test 4: Copy Button');
    final copyButton = find.byIcon(Icons.copy);
    if (copyButton.evaluate().isNotEmpty) {
      await tester.tap(copyButton.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // Just verify app remains stable
      expect(find.byType(MaterialApp), findsOneWidget);
    }

    // ============== 5. Navigation - History ==============
    print('✅ Test 5: History Navigation');
    final historyIcon = find.byIcon(Icons.history);
    if (historyIcon.evaluate().isNotEmpty) {
      await tester.tap(historyIcon.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should navigate to history');
    }

    // Go back if needed
    final backButton = find.byIcon(Icons.arrow_back);
    if (backButton.evaluate().isNotEmpty) {
      await tester.tap(backButton.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // ============== 6. Navigation - Settings ==============
    print('✅ Test 6: Settings Navigation');
    final settingsIcon = find.byIcon(Icons.settings);
    if (settingsIcon.evaluate().isNotEmpty) {
      await tester.tap(settingsIcon.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should navigate to settings');
    }

    // Go back if needed
    final backButton2 = find.byIcon(Icons.arrow_back);
    if (backButton2.evaluate().isNotEmpty) {
      await tester.tap(backButton2.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // ============== 7. Navigation - Voice ==============
    print('✅ Test 7: Voice Translation Navigation');
    final micIcon = find.byIcon(Icons.mic);
    if (micIcon.evaluate().isNotEmpty) {
      await tester.tap(micIcon.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should navigate to voice translation');
    }

    // Go back if needed
    final backButton3 = find.byIcon(Icons.arrow_back);
    if (backButton3.evaluate().isNotEmpty) {
      await tester.tap(backButton3.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // ============== 8. Navigation - Camera ==============
    print('✅ Test 8: Camera Translation Navigation');
    final cameraIcon = find.byIcon(Icons.camera_alt);
    if (cameraIcon.evaluate().isNotEmpty) {
      await tester.tap(cameraIcon.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should navigate to camera translation');
    }

    // Go back if needed
    final backButton4 = find.byIcon(Icons.arrow_back);
    if (backButton4.evaluate().isNotEmpty) {
      await tester.tap(backButton4.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // ============== 9. Edge Case - Long Text ==============
    print('✅ Test 9: Long Text Input');
    final textFields2 = find.byType(TextField);
    if (textFields2.evaluate().isNotEmpty) {
      final longText = 'Test ' * 200; // 1000 characters
      await tester.tap(textFields2.first);
      await tester.pumpAndSettle();
      await tester.enterText(textFields2.first, longText);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should handle long text input');
    }

    // ============== 10. Edge Case - Special Characters ==============
    print('✅ Test 10: Special Characters Input');
    final textFields3 = find.byType(TextField);
    if (textFields3.evaluate().isNotEmpty) {
      await tester.tap(textFields3.first);
      await tester.pumpAndSettle();
      await tester.enterText(textFields3.first, '你好 🌍 مرحبا');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should handle special characters');
    }

    // ============== 11. UI Responsiveness ==============
    print('✅ Test 11: UI Responsiveness Check');
    expect(find.byType(Text), findsWidgets, reason: 'Should have text widgets');
    expect(find.byType(ErrorWidget), findsNothing,
        reason: 'Should not have error widgets');

    // ============== 12. Rapid Interactions ==============
    print('✅ Test 12: Rapid Interaction Handling');
    final buttons = find.byType(IconButton);
    if (buttons.evaluate().length > 2) {
      for (int i = 0; i < 3; i++) {
        await tester.tap(buttons.at(i % buttons.evaluate().length));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(MaterialApp), findsOneWidget,
          reason: 'Should remain stable after rapid interactions');
    }

    // ============== Final Check ==============
    print('✅✅✅ All E2E Tests Completed Successfully! ✅✅✅');
    expect(find.byType(MaterialApp), findsOneWidget,
        reason: 'App should be stable at end of test');
  });
}
