import 'app_config.dart';

/// API Configuration for Easy Translate
///
/// Centralized configuration for backend services.
/// Update AppConfig after deploying your Cloudflare Worker.
class ApiConfig {
  ApiConfig._();

  /// Cloudflare Worker base URL (from AppConfig)
  static String get workerBaseUrl => AppConfig.cloudflareWorkerUrl;

  /// Optional API key for authenticated requests (from AppConfig)
  static String? get apiKey => AppConfig.cloudflareApiKey;

  // ============================================================================
  // API Endpoints
  // ============================================================================

  /// Translation endpoint
  static String get translateUrl => '$workerBaseUrl/api/translate';

  /// Language detection endpoint
  static String get detectUrl => '$workerBaseUrl/api/detect';

  /// Health check endpoint
  static String get healthUrl => '$workerBaseUrl/api/health';

  /// Supported languages endpoint
  static String get languagesUrl => '$workerBaseUrl/api/languages';

  /// Models list endpoint
  static String get modelsUrl => '$workerBaseUrl/api/models';

  /// Get model info URL
  static String modelInfoUrl(String modelId) =>
      '$workerBaseUrl/api/models/$modelId';

  /// Get model download URL
  static String modelDownloadUrl(String modelId) =>
      '$workerBaseUrl/api/models/$modelId/download';

  // ============================================================================
  // Configuration Helpers
  // ============================================================================

  /// Check if the Worker URL has been configured
  static bool get isConfigured =>
      !workerBaseUrl.contains('your-subdomain');

  /// Get headers for API requests
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (apiKey != null) 'X-API-Key': apiKey!,
      };
}
