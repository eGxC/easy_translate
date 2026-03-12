# EasyTranslate Testing Guide

## Overview

This document provides comprehensive guidelines for writing and running unit tests, widget tests, and E2E tests for the EasyTranslate application.

## Table of Contents

1. [Testing Setup](#testing-setup)
2. [Unit Tests](#unit-tests)
3. [Widget Tests](#widget-tests)
4. [BLoC Tests](#bloc-tests)
5. [E2E Tests](#e2e-tests)
6. [Running Tests](#running-tests)
7. [Test Coverage](#test-coverage)
8. [Best Practices](#best-practices)

## Testing Setup

### Dependencies

All necessary testing dependencies have been added to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^4.4.4
  mocktail: ^1.0.0
  bloc_test: ^9.1.0
  fake_async: ^1.3.1
  test: ^1.25.2
  build_runner: ^2.4.14
  injectable_generator: ^2.6.2
  json_serializable: ^6.8.0
```

### Project Structure

```
test/
├── features/
│   ├── text_translation/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── translation_remote_datasource_test.dart
│   │   │   └── repositories/
│   │   │       └── translation_repository_impl_test.dart
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── translate_text_test.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── translation_bloc_test.dart
│   │       └── widgets/
│   │           └── language_selector_button_test.dart
│   └── [other features]/
├── helpers/
│   └── test_helper.dart
└── widget_test.dart

integration_test/
├── app_test.dart
└── e2e_translation_test.dart
```

## Unit Tests

### What are Unit Tests?

Unit tests verify individual functions, classes, and methods in isolation. They are fast, focused, and test specific functionality.

### Structure

Unit tests follow the AAA pattern:
- **Arrange**: Set up test data and mock dependencies
- **Act**: Execute the code being tested
- **Assert**: Verify the results

### Example: UseCase Test

```dart
import 'package:dartz/dartz.dart';
import 'package:easy_translate/features/text_translation/domain/entities/translation.dart';
import 'package:easy_translate/features/text_translation/domain/usecases/translate_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

void main() {
  late TranslateText usecase;
  late MockTranslationRepository mockRepository;

  setUp(() {
    mockRepository = MockTranslationRepository();
    usecase = TranslateText(mockRepository);
  });

  group('TranslateText UseCase', () {
    test('should return Translation when successful', () async {
      // Arrange
      final tTranslation = Translation(...);
      when(mockRepository.translateText(...))
          .thenAnswer((_) async => Right(tTranslation));

      // Act
      final result = await usecase(tParams);

      // Assert
      expect(result, Right(tTranslation));
      verify(mockRepository.translateText(...)).called(1);
    });

    test('should return ValidationFailure for empty text', () async {
      // Arrange
      final emptyParams = TranslateTextParams(text: '', ...);

      // Act
      final result = await usecase(emptyParams);

      // Assert
      expect(result, isA<Left>());
      verifyZeroInteractions(mockRepository);
    });
  });
}
```

### Testing Data Layer (Repositories & DataSources)

#### Repository Tests

Repository tests should:
- Mock data sources
- Test successful paths
- Test error handling
- Test exception mapping

```dart
test('should return Translation when remote call succeeds', () async {
  // Arrange
  when(mockRemoteDataSource.translateText(...))
      .thenAnswer((_) async => tTranslationModel);
  when(mockLocalDataSource.saveTranslation(any))
      .thenAnswer((_) async => null);

  // Act
  final result = await repository.translateText(...);

  // Assert
  expect(result, Right(tTranslationModel));
  verify(mockRemoteDataSource.translateText(...)).called(1);
  verify(mockLocalDataSource.saveTranslation(tTranslationModel)).called(1);
});

test('should return TranslationFailure on TranslationException', () async {
  // Arrange
  when(mockRemoteDataSource.translateText(...))
      .thenThrow(TranslationException('Error'));

  // Act
  final result = await repository.translateText(...);

  // Assert
  expect(result, isA<Left>());
  expect(result, Left(isA<TranslationFailure>()));
});
```

#### DataSource Tests

DataSource tests should:
- Mock external dependencies (APIs, databases)
- Test successful operations
- Test error handling
- Verify correct calls to dependencies

```dart
test('translateText should return TranslationModel on success', () async {
  // Arrange
  when(mockTranslator.translate(...))
      .thenAnswer((_) async => mockTranslation);
  when(mockUuid.v4()).thenReturn(tUuid);

  // Act
  final result = await dataSource.translateText(...);

  // Assert
  expect(result, isA<TranslationModel>());
  expect(result.translatedText, tTranslatedText);
  verify(mockTranslator.translate(...)).called(1);
});

test('translateText should throw TranslationException on error', () async {
  // Arrange
  when(mockTranslator.translate(...))
      .thenThrow(Exception('Network error'));

  // Act & Assert
  expect(
    () => dataSource.translateText(...),
    throwsA(isA<TranslationException>()),
  );
});
```

## Widget Tests

### What are Widget Tests?

Widget tests verify the UI behavior and rendering of Flutter widgets.

### Structure

```dart
testWidgets('widget description', (WidgetTester tester) async {
  // Arrange - Build widget with test environment
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: YourWidget(),
      ),
    ),
  );

  // Act - Interact with widget
  await tester.tap(find.byType(Button));
  await tester.pumpAndSettle();

  // Assert - Verify results
  expect(find.text('Expected text'), findsOneWidget);
});
```

### Key Methods

- `tester.pumpWidget()`: Render widget
- `tester.pumpAndSettle()`: Wait for animations
- `tester.tap()`: Simulate tap
- `tester.enterText()`: Enter text in text field
- `find.byType()`: Find widgets by type
- `find.byText()`: Find widgets by text
- `find.byIcon()`: Find widgets by icon

### Example: Widget Test

```dart
testWidgets('displays language name', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: LanguageSelectorButton(
          languageName: 'English',
          languageCode: 'en',
          onPressed: () {},
        ),
      ),
    ),
  );

  expect(find.text('English'), findsOneWidget);
});

testWidgets('responds to tap', (WidgetTester tester) async {
  bool tapped = false;

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: LanguageSelectorButton(
          languageName: 'Vietnamese',
          languageCode: 'vi',
          onPressed: () { tapped = true; },
        ),
      ),
    ),
  );

  await tester.tap(find.byType(LanguageSelectorButton));
  await tester.pumpAndSettle();

  expect(tapped, true);
});
```

## BLoC Tests

### What are BLoC Tests?

BLoC tests verify state management logic, event handling, and state emissions.

### Using bloc_test

```dart
blocTest<TranslationBloc, TranslationState>(
  'description of what should happen',
  build: () {
    // Set up mocks and return BLoC instance
    return translationBloc;
  },
  act: (bloc) {
    // Add events to the BLoC
    bloc.add(TranslateTextRequested(...));
  },
  expect: () => [
    // Expected state emissions
    isA<TranslationLoading>(),
    isA<TranslationSuccess>()
        .having((state) => state.translation, 'translation', tTranslation),
  ],
);
```

### Structure

```dart
group('TranslationBloc', () {
  late TranslationBloc translationBloc;
  late MockTranslateText mockTranslateText;
  late MockGetCurrentUser mockGetCurrentUser;

  setUp(() {
    mockTranslateText = MockTranslateText();
    mockGetCurrentUser = MockGetCurrentUser();
    translationBloc = TranslationBloc(
      mockTranslateText,
      mockGetCurrentUser,
    );
  });

  tearDown(() {
    translationBloc.close();
  });

  blocTest<TranslationBloc, TranslationState>(
    'emits [TranslationLoading, TranslationSuccess] on successful translation',
    build: () {
      when(mockTranslateText(any))
          .thenAnswer((_) async => Right(tTranslation));
      return translationBloc;
    },
    act: (bloc) => bloc.add(
      const TranslateTextRequested(
        text: 'Hello',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      ),
    ),
    expect: () => [
      isA<TranslationLoading>(),
      isA<TranslationSuccess>()
          .having((state) => state.translation, 'translation', tTranslation),
    ],
  );
});
```

### Testing State Transitions

```dart
blocTest<TranslationBloc, TranslationState>(
  'swaps source and target languages',
  build: () => translationBloc,
  seed: () => TranslationSuccess(
    translation: tTranslation,
    sourceLanguage: 'en',
    targetLanguage: 'vi',
  ),
  act: (bloc) => bloc.add(SwapLanguagesRequested()),
  expect: () => [
    isA<TranslationSuccess>()
        .having((state) => state.sourceLanguage, 'sourceLanguage', 'vi')
        .having((state) => state.targetLanguage, 'targetLanguage', 'en'),
  ],
);
```

## E2E Tests

### What are E2E Tests?

E2E (End-to-End) tests verify the complete application flow from user perspective.

### Running Integration Tests

```bash
# Run on specific device
flutter test integration_test/

