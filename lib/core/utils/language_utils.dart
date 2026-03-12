import '../models/language.dart';

/// Language utilities for common language operations
/// Provides methods used across multiple features
class LanguageUtils {
  LanguageUtils._(); // Private constructor to prevent instantiation

  /// Convert language name to language code
  /// Returns 'en' (English) as fallback if language not found
  ///
  /// Example:
  /// - Input: "Vietnamese" -> Output: "vi"
  /// - Input: "English" -> Output: "en"
  /// - Input: "Unknown" -> Output: "en" (fallback)
  static String getLanguageCode(String languageName) {
    try {
      final language = LanguageData.getLanguageByName(languageName);
      return language.code;
    } catch (e) {
      return 'en'; // Default to English
    }
  }

  /// Convert language code to language name
  /// Returns 'English' as fallback if language not found
  static String getLanguageName(String languageCode) {
    try {
      final language = LanguageData.getLanguageByCode(languageCode);
      return language.name;
    } catch (e) {
      return 'English'; // Default to English
    }
  }
}
