class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'EasyTranslate AI';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Multi-language translator with AI support';

  // API Keys (Should be moved to env file in production)
  static const String googleMLKitApiKey = 'YOUR_GOOGLE_ML_KIT_API_KEY';
  static const String firebaseApiKey = 'YOUR_FIREBASE_API_KEY';

  // Database
  static const String hiveBoxTranslationHistory = 'translation_history';
  static const String hiveBoxPhrasebook = 'phrasebook';
  static const String hiveBoxSettings = 'settings';
  static const String hiveBoxLanguages = 'languages';

  // SharedPreferences Keys
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserEmail = 'user_email';
  static const String keyUserId = 'user_id';
  static const String keySourceLanguage = 'source_language';
  static const String keyTargetLanguage = 'target_language';
  static const String keyIsPremium = 'is_premium';
  static const String keyThemeMode = 'theme_mode';
  static const String keyAutoDetectLanguage = 'auto_detect_language';

  // Translation Limits
  static const int freeTranslationLimit = 100;
  static const int freeDailyLimit = 50;
  static const int maxTextLength = 5000;
  static const int maxHistoryItems = 500;

  // Language Codes
  static const String defaultSourceLanguage = 'vi';
  static const String defaultTargetLanguage = 'en';
  static const String autoDetectLanguageCode = 'auto';

  // Supported Languages Count (matches Google Translate API coverage)
  static const int supportedLanguagesCount = 100;

  // Premium Features
  static const List<String> premiumFeatures = [
    'Unlimited translations',
    'Offline mode for all languages',
    'No advertisements',
    'Advanced AI models',
    'Priority support',
    'Video subtitle translation',
    'Unlimited history',
  ];

  // Animation Durations (milliseconds)
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);

  // Pagination
  static const int historyPageSize = 20;
  static const int languagePageSize = 50;

  // Camera Settings
  static const double cameraAspectRatio = 16 / 9;
  static const int cameraImageQuality = 85;

  // OCR Settings
  static const double ocrConfidenceThreshold = 0.7;

  // Speech Recognition Settings
  static const Duration speechListenDuration = Duration(seconds: 60);
  static const Duration speechPauseDuration = Duration(seconds: 2);

  // Routes
  static const String routeSplash = '/';
  static const String routeOnboarding = '/onboarding';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeForgotPassword = '/forgot-password';
  static const String routeHome = '/home';
  static const String routeTextTranslation = '/text-translation';
  static const String routeVoiceTranslation = '/voice-translation';
  static const String routeCameraTranslation = '/camera-translation';
  static const String routeARSubtitle = '/ar-subtitle';
  static const String routeHistory = '/history';
  static const String routePhrasebook = '/phrasebook';
  static const String routeSettings = '/settings';
  static const String routePremium = '/premium';
  static const String routeLanguageSettings = '/language-settings';
  static const String routeOfflineLanguages = '/offline-languages';
  static const String routeKeyboardConfig = '/keyboard-config';
  static const String routeDocumentTranslation = '/document-translation';

  // AR Subtitle & Camera Assets
  static const String arBackgroundImage =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBr-phGhkFcTwGeagH66DcLA6puGG02X6iiUa32lFKhKQJrckhZo8-TXd8IiHE9ccPpdYzvtngOYO-bYrbrgcIGydLzv_NVIeubq5w7AShQWyiN9vy5FCqL2EGomDkZJWm6D9fMBP4uUnGx10a9SSpyLhsU_ZR91gFQuirRyhAYIohuBElgH3peHTKpzZGQADr7eO1xhi6whWHRmkX6qpcFwC-k-ubekHaHMBqCyhorZqVh0qNzKANtSw9UPrxOqIULMlY1CHRkGRc';

  // AR Subtitle Modes
  static const String arModeLiveAR = 'live_ar';
  static const String arModeDocScan = 'doc_scan';

  // Language Options (for UI display)
  static const List<String> sourceLanguages = [
    'Auto-Detect',
    'Tiếng Việt',
    'English',
    '中文',
    '日本語',
    '한국어',
  ];

  static const List<String> targetLanguages = [
    'Tiếng Việt',
    'English',
    '中文',
    '日本語',
    '한국어',
  ];

  // Error Messages
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection.';
  static const String errorTranslation = 'Translation failed. Please try again.';
  static const String errorPermission = 'Permission denied.';
  static const String errorCamera = 'Camera not available.';
  static const String errorMicrophone = 'Microphone not available.';
  static const String errorOCR = 'Text recognition failed.';
  static const String errorAuth = 'Authentication failed.';
  static const String errorPremium = 'This is a premium feature.';

  // Success Messages
  static const String successTranslation = 'Translation successful';
  static const String successSaved = 'Saved successfully';
  static const String successCopied = 'Copied to clipboard';
  static const String successShared = 'Shared successfully';
}
