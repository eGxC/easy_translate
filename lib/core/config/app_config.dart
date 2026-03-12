/// Centralized Application Configuration
///
/// This file contains all app-wide configuration constants including:
/// - App Store IDs and Package Names
/// - Legal URLs (Terms, Privacy Policy)
/// - Support and Contact Information
/// - Feature Flags
/// - API Endpoints
///
/// Update these values before deploying to production.
class AppConfig {
  AppConfig._();

  // ============================================================================
  // App Identity
  // ============================================================================

  /// App display name
  static const String appName = 'EasyTranslate AI';

  /// App version (synced with pubspec.yaml)
  static const String appVersion = '1.0.0';

  /// Build number
  static const int buildNumber = 1;

  // ============================================================================
  // Platform Identifiers
  // ============================================================================

  /// iOS Bundle Identifier
  /// Must match value in ios/Runner.xcodeproj/project.pbxproj
  static const String iosBundleId = 'com.vibestudio.easyTranslate';

  /// Android Application ID
  /// Must match value in android/app/build.gradle.kts
  static const String androidPackageId = 'com.vibestudio.easy_translate';

  /// iOS App Store ID
  /// Get this after submitting your app to App Store Connect
  /// Format: 10-digit number (e.g., '1234567890')
  /// TODO: Update this after App Store submission
  static const String iosAppStoreId = 'YOUR_IOS_APP_ID';

  /// iOS App Store URL
  static String get iosAppStoreUrl =>
      'https://apps.apple.com/app/id$iosAppStoreId';

  /// Android Play Store URL
  static String get androidPlayStoreUrl =>
      'https://play.google.com/store/apps/details?id=$androidPackageId';

  // ============================================================================
  // Legal & Compliance URLs
  // ============================================================================

  /// Company/Developer Website
  static const String websiteUrl = 'https://vibestudio.com';

  /// Terms of Service URL
  /// Update this with your actual terms URL
  static const String termsOfServiceUrl = 'https://vibestudio.com/easytranslate/terms';

  /// Privacy Policy URL
  /// Update this with your actual privacy policy URL
  static const String privacyPolicyUrl = 'https://vibestudio.com/easytranslate/privacy';

  /// Cookie Policy URL (optional)
  static const String cookiePolicyUrl = 'https://vibestudio.com/easytranslate/cookies';

  /// End User License Agreement URL (optional)
  static const String eulaUrl = 'https://vibestudio.com/easytranslate/eula';

  // ============================================================================
  // Support & Contact
  // ============================================================================

  /// Support Email
  static const String supportEmail = 'support@vibestudio.com';

  /// Feedback Email
  static const String feedbackEmail = 'feedback@vibestudio.com';

  /// Help Center URL
  static const String helpCenterUrl = 'https://vibestudio.com/easytranslate/help';

  /// FAQ URL
  static const String faqUrl = 'https://vibestudio.com/easytranslate/faq';

  // ============================================================================
  // Social Media & Community
  // ============================================================================

  /// Facebook Page
  static const String facebookUrl = 'https://facebook.com/vibestudio';

  /// Twitter/X Profile
  static const String twitterUrl = 'https://twitter.com/vibestudio';

  /// Instagram Profile
  static const String instagramUrl = 'https://instagram.com/vibestudio';

  /// LinkedIn Profile
  static const String linkedinUrl = 'https://linkedin.com/company/vibestudio';

  /// YouTube Channel
  static const String youtubeUrl = 'https://youtube.com/@vibestudio';

  // ============================================================================
  // Backend & API Configuration
  // ============================================================================

  /// Appwrite Endpoint
  static const String appwriteEndpoint = 'https://cloud.appwrite.io/v1';

  /// Appwrite Project ID
  /// Get this from your Appwrite Console
  static const String appwriteProjectId = 'YOUR_APPWRITE_PROJECT_ID';

  /// Cloudflare Worker Base URL
  /// Update this after deploying your Cloudflare Worker
  /// Format: https://easy-translate-ai.YOUR-SUBDOMAIN.workers.dev
  static const String cloudflareWorkerUrl =
      'https://easy-translate-ai.your-subdomain.workers.dev';

  /// Cloudflare Worker API Key (optional)
  /// Set this if you configured API_KEY in your Worker
  static const String? cloudflareApiKey = null;

  // ============================================================================
  // Feature Flags
  // ============================================================================

  /// Enable Cloudflare Worker for translation
  /// Set to false to use Google Translate API only
  static const bool enableCloudflareWorker = false;

  /// Enable offline translation
  static const bool enableOfflineTranslation = true;

  /// Enable voice translation
  static const bool enableVoiceTranslation = true;

  /// Enable camera/AR translation
  static const bool enableCameraTranslation = true;

  /// Enable document translation
  static const bool enableDocumentTranslation = false; // Coming soon

  /// Enable premium features
  static const bool enablePremiumFeatures = true;

