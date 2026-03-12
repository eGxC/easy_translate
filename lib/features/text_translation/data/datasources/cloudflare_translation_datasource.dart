import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/translation_model.dart';
import 'translation_remote_datasource.dart';

/// Cloudflare Workers AI Translation Data Source
///
/// Uses Cloudflare Workers AI (M2M100-1.2B model) for translation.
/// Supports 100+ languages with edge-based processing for low latency.
class CloudflareTranslationDataSource implements TranslationRemoteDataSource {
  final http.Client _client;
  final Uuid _uuid;
  final String _baseUrl;
  final String? _apiKey;

  CloudflareTranslationDataSource({
    http.Client? client,
    Uuid? uuid,
    String? baseUrl,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _uuid = uuid ?? const Uuid(),
        _baseUrl = baseUrl ?? ApiConfig.workerBaseUrl,
        _apiKey = apiKey ?? ApiConfig.apiKey;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_apiKey != null) 'X-API-Key': _apiKey,
      };

  @override
  Future<TranslationModel> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/api/translate'),
        headers: _headers,
        body: jsonEncode({
          'text': text,
          'source_lang': sourceLanguage,
          'target_lang': targetLanguage,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['success'] == true && data['translated_text'] != null) {
          return TranslationModel(
            id: _uuid.v4(),
            sourceText: text,
            translatedText: data['translated_text'] as String,
            sourceLanguage: data['source_lang'] as String? ?? sourceLanguage,
            targetLanguage: data['target_lang'] as String? ?? targetLanguage,
            timestamp: DateTime.now(),
          );
        }

        throw TranslationException(
          data['error'] as String? ?? 'Translation failed',
        );
      }

      // Handle specific error codes
      if (response.statusCode == 429) {
        throw TranslationException('Rate limit exceeded. Please try again later.');
      }

      if (response.statusCode == 401) {
        throw TranslationException('Authentication failed. Invalid API key.');
      }

      if (response.statusCode == 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        throw TranslationException(
          data['error'] as String? ?? 'Invalid request',
        );
      }

      throw TranslationException(
        'Translation service unavailable (${response.statusCode})',
      );
    } on TranslationException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw TranslationException('Translation request timed out');
      }
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw TranslationException('Network error: Unable to reach translation service');
      }
      throw TranslationException('Failed to translate: ${e.toString()}');
    }
  }

  @override
  Future<String> detectLanguage(String text) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/api/detect'),
        headers: _headers,
        body: jsonEncode({'text': text}),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['success'] == true && data['detected_lang'] != null) {
          return data['detected_lang'] as String;
        }

        throw TranslationException(
          data['error'] as String? ?? 'Language detection failed',
        );
      }

      throw TranslationException(
        'Language detection unavailable (${response.statusCode})',
      );
    } on TranslationException {
      rethrow;
    } catch (e) {
      throw TranslationException('Failed to detect language: ${e.toString()}');
    }
  }

  /// Check if the Cloudflare Worker is healthy
  Future<bool> checkHealth() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/api/health'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['status'] == 'healthy';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get list of supported languages from the Cloudflare Worker
  Future<List<String>> getSupportedLanguages() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/api/languages'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['success'] == true && data['languages'] != null) {
          return (data['languages'] as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Dispose the HTTP client
  void dispose() {
    _client.close();
  }
}
