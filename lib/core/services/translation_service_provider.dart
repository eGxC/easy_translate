import '../../features/text_translation/data/datasources/translation_remote_datasource.dart';
import '../../features/text_translation/data/datasources/cloudflare_translation_datasource.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

/// Enum representing available translation services
enum TranslationServiceType {
  google('google', 'Google Translate'),
  cloudflare('cloudflare', 'Cloudflare AI'),
  offline('offline', 'Offline (TFLite)');

  final String code;
  final String displayName;

  const TranslationServiceType(this.code, this.displayName);

  static TranslationServiceType fromCode(String code) {
    return TranslationServiceType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => TranslationServiceType.google,
    );
  }
}

/// Translation Service Provider
///
/// Factory pattern for getting the appropriate translation data source
/// based on user settings.
///
/// Usage:
/// ```dart
/// final provider = getIt<TranslationServiceProvider>();
/// final dataSource = provider.getActiveDataSource();
/// final result = await dataSource.translateText(...);
/// ```
class TranslationServiceProvider {
  final TranslationRemoteDataSource _googleDataSource;
  final CloudflareTranslationDataSource _cloudflareDataSource;
  final SettingsCubit _settingsCubit;

  TranslationServiceProvider({
    required TranslationRemoteDataSource googleDataSource,
    required CloudflareTranslationDataSource cloudflareDataSource,
    required SettingsCubit settingsCubit,
  })  : _googleDataSource = googleDataSource,
        _cloudflareDataSource = cloudflareDataSource,
        _settingsCubit = settingsCubit;

  /// Get the currently active translation service based on settings
  TranslationServiceType get activeServiceType {
    final serviceCode = _settingsCubit.state.settings.translationService;
    return TranslationServiceType.fromCode(serviceCode);
  }

  /// Get the appropriate data source based on settings
  TranslationRemoteDataSource getActiveDataSource() {
    switch (activeServiceType) {
      case TranslationServiceType.cloudflare:
        return _cloudflareDataSource;
      case TranslationServiceType.google:
      case TranslationServiceType.offline:
        return _googleDataSource;
    }
  }

  /// Get a specific data source by type
  TranslationRemoteDataSource getDataSource(TranslationServiceType type) {
    switch (type) {
      case TranslationServiceType.cloudflare:
        return _cloudflareDataSource;
      case TranslationServiceType.google:
      case TranslationServiceType.offline:
        return _googleDataSource;
    }
  }

  /// Check if Cloudflare service is available and healthy
  Future<bool> isCloudflareAvailable() async {
    try {
      return await _cloudflareDataSource.checkHealth();
    } catch (e) {
      return false;
    }
  }

  /// Get supported languages for the active service
  Future<List<String>> getSupportedLanguages() async {
    switch (activeServiceType) {
      case TranslationServiceType.cloudflare:
        return await _cloudflareDataSource.getSupportedLanguages();
      case TranslationServiceType.google:
      case TranslationServiceType.offline:
        // Google Translate supports most languages
        // Return empty list to indicate "all languages"
        return [];
    }
  }

  /// Translate with automatic fallback
  ///
  /// Attempts translation with the active service, falls back to Google
  /// if the primary service fails.
  Future<TranslationResult> translateWithFallback({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final primarySource = getActiveDataSource();
    final primaryType = activeServiceType;

    try {
      final result = await primarySource.translateText(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      return TranslationResult(
        model: result,
        usedService: primaryType,
        usedFallback: false,
      );
    } catch (primaryError) {
      // If primary is not Google, try Google as fallback
      if (primaryType != TranslationServiceType.google) {
        try {
          final fallbackResult = await _googleDataSource.translateText(
            text: text,
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
          );

          return TranslationResult(
            model: fallbackResult,
            usedService: TranslationServiceType.google,
            usedFallback: true,
            fallbackReason: primaryError.toString(),
          );
        } catch (fallbackError) {
          // Both failed, rethrow original error
          rethrow;
        }
      }
      // Primary was Google and failed, rethrow
      rethrow;
    }
  }

  /// Get service display names for UI
  static List<ServiceOption> get availableServices => [
        ServiceOption(
          type: TranslationServiceType.google,
          name: 'Google Translate',
          description: 'Free, supports 100+ languages',
          icon: 'google',
        ),
        ServiceOption(
          type: TranslationServiceType.cloudflare,
          name: 'Cloudflare AI',
          description: 'Fast edge-based AI translation',
          icon: 'cloud',
        ),
      ];
}

/// Result of a translation with service metadata
class TranslationResult {
  final dynamic model; // TranslationModel
  final TranslationServiceType usedService;
  final bool usedFallback;
  final String? fallbackReason;

  TranslationResult({
    required this.model,
    required this.usedService,
    required this.usedFallback,
    this.fallbackReason,
  });
}

/// Service option for UI display
class ServiceOption {
  final TranslationServiceType type;
  final String name;
  final String description;
  final String icon;

  const ServiceOption({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
  });
}
