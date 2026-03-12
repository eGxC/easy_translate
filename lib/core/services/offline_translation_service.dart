import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:injectable/injectable.dart';

/// Service for offline text translation using Google ML Kit
/// Supports 59 languages with on-demand model downloads (~30MB per language)
@lazySingleton
class OfflineTranslationService {
  /// Cache of translators to avoid recreating them
  final Map<String, OnDeviceTranslator> _translators = {};

  /// Model manager for downloading/deleting language models
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  /// Map of language codes to ML Kit TranslateLanguage
  static final Map<String, TranslateLanguage> _languageMap = {
    'af': TranslateLanguage.afrikaans,
    'ar': TranslateLanguage.arabic,
    'be': TranslateLanguage.belarusian,
    'bg': TranslateLanguage.bulgarian,
    'bn': TranslateLanguage.bengali,
    'ca': TranslateLanguage.catalan,
    'cs': TranslateLanguage.czech,
    'cy': TranslateLanguage.welsh,
    'da': TranslateLanguage.danish,
    'de': TranslateLanguage.german,
    'el': TranslateLanguage.greek,
    'en': TranslateLanguage.english,
    'eo': TranslateLanguage.esperanto,
    'es': TranslateLanguage.spanish,
    'et': TranslateLanguage.estonian,
    'fa': TranslateLanguage.persian,
    'fi': TranslateLanguage.finnish,
    'fr': TranslateLanguage.french,
    'ga': TranslateLanguage.irish,
    'gl': TranslateLanguage.galician,
    'gu': TranslateLanguage.gujarati,
    'he': TranslateLanguage.hebrew,
    'hi': TranslateLanguage.hindi,
    'hr': TranslateLanguage.croatian,
    'ht': TranslateLanguage.haitian,
    'hu': TranslateLanguage.hungarian,
    'id': TranslateLanguage.indonesian,
    'is': TranslateLanguage.icelandic,
    'it': TranslateLanguage.italian,
    'ja': TranslateLanguage.japanese,
    'ka': TranslateLanguage.georgian,
    'kn': TranslateLanguage.kannada,
    'ko': TranslateLanguage.korean,
    'lt': TranslateLanguage.lithuanian,
    'lv': TranslateLanguage.latvian,
    'mk': TranslateLanguage.macedonian,
    'mr': TranslateLanguage.marathi,
    'ms': TranslateLanguage.malay,
    'mt': TranslateLanguage.maltese,
    'nl': TranslateLanguage.dutch,
    'no': TranslateLanguage.norwegian,
    'pl': TranslateLanguage.polish,
    'pt': TranslateLanguage.portuguese,
    'ro': TranslateLanguage.romanian,
    'ru': TranslateLanguage.russian,
    'sk': TranslateLanguage.slovak,
    'sl': TranslateLanguage.slovenian,
    'sq': TranslateLanguage.albanian,
    'sv': TranslateLanguage.swedish,
    'sw': TranslateLanguage.swahili,
    'ta': TranslateLanguage.tamil,
    'te': TranslateLanguage.telugu,
    'th': TranslateLanguage.thai,
    'tl': TranslateLanguage.tagalog,
    'tr': TranslateLanguage.turkish,
    'uk': TranslateLanguage.ukrainian,
    'ur': TranslateLanguage.urdu,
    'vi': TranslateLanguage.vietnamese,
    'zh': TranslateLanguage.chinese,
  };

  /// Get TranslateLanguage from language code
  TranslateLanguage? _getTranslateLanguage(String code) {
    // Normalize code (handle variations like 'zh-CN')
    final normalizedCode = code.split('-').first.toLowerCase();
    return _languageMap[normalizedCode];
  }

  /// Check if a language is supported for offline translation
  bool isLanguageSupported(String languageCode) {
    return _getTranslateLanguage(languageCode) != null;
  }

  /// Check if a model is downloaded and available for offline use
  /// Supports pivot translation via English
  Future<bool> isModelAvailable(String sourceLang, String targetLang) async {
    try {
      final source = _getTranslateLanguage(sourceLang);
      final target = _getTranslateLanguage(targetLang);

      if (source == null || target == null) {
        return false;
      }

      // Direct translation if either is English
      if (sourceLang == 'en' || targetLang == 'en') {
        final sourceDownloaded = await _modelManager.isModelDownloaded(source.bcpCode);
        final targetDownloaded = await _modelManager.isModelDownloaded(target.bcpCode);
        return sourceDownloaded && targetDownloaded;
      }

      // Pivot translation via English - need source, English, and target models
      final english = _getTranslateLanguage('en')!;
      final sourceDownloaded = await _modelManager.isModelDownloaded(source.bcpCode);
      final englishDownloaded = await _modelManager.isModelDownloaded(english.bcpCode);
      final targetDownloaded = await _modelManager.isModelDownloaded(target.bcpCode);

      // All three models must be available for pivot translation
      return sourceDownloaded && englishDownloaded && targetDownloaded;
    } catch (e) {
      print('❌ Error checking model availability: $e');
      return false;
    }
  }

