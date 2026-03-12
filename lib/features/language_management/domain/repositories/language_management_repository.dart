import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/offline_language_entity.dart';
import '../entities/download_progress_entity.dart';

/// Abstract repository for language management operations
abstract class LanguageManagementRepository {
  /// Get all available languages for offline translation
  Future<Either<Failure, List<OfflineLanguageEntity>>> getAvailableLanguages();

  /// Get list of downloaded languages
  Future<Either<Failure, List<OfflineLanguageEntity>>> getDownloadedLanguages();

  /// Check if a specific language is downloaded
  Future<Either<Failure, bool>> isLanguageDownloaded(String languageCode);

  /// Download a language model
  /// Returns a stream of download progress
  Stream<Either<Failure, DownloadProgressEntity>> downloadLanguage(
    String languageCode,
  );

  /// Delete a downloaded language model
  Future<Either<Failure, bool>> deleteLanguage(String languageCode);

  /// Get total storage used by downloaded models in MB
  Future<Either<Failure, int>> getTotalStorageUsed();

  /// Check if language is supported for offline translation
  Future<Either<Failure, bool>> isLanguageSupported(String languageCode);
}
