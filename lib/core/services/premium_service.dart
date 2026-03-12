import 'package:flutter/foundation.dart';
import '../../features/auth/domain/entities/user_entity.dart';

/// Service for managing premium features and user quotas
class PremiumService {
  // Free user limits
  static const int freeTranslationLimit = 100;
  static const int freeDailyLimit = 50;
  static const int freeHistoryLimit = 100;
  static const int freePhrasebookLimit = 20;
  static const int freeDownloadedLanguages = 2;

  /// Check if user can use offline translation feature
  static bool canUseOfflineTranslation(UserEntity? user) {
    final canUse = user?.hasActivePremium ?? false;
    if (!canUse) {
      debugPrint('⚠️ Offline translation requires Premium');
    }
    return canUse;
  }

  /// Check if user can use video subtitle feature
  static bool canUseVideoSubtitle(UserEntity? user) {
    final canUse = user?.hasActivePremium ?? false;
    if (!canUse) {
      debugPrint('⚠️ Video subtitle requires Premium');
    }
    return canUse;
  }

  /// Check if user can use advanced AI features
  static bool canUseAdvancedAI(UserEntity? user) {
    final canUse = user?.hasActivePremium ?? false;
    if (!canUse) {
      debugPrint('⚠️ Advanced AI requires Premium');
    }
    return canUse;
  }

  /// Check if user can save more items (history or phrasebook)
  static bool canSaveMore(
    UserEntity? user,
    int currentCount, {
    bool isHistory = true,
  }) {
    // Premium users have unlimited saves
    if (user?.hasActivePremium ?? false) {
      return true;
    }

    // Free users have limits
    final limit = isHistory ? freeHistoryLimit : freePhrasebookLimit;
    final canSave = currentCount < limit;

    if (!canSave) {
      debugPrint('⚠️ ${isHistory ? 'History' : 'Phrasebook'} limit reached: $currentCount/$limit');
    }

    return canSave;
  }

  /// Check if user can download offline language models
  static bool canDownloadLanguage(UserEntity? user, int downloadedCount) {
    // Premium users can download unlimited languages
    if (user?.hasActivePremium ?? false) {
      return true;
    }

    // Free users can only download limited languages
    final canDownload = downloadedCount < freeDownloadedLanguages;

    if (!canDownload) {
      debugPrint('⚠️ Offline language limit reached: $downloadedCount/$freeDownloadedLanguages');
    }

    return canDownload;
  }

  /// Check if user can perform translation
  /// Returns true if user can translate, false if limit reached
  static Future<bool> canTranslate(
    UserEntity? user,
    int translationCount,
  ) async {
    // Premium users have unlimited translations
    if (user?.hasActivePremium ?? false) {
      return true;
    }

    // Free users have translation limits
    final canTranslate = translationCount < freeTranslationLimit;

    if (!canTranslate) {
      debugPrint('⚠️ Translation limit reached: $translationCount/$freeTranslationLimit');
    }

    return canTranslate;
  }

  /// Get remaining translations for current user
  static int getRemainingTranslations(UserEntity? user, int translationCount) {
    if (user?.hasActivePremium ?? false) {
      return -1; // Unlimited (represented as -1)
    }
    return (freeTranslationLimit - translationCount).clamp(0, freeTranslationLimit);
  }

  /// Get limit text for UI display
  static String getLimitText(
    UserEntity? user,
    int current,
    int limit, {
    String featureName = 'Items',
  }) {
    if (user?.hasActivePremium ?? false) {
      return '∞ Unlimited';
    }
    return '$current/$limit $featureName';
  }

  /// Check if user should see premium upsell banner
  static bool shouldShowPremiumBanner(UserEntity? user) {
    return !(user?.hasActivePremium ?? false);
  }

  /// Get premium feature description
  static String getPremiumFeatureDescription(String feature) {
    final descriptions = {
      'offline_translation': 'Translate offline with AI-powered language models',
      'video_subtitle': 'Add real-time subtitles to videos',
      'advanced_ai': 'Access advanced AI features for more accurate translations',
      'unlimited_history': 'Save unlimited translation history',
      'unlimited_phrasebook': 'Create unlimited phrase collections',
      'multiple_languages': 'Download and use multiple language models offline',
      'priority_support': 'Get priority customer support',
      'no_ads': 'Enjoy the app without advertisements',
    };
    return descriptions[feature] ?? 'Premium feature';
  }
}
