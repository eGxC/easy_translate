import 'package:dartz/dartz.dart';
import 'package:easy_translate/core/errors/failures.dart';
import 'package:easy_translate/features/text_translation/domain/entities/translation.dart';
import 'package:easy_translate/features/text_translation/domain/repositories/translation_repository.dart';
import 'package:easy_translate/features/text_translation/domain/usecases/translate_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTranslationRepository extends Mock implements TranslationRepository {}

void main() {
  late TranslateText usecase;
  late MockTranslationRepository mockRepository;

  final tTranslation = Translation(
    id: '1',
    sourceText: 'Hello',
    translatedText: 'Xin chào',
    sourceLanguage: 'en',
    targetLanguage: 'vi',
    timestamp: DateTime.now(),
    pronunciation: 'sin chao',
  );

  final tParams = TranslateTextParams(
    text: 'Hello',
    sourceLanguage: 'en',
    targetLanguage: 'vi',
  );

  setUp(() {
    mockRepository = MockTranslationRepository();
    usecase = TranslateText(mockRepository);
  });

  group('TranslateText UseCase', () {
    test('should return Translation when repository call is successful',
        () async {
      // Arrange
      when(() => mockRepository.translateText(
            text: any(named: 'text'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          )).thenAnswer((_) async => Right(tTranslation));

      // Act
      final result = await usecase(tParams);

      // Assert
      expect(result, Right(tTranslation));
      verify(() => mockRepository.translateText(
            text: tParams.text,
            sourceLanguage: tParams.sourceLanguage,
            targetLanguage: tParams.targetLanguage,
          )).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ValidationFailure when text is empty', () async {
      // Arrange
      final emptyParams = TranslateTextParams(
        text: '',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      // Act
      final result = await usecase(emptyParams);

      // Assert
      expect(result, isA<Left>());
      expect(
        result,
        const Left(ValidationFailure('Text cannot be empty')),
      );
      verifyZeroInteractions(mockRepository);
    });

    test('should return ValidationFailure when text is only whitespace',
        () async {
      // Arrange
      final whitespaceParams = TranslateTextParams(
        text: '   ',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      // Act
      final result = await usecase(whitespaceParams);

      // Assert
      expect(result, isA<Left>());
      expect(
        result,
        const Left(ValidationFailure('Text cannot be empty')),
      );
      verifyZeroInteractions(mockRepository);
    });

    test('should return ValidationFailure when text exceeds max length',
        () async {
      // Arrange
      final longText = 'a' * 5001;
      final longParams = TranslateTextParams(
        text: longText,
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      // Act
      final result = await usecase(longParams);

      // Assert
      expect(result, isA<Left>());
      expect(
        result,
        const Left(ValidationFailure('Text too long (max 5000 characters)')),
      );
      verifyZeroInteractions(mockRepository);
    });

    test('should accept text with exactly 5000 characters', () async {
      // Arrange
      final maxText = 'a' * 5000;
      final maxParams = TranslateTextParams(
        text: maxText,
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      when(() => mockRepository.translateText(
            text: any(named: 'text'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          )).thenAnswer((_) async => Right(tTranslation));

      // Act
      final result = await usecase(maxParams);

      // Assert
      expect(result, Right(tTranslation));
      verify(() => mockRepository.translateText(
            text: maxText,
            sourceLanguage: maxParams.sourceLanguage,
            targetLanguage: maxParams.targetLanguage,
          )).called(1);
    });

    test('should propagate repository failures', () async {
      // Arrange
      const failure = ServerFailure('Translation failed');
      when(() => mockRepository.translateText(
            text: any(named: 'text'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          )).thenAnswer((_) async => const Left(failure));

      // Act
      final result = await usecase(tParams);

      // Assert
      expect(result, const Left(failure));
    });
  });
}
