import 'package:translator/translator.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/foundation.dart';

/// Language detection service
/// Uses Unicode script-based heuristics and translator API for robust detection
/// Supports 40+ languages through script and character pattern analysis
@lazySingleton
class LanguageDetectionService {
  final GoogleTranslator _translator = GoogleTranslator();

  // ==================== Script Detection Patterns ====================

  /// Vietnamese diacritical marks - unique to Vietnamese
  static final RegExp _vietnamesePattern = RegExp(
    r'[ăơưđàáảãạèéẻẽẹìíỉĩịòóỏõọùúủũụỳýỷỹỵÀÁẢÃẠÈÉẺẼẸÌÍỈĨỊÒÓỎÕỌÙÚỦŨỤỲÝỶỸỴĂƠƯĐ]',
  );

  /// Chinese characters (CJK Unified Ideographs)
  static final RegExp _chinesePattern = RegExp(
    r'[\u4e00-\u9fff\u3400-\u4dbf]',
  );

  /// Japanese Hiragana and Katakana
  static final RegExp _japanesePattern = RegExp(
    r'[\u3040-\u309f\u30a0-\u30ff]',
  );

  /// Korean Hangul
  static final RegExp _koreanPattern = RegExp(
    r'[\uac00-\ud7af\u1100-\u11ff]',
  );

  /// Arabic script
  static final RegExp _arabicPattern = RegExp(
    r'[\u0600-\u06ff\u0750-\u077f]',
  );

  /// Hebrew script
  static final RegExp _hebrewPattern = RegExp(
    r'[\u0590-\u05ff]',
  );

  /// Thai script
  static final RegExp _thaiPattern = RegExp(
    r'[\u0e00-\u0e7f]',
  );

  /// Hindi/Devanagari script
  static final RegExp _hindiPattern = RegExp(
    r'[\u0900-\u097f]',
  );

  /// Cyrillic script (Russian, Ukrainian, Bulgarian, etc.)
  static final RegExp _cyrillicPattern = RegExp(
    r'[\u0400-\u04ff]',
  );

  /// Greek script
  static final RegExp _greekPattern = RegExp(
    r'[\u0370-\u03ff]',
  );

  /// Common English words for quick detection
  static const List<String> _commonEnglishWords = [
    'the', 'a', 'is', 'are', 'have', 'has', 'been', 'hello', 'hi',
    'what', 'how', 'can', 'do', 'does', 'would', 'should', 'could',
    'must', 'may', 'might', 'will', 'shall', 'want', 'need', 'like',
    'love', 'help', 'please', 'thank', 'yes', 'no', 'and', 'or', 'but',
  ];

  /// Common Spanish words
  static const List<String> _commonSpanishWords = [
    'el', 'la', 'los', 'las', 'un', 'una', 'es', 'son', 'está',
    'hola', 'qué', 'cómo', 'dónde', 'cuándo', 'por', 'para', 'con',
  ];

  /// Common French words
  static const List<String> _commonFrenchWords = [
    'le', 'la', 'les', 'un', 'une', 'est', 'sont', 'bonjour',
    'merci', 'oui', 'non', 'avec', 'pour', 'dans', 'sur', 'qui',
  ];

  /// Common German words
  static const List<String> _commonGermanWords = [
    'der', 'die', 'das', 'ein', 'eine', 'ist', 'sind', 'hallo',
    'danke', 'ja', 'nein', 'mit', 'für', 'auf', 'und', 'oder',
  ];

  /// Common Indonesian words
  static const List<String> _commonIndonesianWords = [
    'saya', 'anda', 'ini', 'itu', 'dan', 'atau', 'yang', 'untuk',
    'dengan', 'tidak', 'ada', 'bisa', 'akan', 'sudah', 'halo', 'terima',
  ];


  // ==================== Detection Methods ====================

  /// Detect language from text using script analysis
  /// Returns language code (e.g., 'en', 'vi', 'zh') or null if uncertain
  Future<String?> detectLanguage(String text) async {
    if (text.trim().isEmpty) return null;

    // Try fast script-based detection first
    final scriptResult = _detectByScript(text);
    if (scriptResult != null) {
      return scriptResult;
    }

    // Try word-based detection for Latin script languages
    final wordResult = _detectByWords(text);
    if (wordResult != null) {
      return wordResult;
    }

    // Fall back to Google Translate API for detection
    try {
      final translation = await _translator.translate(
        text,
        from: 'auto',
        to: 'en',
      );
      // The translator returns the detected source language
      final detectedLang = translation.sourceLanguage.code;
      if (detectedLang.isNotEmpty && detectedLang != 'auto') {
        return detectedLang;
      }
    } catch (e) {
      debugPrint('⚠️ Language detection API error: $e');
    }

    return null;
  }

