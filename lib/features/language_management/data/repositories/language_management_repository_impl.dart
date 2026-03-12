import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/language.dart';
import '../../domain/entities/download_progress_entity.dart';
import '../../domain/entities/offline_language_entity.dart';
import '../../domain/repositories/language_management_repository.dart';
import '../datasources/language_management_datasource.dart';
import '../models/download_progress_model.dart';

/// Implementation of LanguageManagementRepository
class LanguageManagementRepositoryImpl implements LanguageManagementRepository {
  final LanguageManagementDataSource dataSource;

  LanguageManagementRepositoryImpl({
    required this.dataSource,
  });

  @override
  Future<Either<Failure, List<OfflineLanguageEntity>>>
      getAvailableLanguages() async {
    try {
      final languages = await dataSource.getAvailableLanguages();
      // Models already extend entities, so we can return them directly
      return Right(languages);
    } catch (e) {
      return Left(CacheFailure('Failed to get available languages: $e'));
    }
  }

  @override
  Future<Either<Failure, List<OfflineLanguageEntity>>>
      getDownloadedLanguages() async {
    try {
      final languages = await dataSource.getDownloadedLanguages();
      return Right(languages);
    } catch (e) {
      return Left(CacheFailure('Failed to get downloaded languages: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isLanguageDownloaded(
    String languageCode,
  ) async {
    try {
      final isDownloaded = await dataSource.isLanguageDownloaded(languageCode);
      return Right(isDownloaded);
    } catch (e) {
      return Left(CacheFailure('Failed to check download status: $e'));
    }
  }

  @override
  Stream<Either<Failure, DownloadProgressEntity>> downloadLanguage(
    String languageCode,
  ) async* {
    try {
      await for (final progress in dataSource.downloadLanguage(languageCode)) {
        final status = progress < 1.0
            ? DownloadStatus.downloading
            : DownloadStatus.completed;

        final progressEntity = DownloadProgressModel(
          languageCode: languageCode,
          progress: progress,
          status: status,
        );

        yield Right(progressEntity);
      }
    } catch (e) {
      final errorProgress = DownloadProgressModel(
        languageCode: languageCode,
        progress: 0.0,
        status: DownloadStatus.failed,
        errorMessage: e.toString(),
      );

      yield Left(CacheFailure('Failed to download language: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteLanguage(String languageCode) async {
    try {
      final success = await dataSource.deleteLanguage(languageCode);
      return Right(success);
    } catch (e) {
      return Left(CacheFailure('Failed to delete language: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> getTotalStorageUsed() async {
    try {
      final downloadedLanguages = await dataSource.getDownloadedLanguages();
      int totalMB = 0;

      for (final lang in downloadedLanguages) {
        totalMB += lang.sizeInMB;
      }

      return Right(totalMB);
    } catch (e) {
      return Left(CacheFailure('Failed to calculate storage: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isLanguageSupported(
    String languageCode,
  ) async {
    try {
      final isSupported = dataSource.isLanguageSupported(languageCode);
      return Right(isSupported);
    } catch (e) {
      return Left(CacheFailure('Failed to check language support: $e'));
    }
  }
}