  /// Download a language model for offline use
  /// Returns a stream of download progress (0.0 to 1.0)
  Stream<double> downloadModel(String languageCode) async* {
    final language = _getTranslateLanguage(languageCode);
    if (language == null) {
      throw Exception('Language not supported: $languageCode');
    }

    try {
      // Check if already downloaded using BCP-47 tag
      final isDownloaded = await _modelManager.isModelDownloaded(language.bcpCode);
      if (isDownloaded) {
        yield 1.0;
        return;
      }

      // Start download
      yield 0.1; // Starting

      final success = await _modelManager.downloadModel(language.bcpCode);

      if (success) {
        yield 1.0;
        print('✅ Model downloaded: $languageCode');
      } else {
        throw Exception('Download failed for: $languageCode');
      }
    } catch (e) {
      print('❌ Error downloading model: $e');
      rethrow;
    }
  }

  /// Delete a downloaded model to free up space
  Future<bool> deleteModel(String languageCode) async {
    final language = _getTranslateLanguage(languageCode);
    if (language == null) {
      return false;
    }

    try {
      // Close any translator using this language
      _translators.removeWhere((key, translator) {
        if (key.contains(languageCode)) {
          translator.close();
          return true;
        }
        return false;
      });

      final success = await _modelManager.deleteModel(language.bcpCode);
      print(success
          ? '✅ Model deleted: $languageCode'
          : '⚠️ Failed to delete model: $languageCode');
      return success;
    } catch (e) {
      print('❌ Error deleting model: $e');
      return false;
    }
  }

  /// Translate text offline using downloaded models
  /// Supports pivot translation via English for non-English language pairs
  Future<String> translateOffline({
    required String text,
    required String sourceLang,
    required String targetLang,
  }) async {
    if (text.isEmpty) {
      return '';
    }

    final source = _getTranslateLanguage(sourceLang);
    final target = _getTranslateLanguage(targetLang);

    if (source == null) {
      throw Exception('Source language not supported: $sourceLang');
    }
    if (target == null) {
      throw Exception('Target language not supported: $targetLang');
    }

    try {
      // Direct translation if either source or target is English
      if (sourceLang == 'en' || targetLang == 'en') {
        return await _translateDirect(text, source, target, sourceLang, targetLang);
      }

      // Pivot translation via English for non-English pairs
      // Example: Vietnamese → English → Japanese
      print('🔄 Using English as pivot language: $sourceLang → en → $targetLang');

      // Step 1: Source → English
      final english = _getTranslateLanguage('en')!;
      final intermediateText = await _translateDirect(
        text,
        source,
        english,
        sourceLang,
        'en',
      );

      // Step 2: English → Target
      final finalText = await _translateDirect(
        intermediateText,
        english,
        target,
        'en',
        targetLang,
      );

      print('✅ Pivot translation: "$text" → "$intermediateText" → "$finalText"');
      return finalText;
    } catch (e) {
      print('❌ Offline translation error: $e');
      rethrow;
    }
  }

  /// Perform direct translation between two languages
  Future<String> _translateDirect(
    String text,
    TranslateLanguage source,
    TranslateLanguage target,
    String sourceLang,
    String targetLang,
  ) async {
    // Get or create translator
    final translatorKey = '${sourceLang}_$targetLang';
    var translator = _translators[translatorKey];

    if (translator == null) {
      translator = OnDeviceTranslator(
        sourceLanguage: source,
        targetLanguage: target,
      );
      _translators[translatorKey] = translator;
    }

    // Perform translation
    return await translator.translateText(text);
  }

  /// Get list of downloaded models
  Future<List<String>> getDownloadedModels() async {
    final downloaded = <String>[];

    for (final entry in _languageMap.entries) {
      try {
        final isDownloaded = await _modelManager.isModelDownloaded(entry.value.bcpCode);
        if (isDownloaded) {
          downloaded.add(entry.key);
        }
      } catch (e) {
        // Skip on error
      }
    }

    return downloaded;
  }

  /// Get list of all supported languages
  List<String> getSupportedLanguages() {
    return _languageMap.keys.toList();
  }

  /// Preload a translator for faster first translation
  Future<void> preloadTranslator(String sourceLang, String targetLang) async {
    final source = _getTranslateLanguage(sourceLang);
    final target = _getTranslateLanguage(targetLang);

    if (source == null || target == null) {
      return;
    }

    final translatorKey = '${sourceLang}_$targetLang';
    if (_translators.containsKey(translatorKey)) {
      return;
    }

    try {
      _translators[translatorKey] = OnDeviceTranslator(
        sourceLanguage: source,
        targetLanguage: target,
      );
      print('✅ Translator preloaded: $sourceLang -> $targetLang');
    } catch (e) {
      print('⚠️ Error preloading translator: $e');
    }
  }

  /// Clean up resources
  Future<void> dispose() async {
    for (final translator in _translators.values) {
      translator.close();
    }
    _translators.clear();
    print('✅ OfflineTranslationService disposed');
  }
}