# Run specific test file
flutter test integration_test/e2e_translation_test.dart

# Run on physical device
flutter test integration_test/ -d <device_id>
```

### Example: E2E Test

```dart
testWidgets('Complete translation flow', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle(const Duration(seconds: 3));

  // Verify app is running
  expect(find.byType(MaterialApp), findsOneWidget);

  // Find and interact with text field
  final textFields = find.byType(TextField);
  expect(textFields.evaluate().isNotEmpty, true);

  // Enter text
  await tester.tap(textFields.first);
  await tester.enterText(textFields.first, 'Hello world');
  await tester.pumpAndSettle(const Duration(seconds: 1));

  // Verify text was entered
  expect(find.text('Hello world'), findsWidgets);
});
```

### E2E Test Patterns

#### Navigation Testing

```dart
testWidgets('Navigate to history page', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle(const Duration(seconds: 3));

  final historyButtons = find.byIcon(Icons.history);
  if (historyButtons.evaluate().isNotEmpty) {
    await tester.tap(historyButtons.first);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(MaterialApp), findsOneWidget);
  }
});
```

#### User Interaction Testing

```dart
testWidgets('Toggle favorite translation', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle(const Duration(seconds: 3));

  final favoriteButtons = find.byIcon(Icons.favorite);
  if (favoriteButtons.evaluate().isNotEmpty) {
    await tester.tap(favoriteButtons.first);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byIcon(Icons.favorite), findsWidgets);
  }
});
```

## Running Tests

### Unit Tests

```bash
# Run all unit tests
flutter test test/