  /// Enable analytics (if you add analytics later)
  static const bool enableAnalytics = false;

  /// Enable crash reporting (if you add crash reporting later)
  static const bool enableCrashReporting = false;

  /// Enable debug features in release mode
  static const bool enableDebugFeaturesInRelease = false;

  // ============================================================================
  // Translation Service Configuration
  // ============================================================================

  /// Default translation service
  /// Options: 'google', 'cloudflare'
  static const String defaultTranslationService = 'google';

  /// Max characters per translation request
  static const int maxTranslationLength = 5000;

  /// Translation cache duration (in days)
  static const int translationCacheDays = 30;

  /// Max history items to store
  static const int maxHistoryItems = 1000;

  // ============================================================================
  // Premium & In-App Purchase Configuration
  // ============================================================================

  /// Premium subscription product IDs
  static const List<String> premiumProductIds = [
    'com.vibestudio.easytranslate.premium.monthly',
    'com.vibestudio.easytranslate.premium.yearly',
    'com.vibestudio.easytranslate.premium.lifetime',
  ];

  /// Premium features list
  static const List<String> premiumFeatures = [
    'Unlimited translations',
    'Offline translation',
    'Camera translation',
    'Document translation',
    'Ad-free experience',
    'Priority support',
  ];

  // ============================================================================
  // UI Configuration
  // ============================================================================

  /// Show onboarding to new users
  static const bool showOnboarding = true;

  /// Number of onboarding screens
  static const int onboardingScreenCount = 3;

  /// Enable dark mode by default
  static const bool defaultToDarkMode = true;

  /// Enable haptic feedback
  static const bool enableHapticFeedback = true;

  // ============================================================================
  // Development & Testing
  // ============================================================================

  /// Is this a development build
  static const bool isDevelopment = bool.fromEnvironment('DEVELOPMENT', defaultValue: false);

  /// Is this a staging build
  static const bool isStaging = bool.fromEnvironment('STAGING', defaultValue: false);

  /// Is this a production build
  static const bool isProduction = bool.fromEnvironment('PRODUCTION', defaultValue: true);

  /// Test user email (for development)
  static const String? testUserEmail = isDevelopment ? 'test@easytranslate.ai' : null;

  // ============================================================================
  // Validation Helpers
  // ============================================================================

  /// Check if App Store IDs are configured
  static bool get isAppStoreConfigured => !iosAppStoreId.contains('YOUR_');

  /// Check if Appwrite is configured
  static bool get isAppwriteConfigured => !appwriteProjectId.contains('YOUR_');

  /// Check if Cloudflare Worker is configured
  static bool get isCloudflareConfigured =>
      !cloudflareWorkerUrl.contains('your-subdomain');

  /// Check if all critical configs are set
  static bool get isFullyConfigured =>
      isAppStoreConfigured && isAppwriteConfigured;

  /// Get list of missing configurations
  static List<String> get missingConfigurations {
    final missing = <String>[];
    if (!isAppStoreConfigured) missing.add('iOS App Store ID');
    if (!isAppwriteConfigured) missing.add('Appwrite Project ID');
    if (enableCloudflareWorker && !isCloudflareConfigured) {
      missing.add('Cloudflare Worker URL');
    }
    return missing;
  }

  /// Print configuration status (for development)
  static void printConfigStatus() {
    print('==================================================');
    print('📱 EasyTranslate AI Configuration Status');
    print('==================================================');
    print('App Version: $appVersion ($buildNumber)');
    print('Environment: ${isDevelopment ? 'Development' : isStaging ? 'Staging' : 'Production'}');
    print('');
    print('Platform Identifiers:');
    print('  iOS Bundle: $iosBundleId');
    print('  Android Package: $androidPackageId');
    print('  iOS App Store ID: ${isAppStoreConfigured ? iosAppStoreId : '❌ NOT SET'}');
    print('');
    print('Backend Services:');
    print('  Appwrite: ${isAppwriteConfigured ? '✅ Configured' : '❌ NOT SET'}');
    print('  Cloudflare: ${isCloudflareConfigured ? '✅ Configured' : '⚠️  Using Google Translate only'}');
    print('');
    print('Feature Flags:');
    print('  Offline Translation: ${enableOfflineTranslation ? '✅' : '❌'}');
    print('  Voice Translation: ${enableVoiceTranslation ? '✅' : '❌'}');
    print('  Camera Translation: ${enableCameraTranslation ? '✅' : '❌'}');
    print('  Document Translation: ${enableDocumentTranslation ? '✅' : '❌'}');
    print('  Premium Features: ${enablePremiumFeatures ? '✅' : '❌'}');
    print('');
    if (missingConfigurations.isNotEmpty) {
      print('⚠️  Missing Configurations:');
      for (final config in missingConfigurations) {
        print('  - $config');
      }
    } else {
      print('✅ All critical configurations are set!');
    }
    print('==================================================');
  }
}
