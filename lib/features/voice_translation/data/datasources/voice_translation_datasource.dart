import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:translator/translator.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/models/language.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/services/translation_cache_service.dart';
import '../../../../core/services/language_detection_service.dart';

/// Voice Translation DataSource
/// Handles speech recognition, text-to-speech, and translation API calls
@lazySingleton
class VoiceTranslationDataSource {
  final TtsService _ttsService;
  final TranslationCacheService _cacheService;
  final LanguageDetectionService _languageDetectionService;
  late final stt.SpeechToText _speech;
  late final GoogleTranslator _translator;

  StreamController<String>? _transcriptionController;
  bool _isListening = false;

  VoiceTranslationDataSource(
    this._ttsService,
    this._cacheService,
    this._languageDetectionService,
  ) {
    _speech = stt.SpeechToText();
    _translator = GoogleTranslator();
  }

  /// Initialize speech recognition
  Future<void> initialize() async {
    try {
      final initialized = await _speech.initialize(
        onError: (error) {
          _transcriptionController?.addError(
            SpeechRecognitionException('Speech recognition error: ${error.errorMsg}'),
          );
        },
        onStatus: (status) {
          // Handle status changes if needed
        },
      );

      if (!initialized) {
        throw const SpeechRecognitionException('Speech recognition not available on this device');
      }
    } catch (e) {
      throw SpeechRecognitionException('Failed to initialize speech recognition: ${e.toString()}');
    }
  }

  /// Start listening for voice input
  /// Returns a stream of partial transcription results
  Future<Stream<String>> startListening({
    required String languageCode,
  }) async {
    if (_isListening) {
      throw const SpeechRecognitionException('Already listening');
    }

    if (!_speech.isAvailable) {
      await initialize();
    }

    _transcriptionController = StreamController<String>.broadcast();
    _isListening = true;

    try {
      final localeId = _getSpeechLocale(languageCode);

      await _speech.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) {
            _transcriptionController?.add(result.recognizedWords);
          }
        },
        localeId: localeId,
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
        ),
      );

      return _transcriptionController!.stream;
    } catch (e) {
      _isListening = false;
      _transcriptionController?.close();
      _transcriptionController = null;
      throw SpeechRecognitionException('Failed to start listening: ${e.toString()}');
    }
  }

  /// Stop listening and return final transcription
  Future<String> stopListening() async {
    if (!_isListening) {
      return '';
    }

    try {
      await _speech.stop();
      _isListening = false;

      final controller = _transcriptionController;
      _transcriptionController = null;

      // Close the stream
      await controller?.close();

      // Return the last recognized words
      return _speech.lastRecognizedWords;
    } catch (e) {
      _isListening = false;
      _transcriptionController?.close();
      _transcriptionController = null;
      throw SpeechRecognitionException('Failed to stop listening: ${e.toString()}');
    }
  }

  /// Translate text using Google Translator
  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      // Check cache first
      final cachedTranslation = _cacheService.get(
        text,
        sourceLang: sourceLanguage,
        targetLang: targetLanguage,
      );

      if (cachedTranslation != null) {
        return cachedTranslation;
      }

      // Translate via API
      final translation = await _translator.translate(
        text,
        from: sourceLanguage,
        to: targetLanguage,
      );

      // Cache the result
      _cacheService.put(
        text,
        translation.text,
        sourceLang: sourceLanguage,
        targetLang: targetLanguage,
      );

      return translation.text;
    } catch (e) {
      throw TranslationException('Failed to translate: ${e.toString()}');
    }
  }

  /// Speak text using TTS
  Future<void> speak({
    required String text,
    required String languageCode,
  }) async {
    try {
      await _ttsService.speak(text, languageCode);
    } catch (e) {
      throw TTSException('Failed to speak: ${e.toString()}');
    }
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    try {
      await _ttsService.stop();
    } catch (e) {
      throw TTSException('Failed to stop speaking: ${e.toString()}');
    }
  }

  /// Detect language from text
  Future<String?> detectLanguage(String text) async {
    try {
      return _languageDetectionService.detectLanguageSync(text);
    } catch (e) {
      throw TranslationException('Failed to detect language: ${e.toString()}');
    }
  }

  /// Check microphone permission
  Future<bool> checkMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      return status.isGranted;
    } catch (e) {
      throw PermissionException('Failed to check microphone permission: ${e.toString()}');
    }
  }

  /// Request microphone permission
  Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return status.isGranted;
    } catch (e) {
      throw PermissionException('Failed to request microphone permission: ${e.toString()}');
    }
  }

  /// Get speech recognition locale for a language code
  String _getSpeechLocale(String languageCode) {
    return LanguageData.getSpeechLocale(languageCode) ?? 'en-US';
  }

  /// Clean up resources
  void dispose() {
    _transcriptionController?.close();
    _transcriptionController = null;
    _isListening = false;
  }
}