  /// Quick synchronous language detection using only script/pattern analysis
  /// Suitable for real-time detection in high-frequency updates
  String? detectLanguageSync(String text) {
    if (text.trim().isEmpty) return null;

    // Script-based detection
    final scriptResult = _detectByScript(text);
    if (scriptResult != null) return scriptResult;

    // Word-based detection for Latin scripts
    return _detectByWords(text);
  }

  /// Detect language by Unicode script patterns
  String? _detectByScript(String text) {
    // Vietnamese (unique diacritics)
    if (_vietnamesePattern.hasMatch(text)) return 'vi';

    // Japanese (Hiragana/Katakana - check before Chinese)
    if (_japanesePattern.hasMatch(text)) return 'ja';

    // Korean (Hangul)
    if (_koreanPattern.hasMatch(text)) return 'ko';

    // Chinese (CJK characters without Japanese kana)
    if (_chinesePattern.hasMatch(text) && !_japanesePattern.hasMatch(text)) {
      return 'zh';
    }

    // Arabic
    if (_arabicPattern.hasMatch(text)) return 'ar';

    // Hebrew
    if (_hebrewPattern.hasMatch(text)) return 'he';

    // Thai
    if (_thaiPattern.hasMatch(text)) return 'th';

    // Hindi/Devanagari
    if (_hindiPattern.hasMatch(text)) return 'hi';

    // Cyrillic (Russian by default - most common)
    if (_cyrillicPattern.hasMatch(text)) return 'ru';

    // Greek
    if (_greekPattern.hasMatch(text)) return 'el';

    return null;
  }

  /// Detect language by common word patterns (for Latin script languages)
  String? _detectByWords(String text) {
    final lowerText = text.toLowerCase();
    final words = lowerText.split(RegExp(r'\s+'));

    // Count matches for each language
    int englishMatches = 0;
    int spanishMatches = 0;
    int frenchMatches = 0;
    int germanMatches = 0;
    int indonesianMatches = 0;

    for (final word in words) {
      if (_commonEnglishWords.contains(word)) englishMatches++;
      if (_commonSpanishWords.contains(word)) spanishMatches++;
      if (_commonFrenchWords.contains(word)) frenchMatches++;
      if (_commonGermanWords.contains(word)) germanMatches++;
      if (_commonIndonesianWords.contains(word)) indonesianMatches++;
    }

    // Return the language with most matches (minimum 2 matches required)
    final matches = {
      'en': englishMatches,
      'es': spanishMatches,
      'fr': frenchMatches,
      'de': germanMatches,
      'id': indonesianMatches,
    };

    final best = matches.entries
        .where((e) => e.value >= 2)
        .fold<MapEntry<String, int>?>(null, (prev, curr) {
      if (prev == null || curr.value > prev.value) return curr;
      return prev;
    });

    return best?.key;
  }

  /// Detect language with confidence score
  /// Returns a map with language code and confidence (0.0 to 1.0)
  Future<Map<String, dynamic>> detectLanguageWithConfidence(String text) async {
    if (text.trim().isEmpty) {
      return {'language': null, 'confidence': 0.0};
    }

    // Script-based detection (high confidence)
    final patterns = <String, RegExp>{
      'vi': _vietnamesePattern,
      'ja': _japanesePattern,
      'ko': _koreanPattern,
      'zh': _chinesePattern,
      'ar': _arabicPattern,
      'he': _hebrewPattern,
      'th': _thaiPattern,
      'hi': _hindiPattern,
      'ru': _cyrillicPattern,
      'el': _greekPattern,
    };

    for (final entry in patterns.entries) {
      if (entry.value.hasMatch(text)) {
        final matchCount = entry.value.allMatches(text).length;
        final confidence = (matchCount / text.length * 5).clamp(0.5, 1.0);
        return {'language': entry.key, 'confidence': confidence};
      }
    }

    // Word-based detection (medium confidence)
    final wordResult = _detectByWords(text);
    if (wordResult != null) {
      return {'language': wordResult, 'confidence': 0.6};
    }

    // API-based detection as fallback
    final apiResult = await detectLanguage(text);
    if (apiResult != null) {
      return {'language': apiResult, 'confidence': 0.7};
    }

    return {'language': null, 'confidence': 0.0};
  }

  /// Get confidence threshold for auto-detection
  /// Below this, manual language selection is recommended
  static const double confidenceThreshold = 0.5;
}
