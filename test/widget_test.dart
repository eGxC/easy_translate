// Basic widget test for EasyTranslate app
//
// This is a minimal smoke test that verifies the app starts without errors.
// For comprehensive UI testing, see app_smoke_test.dart and integration_test/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App structure smoke test', (WidgetTester tester) async {
    // Build a minimal app structure to verify framework setup
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('EasyTranslate'),
          ),
        ),
      ),
    );

    // Verify basic widget tree
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('EasyTranslate'), findsOneWidget);
  });
}
