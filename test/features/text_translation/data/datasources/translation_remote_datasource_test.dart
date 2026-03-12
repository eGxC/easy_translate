import 'package:easy_translate/core/errors/exceptions.dart';
import 'package:easy_translate/features/text_translation/data/datasources/translation_remote_datasource.dart';
import 'package:easy_translate/features/text_translation/data/models/translation_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:translator/translator.dart';
import 'package:translator/src/langs/language.dart' as translator;
import 'package:uuid/uuid.dart';

class MockGoogleTranslator extends Mock implements GoogleTranslator {}

class MockUuid extends Mock implements Uuid {}

class MockTranslation extends Mock implements Translation {}

class MockLanguage extends Mock implements translator.Language {}

void main() {
  late TranslationRemoteDataSourceImpl dataSource;
  late MockGoogleTranslator mockTranslator;
  late MockUuid mockUuid;

  setUp(() {
    mockTranslator = MockGoogleTranslator();
    mockUuid = MockUuid();
    dataSource = TranslationRemoteDataSourceImpl(mockTranslator, mockUuid);
  });

  group('TranslationRemoteDataSource', () {
    const tText = 'Hello';
    const tSourceLanguage = 'en';
    const tTargetLanguage = 'vi';
    const tTranslatedText = 'Xin chào';
    const tUuid = '123e4567-e89b-12d3-a456-426614174000';

    test('translateText should return TranslationModel on success', () async {
      // Arrange
      final mockLanguage = MockLanguage();
      final mockTranslation = MockTranslation();

      when(() => mockUuid.v4()).thenReturn(tUuid);
      when(() => mockLanguage.code).thenReturn(tSourceLanguage);
      when(() => mockTranslation.text).thenReturn(tTranslatedText);
      when(() => mockTranslation.sourceLanguage).thenReturn(mockLanguage);
      when(() => mockTranslator.translate(
            tText,
            from: tSourceLanguage,
            to: tTargetLanguage,
          )).thenAnswer((_) async => mockTranslation);

      // Act
      final result = await dataSource.translateText(
        text: tText,
        sourceLanguage: tSourceLanguage,
        targetLanguage: tTargetLanguage,
      );

      // Assert
      expect(result, isA<TranslationModel>());
      expect(result.sourceText, tText);
      expect(result.translatedText, tTranslatedText);
      expect(result.sourceLanguage, tSourceLanguage);
      expect(result.targetLanguage, tTargetLanguage);
      expect(result.id, tUuid);

      verify(() => mockTranslator.translate(
            tText,
            from: tSourceLanguage,
            to: tTargetLanguage,
          )).called(1);
      verify(() => mockUuid.v4()).called(1);
    });

    test('translateText should handle auto-detect language', () async {
      // Arrange
      final mockLanguage = MockLanguage();
      final mockTranslation = MockTranslation();

      when(() => mockUuid.v4()).thenReturn(tUuid);
      when(() => mockLanguage.code).thenReturn(tSourceLanguage);
      when(() => mockTranslation.text).thenReturn(tTranslatedText);
      when(() => mockTranslation.sourceLanguage).thenReturn(mockLanguage);
      when(() => mockTranslator.translate(
            tText,
            from: 'auto',
            to: tTargetLanguage,
          )).thenAnswer((_) async => mockTranslation);

      // Act
      final result = await dataSource.translateText(
        text: tText,
        sourceLanguage: 'auto',
        targetLanguage: tTargetLanguage,
      );

      // Assert
      expect(result, isA<TranslationModel>());
      verify(() => mockTranslator.translate(
            tText,
            from: 'auto',
            to: tTargetLanguage,
          )).called(1);
    });

    test('translateText should throw TranslationException on error', () async {
      // Arrange
      when(() => mockTranslator.translate(
            tText,
            from: tSourceLanguage,
            to: tTargetLanguage,
          )).thenThrow(Exception('Network error'));

      // Act & Assert
      expect(
        () => dataSource.translateText(
          text: tText,
          sourceLanguage: tSourceLanguage,
          targetLanguage: tTargetLanguage,
        ),
        throwsA(isA<TranslationException>()),
      );
    });

    test('detectLanguage should return language code on success', () async {
      // Arrange
      final mockLanguage = MockLanguage();
      final mockTranslation = MockTranslation();

      when(() => mockLanguage.code).thenReturn(tSourceLanguage);
      when(() => mockTranslation.sourceLanguage).thenReturn(mockLanguage);
      when(() => mockTranslator.translate(tText, from: 'auto'))
          .thenAnswer((_) async => mockTranslation);

      // Act
      final result = await dataSource.detectLanguage(tText);

      // Assert
      expect(result, tSourceLanguage);
      verify(() => mockTranslator.translate(tText, from: 'auto')).called(1);
    });

    test('detectLanguage should throw TranslationException on error', () async {
      // Arrange
      when(() => mockTranslator.translate(tText, from: 'auto'))
          .thenThrow(Exception('Detection failed'));

      // Act & Assert
      expect(
        () => dataSource.detectLanguage(tText),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
