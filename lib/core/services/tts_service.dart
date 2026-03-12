import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:injectable/injectable.dart';
import '../models/language.dart';

/// Unified TTS (Text-to-Speech) service
/// Consolidated from TtsHelper to provide a single source of truth for TTS functionality
/// Supports callbacks for start/stop/error events
@lazySingleton
class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _isInitialized = false;

  // Callbacks for lifecycle events
  VoidCallback? onStartSpeaking;
  VoidCallback? onStopSpeaking;
  Function(String)? onError;

  TtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Set up event handlers
      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
        onStartSpeaking?.call();
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        onStopSpeaking?.call();
      });

      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        onStopSpeaking?.call();
        onError?.call(msg.toString());
      });

      _isInitialized = true;
    } catch (e) {
      onError?.call('TTS initialization error: $e');
    }
  }

  /// Convert language code to TTS locale
  /// Uses centralized mapping from LanguageData
  /// Falls back to the original code if no mapping exists
  String _getLocale(String languageCode) {
    return LanguageData.speechLocaleMap[languageCode] ?? languageCode;
  }

  /// Speak text in specified language
  /// Automatically stops any ongoing speech before starting new speech
  Future<void> speak(String text, String languageCode) async {
    // Stop any ongoing speech first
    if (_isSpeaking) {
      await stop();
    }

    // Don't speak empty text
    if (text.trim().isEmpty) {
      return;
    }

    // Wait for initialization if needed
    if (!_isInitialized) {
      await _initTts();
    }

    try {
      // Convert language code to proper TTS locale (e.g., 'vi' -> 'vi-VN')
      final locale = _getLocale(languageCode);
      await _flutterTts.setLanguage(locale);
      await _flutterTts.speak(text);
    } catch (e) {
      onError?.call('Failed to speak: $e');
      rethrow;
    }
  }

  /// Stop current speech
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e) {
      onError?.call('Failed to stop: $e');
      rethrow;
    }
  }

  /// Check if currently speaking
  bool get isSpeaking => _isSpeaking;

  /// Dispose TTS resources
  Future<void> dispose() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e) {
      // Ignore errors during disposal
    }
  }
}
