import 'package:dartz/dartz.dart';
import 'package:easy_translate/core/errors/exceptions.dart';
import 'package:easy_translate/core/errors/failures.dart';
import 'package:easy_translate/features/text_translation/data/datasources/translation_local_datasource.dart';
import 'package:easy_translate/features/text_translation/data/datasources/translation_remote_datasource.dart';
import 'package:easy_translate/features/text_translation/data/models/translation_model.dart';
import 'package:easy_translate/features/text_translation/data/repositories/translation_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTranslationRemoteDataSource extends Mock
    implements TranslationRemoteDataSource {}

class MockTranslationLocalDataSource extends Mock
    implements TranslationLocalDataSource {}

class FakeTranslationModel extends Fake implements TranslationModel {}

void main() {
  late TranslationRepositoryImpl repository;
  late MockTranslationRemoteDataSource mockRemoteDataSource;
  late MockTranslationLocalDataSource mockLocalDataSource;

  final tTranslationModel = TranslationModel(
    id: '1',
    sourceText: 'Hello',
    translatedText: 'Xin chào',
    sourceLanguage: 'en',
    targetLanguage: 'vi',
    timestamp: DateTime.now(),
  );

  setUpAll(() {
    registerFallbackValue(FakeTranslationModel());
  });

  setUp(() {
    mockRemoteDataSource = MockTranslationRemoteDataSource();
    mockLocalDataSource = MockTranslationLocalDataSource();
    repository = TranslationRepositoryImpl(
      mockRemoteDataSource,
      mockLocalDataSource,
    );
  });

  group('TranslationRepositoryImpl', () {
    group('translateText', () {
      test('should return Translation when remote call succeeds', () async {
        // Arrange
        when(() => mockRemoteDataSource.translateText(
              text: any(named: 'text'),
              sourceLanguage: any(named: 'sourceLanguage'),
              targetLanguage: any(named: 'targetLanguage'),
            )).thenAnswer((_) async => tTranslationModel);
        when(() => mockLocalDataSource.saveTranslation(any()))
            .thenAnswer((_) async => {});

        // Act
        final result = await repository.translateText(
          text: tTranslationModel.sourceText,
          sourceLanguage: tTranslationModel.sourceLanguage,
          targetLanguage: tTranslationModel.targetLanguage,
        );

        // Assert
        expect(result, Right(tTranslationModel));
        verify(() => mockRemoteDataSource.translateText(
              text: tTranslationModel.sourceText,
              sourceLanguage: tTranslationModel.sourceLanguage,
              targetLanguage: tTranslationModel.targetLanguage,
            )).called(1);
        verify(() => mockLocalDataSource.saveTranslation(tTranslationModel))
            .called(1);
      });

      test('should return TranslationFailure on TranslationException',
          () async {
        // Arrange
        when(() => mockRemoteDataSource.translateText(
              text: any(named: 'text'),
              sourceLanguage: any(named: 'sourceLanguage'),
              targetLanguage: any(named: 'targetLanguage'),
            )).thenThrow(TranslationException('Translation service error'));

        // Act
        final result = await repository.translateText(
          text: 'Hello',
          sourceLanguage: 'en',
          targetLanguage: 'vi',
        );

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<TranslationFailure>()),
          (_) => fail('Should return failure'),
        );
      });

      test('should return NetworkFailure on NetworkException', () async {
        // Arrange
        when(() => mockRemoteDataSource.translateText(
              text: any(named: 'text'),
              sourceLanguage: any(named: 'sourceLanguage'),
              targetLanguage: any(named: 'targetLanguage'),
            )).thenThrow(NetworkException('Network error'));

        // Act
        final result = await repository.translateText(
          text: 'Hello',
          sourceLanguage: 'en',
          targetLanguage: 'vi',
        );

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<NetworkFailure>()),
          (_) => fail('Should return failure'),
        );
      });

      test('should return TranslationFailure on unexpected error', () async {
        // Arrange
        when(() => mockRemoteDataSource.translateText(
              text: any(named: 'text'),
              sourceLanguage: any(named: 'sourceLanguage'),
              targetLanguage: any(named: 'targetLanguage'),
            )).thenThrow(Exception('Unknown error'));

        // Act
        final result = await repository.translateText(
          text: 'Hello',
          sourceLanguage: 'en',
          targetLanguage: 'vi',
        );

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<TranslationFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });

    group('detectLanguage', () {
      test('should return language code on success', () async {
        // Arrange
        const tLanguageCode = 'vi';
        when(() => mockRemoteDataSource.detectLanguage(any()))
            .thenAnswer((_) async => tLanguageCode);

        // Act
        final result = await repository.detectLanguage('Xin chào');

        // Assert
        expect(result, const Right(tLanguageCode));
        verify(() => mockRemoteDataSource.detectLanguage('Xin chào')).called(1);
      });

      test('should return TranslationFailure on TranslationException',
          () async {
        // Arrange
        when(() => mockRemoteDataSource.detectLanguage(any()))
            .thenThrow(TranslationException('Detection failed'));

        // Act
        final result = await repository.detectLanguage('Xin chào');

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<TranslationFailure>()),
          (_) => fail('Should return failure'),
        );
      });

      test('should return TranslationFailure on unexpected error', () async {
        // Arrange
        when(() => mockRemoteDataSource.detectLanguage(any()))
            .thenThrow(Exception('Unknown error'));

        // Act
        final result = await repository.detectLanguage('Xin chào');

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<TranslationFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });

    group('getHistory', () {
      final tTranslations = [tTranslationModel];

      test('should return list of translations on success', () async {
        // Arrange
        when(() => mockLocalDataSource.getHistory(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenAnswer((_) async => tTranslations);

        // Act
        final result = await repository.getHistory();

        // Assert
        expect(result, Right(tTranslations));
        verify(() => mockLocalDataSource.getHistory()).called(1);
      });

      test('should return CacheFailure on CacheException', () async {
        // Arrange
        when(() => mockLocalDataSource.getHistory(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenThrow(CacheException('Cache error'));

        // Act
        final result = await repository.getHistory();

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });

      test('should return CacheFailure on unexpected error', () async {
        // Arrange
        when(() => mockLocalDataSource.getHistory(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenThrow(Exception('Unknown error'));

        // Act
        final result = await repository.getHistory();

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });

      test('should support pagination with limit and offset', () async {
        // Arrange
        when(() => mockLocalDataSource.getHistory(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            )).thenAnswer((_) async => tTranslations);

        // Act
        await repository.getHistory(limit: 10, offset: 0);

        // Assert
        verify(() => mockLocalDataSource.getHistory(
              limit: 10,
              offset: 0,
            )).called(1);
      });
    });

    group('saveToHistory', () {
      test('should save translation to local datasource', () async {
        // Arrange
        when(() => mockLocalDataSource.saveTranslation(any()))
            .thenAnswer((_) async => {});

        // Act
        final result = await repository.saveToHistory(tTranslationModel);

        // Assert
        expect(result, const Right(null));
        verify(() => mockLocalDataSource.saveTranslation(any())).called(1);
      });

      test('should return CacheFailure on CacheException', () async {
        // Arrange
        when(() => mockLocalDataSource.saveTranslation(any()))
            .thenThrow(CacheException('Save failed'));

        // Act
        final result = await repository.saveToHistory(tTranslationModel);

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });

    group('deleteFromHistory', () {
      test('should delete translation from local datasource', () async {
        // Arrange
        when(() => mockLocalDataSource.deleteTranslation(any()))
            .thenAnswer((_) async => {});

        // Act
        final result = await repository.deleteFromHistory('1');

        // Assert
        expect(result, const Right(null));
        verify(() => mockLocalDataSource.deleteTranslation('1')).called(1);
      });

      test('should return CacheFailure on CacheException', () async {
        // Arrange
        when(() => mockLocalDataSource.deleteTranslation(any()))
            .thenThrow(CacheException('Delete failed'));

        // Act
        final result = await repository.deleteFromHistory('1');

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });

    group('clearHistory', () {
      test('should clear all translations from local datasource', () async {
        // Arrange
        when(() => mockLocalDataSource.clearHistory())
            .thenAnswer((_) async => {});

        // Act
        final result = await repository.clearHistory();

        // Assert
        expect(result, const Right(null));
        verify(() => mockLocalDataSource.clearHistory()).called(1);
      });

      test('should return CacheFailure on CacheException', () async {
        // Arrange
        when(() => mockLocalDataSource.clearHistory())
            .thenThrow(CacheException('Clear failed'));

        // Act
        final result = await repository.clearHistory();

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });

    group('toggleFavorite', () {
      test('should toggle favorite status of translation', () async {
        // Arrange
        final updatedTranslationModel = TranslationModel(
          id: tTranslationModel.id,
          sourceText: tTranslationModel.sourceText,
          translatedText: tTranslationModel.translatedText,
          sourceLanguage: tTranslationModel.sourceLanguage,
          targetLanguage: tTranslationModel.targetLanguage,
          timestamp: tTranslationModel.timestamp,
          isFavorite: true,
        );
        when(() => mockLocalDataSource.toggleFavorite(any()))
            .thenAnswer((_) async => updatedTranslationModel);

        // Act
        final result = await repository.toggleFavorite('1');

        // Assert
        expect(result, Right(updatedTranslationModel));
        verify(() => mockLocalDataSource.toggleFavorite('1')).called(1);
      });

      test('should return CacheFailure on CacheException', () async {
        // Arrange
        when(() => mockLocalDataSource.toggleFavorite(any()))
            .thenThrow(CacheException('Toggle failed'));

        // Act
        final result = await repository.toggleFavorite('1');

        // Assert
        expect(result.isLeft(), true);
        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Should return failure'),
        );
      });
    });
  });
}