# Run specific test file
flutter test test/features/text_translation/domain/usecases/translate_text_test.dart

# Run tests matching pattern
flutter test --name "TranslateText"

# Run with coverage
flutter test test/ --coverage
```

### Widget Tests

```bash
# Run all widget tests
flutter test test/

# Run widget tests for specific feature
flutter test test/features/text_translation/presentation/

# Run specific widget test
flutter test test/features/text_translation/presentation/widgets/language_selector_button_test.dart
```

### BLoC Tests

```bash
# Run BLoC tests
flutter test test/features/text_translation/presentation/bloc/

# Run specific BLoC test
flutter test test/features/text_translation/presentation/bloc/translation_bloc_test.dart
```

### E2E Tests

```bash
# Run all E2E tests
flutter test integration_test/

# Run specific E2E test
flutter test integration_test/e2e_translation_test.dart

# Run on Android device
flutter test integration_test/ -d emulator-5554

# Run on iOS simulator
flutter test integration_test/ -d iPhone
```

### All Tests

```bash
# Run all tests (unit + widget + BLoC)
flutter test

# Run all tests with coverage
flutter test --coverage

# Run tests with verbose output
flutter test -v

# Run tests and update golden files
flutter test --update-goldens
```

## Test Coverage

### Generating Coverage Reports

```bash
# Generate coverage data
flutter test --coverage

# Generate HTML coverage report (macOS/Linux)
genhtml coverage/lcov.info -o coverage/html

# View coverage report
open coverage/html/index.html
```

### Coverage Goals

- **Target Coverage**: 80%+
- **Critical Paths**: 100% (authentication, translation, core business logic)
- **UI Widgets**: 60%+ (widget behavior and interactions)
- **Utilities**: 90%+ (utility functions, helpers)

### Measuring Coverage

```bash
# Check coverage for specific file
lcov -l coverage/lcov.info | grep "path/to/file.dart"

# Filter coverage by feature
lcov -l coverage/lcov.info | grep "text_translation"
```

## Best Practices

### 1. Test Organization

```dart
// Group related tests
group('TranslationBloc', () {
  group('TranslateTextRequested', () {
    test('emits success state when translation succeeds', () {});
    test('emits error state when translation fails', () {});
  });

  group('SwapLanguagesRequested', () {
    test('swaps source and target languages', () {});
  });
});
```

### 2. Naming Conventions

```dart
// ❌ Bad
test('test_translate', () {});

// ✅ Good
test('should return Translation when translation succeeds', () {});
test('should return error when network fails', () {});
test('should validate text length', () {});
```

### 3. Mock Setup

```dart
// ❌ Bad
class MockRepo extends Mock implements Repo {}

