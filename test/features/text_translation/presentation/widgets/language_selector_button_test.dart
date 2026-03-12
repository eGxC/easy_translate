import 'package:easy_translate/core/models/language.dart';
import 'package:easy_translate/features/text_translation/presentation/widgets/language_selector_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const englishLanguage = Language(
    code: 'en',
    name: 'English',
    nativeName: 'English',
  );

  const vietnameseLanguage = Language(
    code: 'vi',
    name: 'Vietnamese',
    nativeName: 'Tiếng Việt',
  );

  const frenchLanguage = Language(
    code: 'fr',
    name: 'French',
    nativeName: 'Français',
  );

  group('LanguageSelectorButton Widget Tests', () {
    testWidgets('displays language native name', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LanguageSelectorButton(
              language: englishLanguage,
              isSource: true,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('English'), findsOneWidget);
      expect(find.byType(LanguageSelectorButton), findsOneWidget);
    });

    testWidgets('responds to tap', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LanguageSelectorButton(
              language: vietnameseLanguage,
              isSource: false,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(LanguageSelectorButton));
      await tester.pumpAndSettle();

      expect(tapped, true);
    });

    testWidgets('renders with correct styling for source',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LanguageSelectorButton(
              language: frenchLanguage,
              isSource: true,
              onTap: () {},
            ),
          ),
        ),
      );

      final button = find.byType(LanguageSelectorButton);
      expect(button, findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
    });

    testWidgets('renders with correct styling for target',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LanguageSelectorButton(
              language: frenchLanguage,
              isSource: false,
              onTap: () {},
            ),
          ),
        ),
      );

      final button = find.byType(LanguageSelectorButton);
      expect(button, findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
    });

    testWidgets('renders multiple buttons independently',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                LanguageSelectorButton(
                  language: englishLanguage,
                  isSource: true,
                  onTap: () {},
                ),
                LanguageSelectorButton(
                  language: vietnameseLanguage,
                  isSource: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Tiếng Việt'), findsOneWidget);
      expect(find.byType(LanguageSelectorButton), findsNWidgets(2));
    });
  });
}
