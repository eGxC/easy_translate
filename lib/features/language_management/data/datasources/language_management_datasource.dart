import '../../../../core/models/language.dart';
import '../../../../core/services/offline_translation_service.dart';
import '../models/offline_language_model.dart';

/// Abstract data source for language management operations
abstract class LanguageManagementDataSource {
  /// Get all available languages for offline translation
  Future<List<OfflineLanguageModel>> getAvailableLanguages();

  /// Get list of downloaded languages
  Future<List<OfflineLanguageModel>> getDownloadedLanguages();

  /// Check if a specific language is downloaded
  Future<bool> isLanguageDownloaded(String languageCode);

  /// Download a language model
  /// Returns a stream of download progress (0.0 to 1.0)
  Stream<double> downloadLanguage(String languageCode);

  /// Delete a downloaded language model
  Future<bool> deleteLanguage(String languageCode);

  /// Get list of all supported language codes
  List<String> getSupportedLanguages();

  /// Check if language is supported
  bool isLanguageSupported(String languageCode);
}

/// Implementation of LanguageManagementDataSource using OfflineTranslationService
class LanguageManagementDataSourceImpl implements LanguageManagementDataSource {
  final OfflineTranslationService offlineTranslationService;

  LanguageManagementDataSourceImpl({
    required this.offlineTranslationService,
  });

  /// Normalize language code (e.g., 'zh-CN' -> 'zh')
  String _normalizeCode(String code) {
    return code.split('-').first.toLowerCase();
  }

  @override
  Future<List<OfflineLanguageModel>> getAvailableLanguages() async {
    try {
      // Get ML Kit supported language codes
      final mlKitSupported = offlineTranslationService.getSupportedLanguages();

      // Get all languages from LanguageData (excluding 'auto')
      // Filter to only show ML Kit supported languages
      final allLanguages = LanguageData.languages
          .where((lang) => lang.code != 'auto')
          .where((lang) => mlKitSupported.contains(_normalizeCode(lang.code)))
          .toList();

      // Get downloaded models
      final downloadedModels =
          await offlineTranslationService.getDownloadedModels();

      // Map to OfflineLanguageModel
      final languages = allLanguages.map((lang) {
        final normalizedCode = _normalizeCode(lang.code);
        final isBundled = LanguageData.isBundled(lang.code);
        final isDownloaded = downloadedModels.contains(normalizedCode);
        final sizeMB = LanguageData.modelSizesMB[lang.code] ?? 40;

        return OfflineLanguageModel(
          code: lang.code,
          name: lang.name,
          nativeName: lang.nativeName,
          sizeInMB: sizeMB,
          isDownloaded: isDownloaded,
          isBundled: isBundled,
        );
      }).toList();

      // Sort: downloaded first, then alphabetically by name
      languages.sort((a, b) {
        if (a.isDownloaded && !b.isDownloaded) return -1;
        if (!a.isDownloaded && b.isDownloaded) return 1;
        return a.name.compareTo(b.name);
      });

      return languages;
    } catch (e) {
      throw Exception('Failed to get available languages: $e');
    }
  }

  @override
  Future<List<OfflineLanguageModel>> getDownloadedLanguages() async {
    try {
      final allLanguages = await getAvailableLanguages();
      return allLanguages.where((lang) => lang.isDownloaded).toList();
    } catch (e) {
      throw Exception('Failed to get downloaded languages: $e');
    }
  }

  @override
  Future<bool> isLanguageDownloaded(String languageCode) async {
    try {
      final normalizedCode = _normalizeCode(languageCode);
      final downloadedModels =
          await offlineTranslationService.getDownloadedModels();
      return downloadedModels.contains(normalizedCode);
    } catch (e) {
      throw Exception('Failed to check download status: $e');
    }
  }

  @override
  Stream<double> downloadLanguage(String languageCode) async* {
    try {
      final normalizedCode = _normalizeCode(languageCode);

      // Check if language is supported
      if (!offlineTranslationService.isLanguageSupported(normalizedCode)) {
        throw Exception('Language not supported: $languageCode');
      }

      // Build list of languages to download
      // ML Kit requires both source and target models, so we auto-download English
      final languagesToDownload = <String>[normalizedCode];

      // If downloading non-English, also ensure English is downloaded
      if (normalizedCode != 'en') {
        final downloadedModels =
            await offlineTranslationService.getDownloadedModels();
        if (!downloadedModels.contains('en')) {
          languagesToDownload.add('en');
        }
      }

      int completedCount = 0;
      for (final langCode in languagesToDownload) {
        await for (final progress
            in offlineTranslationService.downloadModel(langCode)) {
          // Calculate overall progress across all languages
          final overallProgress =
              (completedCount + progress) / languagesToDownload.length;
          yield overallProgress;

          if (progress >= 1.0) {
            completedCount++;
            break;
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to download language: $e');
    }
  }

  @override
  Future<bool> deleteLanguage(String languageCode) async {
    try {
      // Prevent deleting bundled languages
      if (LanguageData.isBundled(languageCode)) {
        throw Exception('Cannot delete bundled language: $languageCode');
      }

      final normalizedCode = _normalizeCode(languageCode);
      return await offlineTranslationService.deleteModel(normalizedCode);
    } catch (e) {
      throw Exception('Failed to delete language: $e');
    }
  }

  @override
  List<String> getSupportedLanguages() {
    return offlineTranslationService.getSupportedLanguages();
  }

  @override
  bool isLanguageSupported(String languageCode) {
    final normalizedCode = _normalizeCode(languageCode);
    return offlineTranslationService.isLanguageSupported(normalizedCode);
  }
}