// ✅ Good - Use type-safe mocks
class MockTranslationRepository extends Mock
    implements TranslationRepository {}

class MockTranslationRemoteDataSource extends Mock
    implements TranslationRemoteDataSource {}
```

### 4. Test Data

```dart
// ✅ Create reusable test fixtures
const tText = 'Hello';
const tSourceLanguage = 'en';
const tTargetLanguage = 'vi';

final tTranslation = Translation(
  id: '1',
  sourceText: tText,
  translatedText: 'Xin chào',
  sourceLanguage: tSourceLanguage,
  targetLanguage: tTargetLanguage,
  timestamp: DateTime.now(),
);
```

### 5. Assertion Best Practices

```dart
// ❌ Weak assertion
expect(result, isNotNull);

// ✅ Strong assertions
expect(result, Right(tTranslation));
expect(result, isA<Left>());
expect(result, Left(isA<TranslationFailure>()));

// ✅ Use matchers
expect(result, isA<TranslationSuccess>()
    .having((state) => state.translation, 'translation', tTranslation)
    .having((state) => state.sourceLanguage, 'sourceLanguage', 'en'));
```

### 6. Async Testing

```dart
// ❌ Don't use sleep
await Future.delayed(Duration(seconds: 1));

// ✅ Use pumpAndSettle for widgets
await tester.pumpAndSettle(const Duration(seconds: 1));

// ✅ Use blocTest for BLoC
blocTest<Bloc, State>(...);

// ✅ Use fake_async for complex async logic
fakeAsync((fake) {
  bloc.add(Event());
  fake.elapse(const Duration(seconds: 1));
  expect(...);
});
```

### 7. Error Cases

```dart
// Always test both success and error paths
group('translateText', () {
  test('returns Translation on success', () async {
    // Arrange, Act, Assert
  });

  test('returns TranslationFailure on translation error', () async {
    // Arrange, Act, Assert
  });

  test('returns NetworkFailure on network error', () async {
    // Arrange, Act, Assert
  });

  test('returns CacheFailure on cache error', () async {
    // Arrange, Act, Assert
  });
});
```

### 8. Widget Test Best Practices

```dart
// ❌ Fragile tests
testWidgets('test widget', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.tap(find.byText('Button'));
  expect(find.text('Result'), findsOneWidget);
});

// ✅ Robust tests
testWidgets('button click shows result message', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MyWidget(),
      ),
    ),
  );

  expect(find.byType(ElevatedButton), findsOneWidget);
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();

  expect(find.text('Expected Result'), findsOneWidget);
});
```

### 9. Verification

```dart
// ✅ Verify method calls
verify(mockRepository.translateText(any)).called(1);
verify(mockRepository.translateText(
  text: 'Hello',
  sourceLanguage: 'en',
  targetLanguage: 'vi',
)).called(1);

// ✅ Verify no interactions
verifyZeroInteractions(mockRepository);

// ✅ Verify no more interactions
verifyNoMoreInteractions(mockRepository);
```

### 10. Cleanup

```dart
group('Feature', () {
  late Bloc bloc;

  setUp(() {
    // Initialize for each test
    bloc = Bloc();
  });

  tearDown(() {
    // Clean up after each test
    bloc.close();
  });

  test('...', () {});
});
```

## Common Issues and Solutions

### Issue: Tests are slow

**Solution**:
- Use `pumpAndSettle()` instead of multiple `pump()` calls
- Mock external dependencies
- Use unit tests instead of E2E for simple logic

### Issue: Flaky tests

**Solution**:
- Don't rely on exact timing
- Use `pumpAndSettle()` instead of fixed delays
- Mock time-dependent operations

### Issue: Widget not found in test

**Solution**:
- Verify widget is built in test environment
- Check for correct parent widgets (MaterialApp, Scaffold)
- Use `find.byType()` instead of `find.byIcon()` for better reliability

## Resources

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [BLoC Testing](https://bloclibrary.dev/#/testing)
- [Mockito Documentation](https://pub.dev/packages/mockito)
- [Widget Testing Best Practices](https://codewithandrea.com/articles/flutter-widget-testing/)

## Continuous Integration

Add to your CI/CD pipeline:

```yaml
# Example GitHub Actions
- name: Run tests
  run: flutter test --coverage

- name: Upload coverage
  uses: codecov/codecov-action@v3
  with:
    files: ./coverage/lcov.info
```

---

**Last Updated**: December 2024
**Maintainer**: EasyTranslate Team
