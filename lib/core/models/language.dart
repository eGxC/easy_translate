import 'package:equatable/equatable.dart';

class Language extends Equatable {
  final String code;
  final String name;
  final String nativeName;
  final bool isDownloaded;
  final bool isSupported;

  const Language({
    required this.code,
    required this.name,
    required this.nativeName,
    this.isDownloaded = false,
    this.isSupported = true,
  });

  Language copyWith({
    String? code,
    String? name,
    String? nativeName,
    bool? isDownloaded,
    bool? isSupported,
  }) {
    return Language(
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isSupported: isSupported ?? this.isSupported,
    );
  }

  @override
  List<Object?> get props => [code, name, nativeName, isDownloaded, isSupported];
}

class LanguageData {
  /// Supported languages list - covers 100+ languages from Google Translate API
  /// Organized by region for easier maintenance
  static const List<Map<String, String>> supportedLanguages = [
    // Special
    {'code': 'auto', 'name': 'Auto Detect', 'native': 'Auto'},

    // Major World Languages
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'vi', 'name': 'Vietnamese', 'native': 'Tiếng Việt'},
    {'code': 'zh', 'name': 'Chinese', 'native': '中文'},
    {'code': 'zh-CN', 'name': 'Chinese (Simplified)', 'native': '简体中文'},
    {'code': 'zh-TW', 'name': 'Chinese (Traditional)', 'native': '繁體中文'},
    {'code': 'ja', 'name': 'Japanese', 'native': '日本語'},
    {'code': 'ko', 'name': 'Korean', 'native': '한국어'},
    {'code': 'es', 'name': 'Spanish', 'native': 'Español'},
    {'code': 'fr', 'name': 'French', 'native': 'Français'},
    {'code': 'de', 'name': 'German', 'native': 'Deutsch'},
    {'code': 'pt', 'name': 'Portuguese', 'native': 'Português'},
    {'code': 'pt-BR', 'name': 'Portuguese (Brazil)', 'native': 'Português (Brasil)'},
    {'code': 'ru', 'name': 'Russian', 'native': 'Русский'},
    {'code': 'ar', 'name': 'Arabic', 'native': 'العربية'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी'},

    // Western European
    {'code': 'it', 'name': 'Italian', 'native': 'Italiano'},
    {'code': 'nl', 'name': 'Dutch', 'native': 'Nederlands'},
    {'code': 'sv', 'name': 'Swedish', 'native': 'Svenska'},
    {'code': 'da', 'name': 'Danish', 'native': 'Dansk'},
    {'code': 'no', 'name': 'Norwegian', 'native': 'Norsk'},
    {'code': 'fi', 'name': 'Finnish', 'native': 'Suomi'},
    {'code': 'is', 'name': 'Icelandic', 'native': 'Íslenska'},
    {'code': 'ga', 'name': 'Irish', 'native': 'Gaeilge'},
    {'code': 'cy', 'name': 'Welsh', 'native': 'Cymraeg'},
    {'code': 'gd', 'name': 'Scottish Gaelic', 'native': 'Gàidhlig'},

    // Eastern European
    {'code': 'pl', 'name': 'Polish', 'native': 'Polski'},
    {'code': 'cs', 'name': 'Czech', 'native': 'Čeština'},
    {'code': 'sk', 'name': 'Slovak', 'native': 'Slovenčina'},
    {'code': 'hu', 'name': 'Hungarian', 'native': 'Magyar'},
    {'code': 'ro', 'name': 'Romanian', 'native': 'Română'},
    {'code': 'bg', 'name': 'Bulgarian', 'native': 'Български'},
    {'code': 'uk', 'name': 'Ukrainian', 'native': 'Українська'},
    {'code': 'be', 'name': 'Belarusian', 'native': 'Беларуская'},
    {'code': 'hr', 'name': 'Croatian', 'native': 'Hrvatski'},
    {'code': 'sr', 'name': 'Serbian', 'native': 'Српски'},
    {'code': 'sl', 'name': 'Slovenian', 'native': 'Slovenščina'},
    {'code': 'mk', 'name': 'Macedonian', 'native': 'Македонски'},
    {'code': 'bs', 'name': 'Bosnian', 'native': 'Bosanski'},
    {'code': 'sq', 'name': 'Albanian', 'native': 'Shqip'},

    // Baltic
    {'code': 'lt', 'name': 'Lithuanian', 'native': 'Lietuvių'},
    {'code': 'lv', 'name': 'Latvian', 'native': 'Latviešu'},
    {'code': 'et', 'name': 'Estonian', 'native': 'Eesti'},

    // Mediterranean
    {'code': 'el', 'name': 'Greek', 'native': 'Ελληνικά'},
    {'code': 'tr', 'name': 'Turkish', 'native': 'Türkçe'},
    {'code': 'mt', 'name': 'Maltese', 'native': 'Malti'},
    {'code': 'ca', 'name': 'Catalan', 'native': 'Català'},
    {'code': 'eu', 'name': 'Basque', 'native': 'Euskara'},
    {'code': 'gl', 'name': 'Galician', 'native': 'Galego'},

    // Middle East & Central Asia
    {'code': 'he', 'name': 'Hebrew', 'native': 'עברית'},
    {'code': 'fa', 'name': 'Persian', 'native': 'فارسی'},
    {'code': 'ur', 'name': 'Urdu', 'native': 'اردو'},
    {'code': 'ps', 'name': 'Pashto', 'native': 'پښتو'},
    {'code': 'ku', 'name': 'Kurdish', 'native': 'Kurdî'},
    {'code': 'az', 'name': 'Azerbaijani', 'native': 'Azərbaycan'},
    {'code': 'uz', 'name': 'Uzbek', 'native': 'Oʻzbek'},
    {'code': 'kk', 'name': 'Kazakh', 'native': 'Қазақ'},
    {'code': 'ky', 'name': 'Kyrgyz', 'native': 'Кыргызча'},
    {'code': 'tg', 'name': 'Tajik', 'native': 'Тоҷикӣ'},
    {'code': 'tk', 'name': 'Turkmen', 'native': 'Türkmen'},
    {'code': 'hy', 'name': 'Armenian', 'native': 'Hayeren'},
    {'code': 'ka', 'name': 'Georgian', 'native': 'ქართული'},

    // South Asia
    {'code': 'bn', 'name': 'Bengali', 'native': 'বাংলা'},
    {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்'},
    {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు'},
    {'code': 'mr', 'name': 'Marathi', 'native': 'मराठी'},
    {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી'},
    {'code': 'kn', 'name': 'Kannada', 'native': 'ಕನ್ನಡ'},
    {'code': 'ml', 'name': 'Malayalam', 'native': 'മലയാളം'},
    {'code': 'pa', 'name': 'Punjabi', 'native': 'ਪੰਜਾਬੀ'},
    {'code': 'or', 'name': 'Odia', 'native': 'ଓଡ଼ିଆ'},
    {'code': 'si', 'name': 'Sinhala', 'native': 'සිංහල'},
    {'code': 'ne', 'name': 'Nepali', 'native': 'नेपाली'},

    // Southeast Asia
    {'code': 'th', 'name': 'Thai', 'native': 'ไทย'},
    {'code': 'id', 'name': 'Indonesian', 'native': 'Bahasa Indonesia'},
    {'code': 'ms', 'name': 'Malay', 'native': 'Bahasa Melayu'},
    {'code': 'tl', 'name': 'Tagalog', 'native': 'Tagalog'},
    {'code': 'my', 'name': 'Myanmar (Burmese)', 'native': 'မြန်မာ'},
    {'code': 'km', 'name': 'Khmer', 'native': 'ខ្មែរ'},
    {'code': 'lo', 'name': 'Lao', 'native': 'ລາວ'},
    {'code': 'jw', 'name': 'Javanese', 'native': 'Basa Jawa'},
    {'code': 'su', 'name': 'Sundanese', 'native': 'Basa Sunda'},
    {'code': 'ceb', 'name': 'Cebuano', 'native': 'Cebuano'},

    // East Asia (additional)
    {'code': 'mn', 'name': 'Mongolian', 'native': 'Монгол'},

    // African Languages
    {'code': 'sw', 'name': 'Swahili', 'native': 'Kiswahili'},
    {'code': 'am', 'name': 'Amharic', 'native': 'አማርኛ'},
    {'code': 'ha', 'name': 'Hausa', 'native': 'Hausa'},
    {'code': 'ig', 'name': 'Igbo', 'native': 'Igbo'},
    {'code': 'yo', 'name': 'Yoruba', 'native': 'Yorùbá'},
    {'code': 'zu', 'name': 'Zulu', 'native': 'isiZulu'},
    {'code': 'xh', 'name': 'Xhosa', 'native': 'isiXhosa'},
    {'code': 'af', 'name': 'Afrikaans', 'native': 'Afrikaans'},
    {'code': 'so', 'name': 'Somali', 'native': 'Soomaali'},
    {'code': 'mg', 'name': 'Malagasy', 'native': 'Malagasy'},
    {'code': 'rw', 'name': 'Kinyarwanda', 'native': 'Ikinyarwanda'},
    {'code': 'sn', 'name': 'Shona', 'native': 'chiShona'},
    {'code': 'ny', 'name': 'Chichewa', 'native': 'Chichewa'},

    // Other Languages
    {'code': 'eo', 'name': 'Esperanto', 'native': 'Esperanto'},
    {'code': 'la', 'name': 'Latin', 'native': 'Latina'},
    {'code': 'haw', 'name': 'Hawaiian', 'native': 'ʻŌlelo Hawaiʻi'},
    {'code': 'mi', 'name': 'Maori', 'native': 'Te Reo Māori'},
    {'code': 'sm', 'name': 'Samoan', 'native': 'Gagana Samoa'},
    {'code': 'ht', 'name': 'Haitian Creole', 'native': 'Kreyòl Ayisyen'},
    {'code': 'lb', 'name': 'Luxembourgish', 'native': 'Lëtzebuergesch'},
    {'code': 'fy', 'name': 'Frisian', 'native': 'Frysk'},
    {'code': 'co', 'name': 'Corsican', 'native': 'Corsu'},
  ];

  static List<Language> get languages {
    return supportedLanguages
        .map((lang) => Language(
              code: lang['code']!,
              name: lang['name']!,
              nativeName: lang['native']!,
            ))
        .toList();
  }

  static Language getLanguageByCode(String code) {
    try {
      final langData = supportedLanguages.firstWhere(
        (lang) => lang['code'] == code,
        orElse: () => supportedLanguages[1], // Default to English
      );
      return Language(
        code: langData['code']!,
        name: langData['name']!,
        nativeName: langData['native']!,
      );
    } catch (e) {
      return Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      );
    }
  }

  static Language getLanguageByName(String name) {
    try {
      final langData = supportedLanguages.firstWhere(
        (lang) => lang['name'] == name,
        orElse: () => supportedLanguages[1], // Default to English
      );
      return Language(
        code: langData['code']!,
        name: langData['name']!,
        nativeName: langData['native']!,
      );
    } catch (e) {
      return Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      );
    }
  }

  // ==================== Speech Recognition Locale Mappings ====================

  /// Map language codes to speech recognition locale IDs
  /// Used by voice translation and speech-to-text features
  static const Map<String, String> speechLocaleMap = {
    // Major languages
    'en': 'en-US',
    'vi': 'vi-VN',
    'zh': 'zh-CN',
    'zh-CN': 'zh-CN',
    'zh-TW': 'zh-TW',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    // European languages
    'fr': 'fr-FR',
    'de': 'de-DE',
    'es': 'es-ES',
    'it': 'it-IT',
    'pt': 'pt-PT',
    'pt-BR': 'pt-BR',
    'ru': 'ru-RU',
    'nl': 'nl-NL',
    'pl': 'pl-PL',
    'tr': 'tr-TR',
    'sv': 'sv-SE',
    'da': 'da-DK',
    'no': 'nb-NO',
    'fi': 'fi-FI',
    'cs': 'cs-CZ',
    'el': 'el-GR',
    'uk': 'uk-UA',
    'ro': 'ro-RO',
    'hu': 'hu-HU',
    'sk': 'sk-SK',
    'bg': 'bg-BG',
    'hr': 'hr-HR',
    'sr': 'sr-RS',
    'lt': 'lt-LT',
    'lv': 'lv-LV',
    'et': 'et-EE',
    'sl': 'sl-SI',
    'ca': 'ca-ES',
    // Asian languages
    'th': 'th-TH',
    'hi': 'hi-IN',
    'id': 'id-ID',
    'ms': 'ms-MY',
    'tl': 'fil-PH',
    // Middle Eastern languages
    'ar': 'ar-SA',
    'he': 'he-IL',
    'fa': 'fa-IR',
  };

  /// Get speech recognition locale for a language code
  /// Returns null if no mapping exists
  static String? getSpeechLocale(String languageCode) {
    return speechLocaleMap[languageCode];
  }

  // ==================== Offline Model Sizes ====================

  /// Estimated model sizes for offline translation (in MB)
  /// Larger for complex scripts, smaller for Latin-based
  static const Map<String, int> modelSizesMB = {
    'en': 45, 'vi': 42, 'zh': 68, 'zh-CN': 68, 'zh-TW': 65,
    'ja': 72, 'ko': 58, 'fr': 46, 'de': 44, 'es': 48,
    'it': 43, 'pt': 47, 'pt-BR': 47, 'ru': 52, 'ar': 55,
    'th': 49, 'hi': 51, 'id': 38, 'ms': 36, 'tl': 35,
    'nl': 41, 'pl': 44, 'tr': 43, 'sv': 39, 'da': 37,
    'no': 38, 'fi': 40, 'cs': 42, 'el': 48, 'he': 46,
    'uk': 50, 'ro': 41, 'hu': 43, 'sk': 40, 'bg': 45,
    'hr': 39, 'sr': 41, 'lt': 38, 'lv': 37, 'et': 36, 'sl': 38,
  };

  /// Get model size string for display (e.g., "45 MB")
  static String getModelSize(String languageCode) {
    final sizeMB = modelSizesMB[languageCode] ?? 40;
    return '$sizeMB MB';
  }

  // ==================== Bundled Languages ====================

  /// Languages pre-bundled with the app (cannot be deleted)
  static const Set<String> bundledLanguages = {'en', 'vi'};

  /// Check if a language is bundled with the app
  static bool isBundled(String languageCode) {
    return bundledLanguages.contains(languageCode);
  }
}
