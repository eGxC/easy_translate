import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/api_config.dart';
import '../../../core/services/translation_service_provider.dart';
import '../../../features/settings/presentation/cubit/settings_cubit.dart';
import '../data/datasources/cloudflare_translation_datasource.dart';
import '../data/datasources/translation_remote_datasource.dart';

final getIt = GetIt.instance;

/// Translation Module for Dependency Injection
///
/// Registers all translation-related services including:
/// - Cloudflare AI Translation DataSource
/// - Translation Service Provider (factory/strategy pattern)
@module
abstract class TranslationInjectionModule {
  /// Cloudflare Translation DataSource
  ///
  /// Configuration can be overridden via environment variables or settings.
  /// Default URL should be updated after deploying the Cloudflare Worker.
  @lazySingleton
  CloudflareTranslationDataSource cloudflareTranslationDataSource(
    SharedPreferences prefs,
  ) {
    // Read configuration from SharedPreferences, fallback to ApiConfig
    final baseUrl = prefs.getString('cloudflare_api_url') ??
        ApiConfig.workerBaseUrl;
    final apiKey = prefs.getString('cloudflare_api_key') ?? ApiConfig.apiKey;

    return CloudflareTranslationDataSource(
      baseUrl: baseUrl,
      apiKey: apiKey,
    );
  }

  /// Translation Service Provider
  ///
  /// Factory pattern to get the appropriate translation service
  /// based on user settings.
  @lazySingleton
  TranslationServiceProvider translationServiceProvider(
    TranslationRemoteDataSource googleDataSource,
    CloudflareTranslationDataSource cloudflareDataSource,
    SettingsCubit settingsCubit,
  ) {
    return TranslationServiceProvider(
      googleDataSource: googleDataSource,
      cloudflareDataSource: cloudflareDataSource,
      settingsCubit: settingsCubit,
    );
  }
}
