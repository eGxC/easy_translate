import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/translation.dart';
import '../../domain/repositories/translation_repository.dart';
import '../datasources/translation_local_datasource.dart';
import '../datasources/translation_remote_datasource.dart';
import '../models/translation_model.dart';

@Injectable(as: TranslationRepository)
class TranslationRepositoryImpl implements TranslationRepository {
  final TranslationRemoteDataSource remoteDataSource;
  final TranslationLocalDataSource localDataSource;

  TranslationRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<Failure, Translation>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final translation = await remoteDataSource.translateText(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      await localDataSource.saveTranslation(translation);

      return Right(translation);
    } on TranslationException catch (e) {
      return Left(TranslationFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> detectLanguage(String text) async {
    try {
      final languageCode = await remoteDataSource.detectLanguage(text);
      return Right(languageCode);
    } on TranslationException catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to detect language'));
    }
  }

  @override
  Future<Either<Failure, List<Translation>>> getHistory({
    int? limit,
    int? offset,
  }) async {
    try {
      final translations = await localDataSource.getHistory(
        limit: limit,
        offset: offset,
      );
      return Right(translations);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to load history'));
    }
  }

  @override
  Future<Either<Failure, void>> saveToHistory(Translation translation) async {
    try {
      final model = TranslationModel.fromEntity(translation);
      await localDataSource.saveTranslation(model);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to save translation'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFromHistory(String id) async {
    try {
      await localDataSource.deleteTranslation(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to delete translation'));
    }
  }

  @override
  Future<Either<Failure, void>> clearHistory() async {
    try {
      await localDataSource.clearHistory();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to clear history'));
    }
  }

  @override
  Future<Either<Failure, Translation>> toggleFavorite(String id) async {
    try {
      final translation = await localDataSource.toggleFavorite(id);
      return Right(translation);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to toggle favorite'));
    }
  }
}
