import 'package:equatable/equatable.dart';
import '../../domain/entities/voice_message_entity.dart';
import '../../domain/entities/voice_translation_entity.dart';

abstract class VoiceTranslationState extends Equatable {
  final String sourceLanguage;
  final String targetLanguage;
  final bool autoDetectMode;
  final List<VoiceMessage> messages;
  final String? partialTranscription;
  final bool isListening;
  final bool isSpeaking;
  final String? activeListeningLanguage;

  const VoiceTranslationState({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.autoDetectMode,
    required this.messages,
    this.partialTranscription,
    this.isListening = false,
    this.isSpeaking = false,
    this.activeListeningLanguage,
  });

  @override
  List<Object?> get props => [
        sourceLanguage,
        targetLanguage,
        autoDetectMode,
        messages,
        partialTranscription,
        isListening,
        isSpeaking,
        activeListeningLanguage,
      ];
}

/// Initial state
class VoiceTranslationInitial extends VoiceTranslationState {
  const VoiceTranslationInitial({
    super.sourceLanguage = 'en',
    super.targetLanguage = 'vi',
    super.autoDetectMode = true,
    super.messages = const [],
  });
}

/// Idle state - ready for interaction
class VoiceTranslationIdle extends VoiceTranslationState {
  const VoiceTranslationIdle({
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  });
}

/// Listening state - actively recording voice
class VoiceTranslationListening extends VoiceTranslationState {
  const VoiceTranslationListening({
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
    super.activeListeningLanguage,
  }) : super(isListening: true);
}

/// Translating state - processing translation
class VoiceTranslationTranslating extends VoiceTranslationState {
  const VoiceTranslationTranslating({
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  });
}

/// Speaking state - TTS is active
class VoiceTranslationSpeaking extends VoiceTranslationState {
  const VoiceTranslationSpeaking({
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  }) : super(isSpeaking: true);
}

/// Success state - translation completed
class VoiceTranslationSuccess extends VoiceTranslationState {
  final VoiceMessage message;

  const VoiceTranslationSuccess({
    required this.message,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  });

  @override
  List<Object?> get props => [
        message,
        sourceLanguage,
        targetLanguage,
        autoDetectMode,
        messages,
        partialTranscription,
      ];
}

/// Error state
class VoiceTranslationError extends VoiceTranslationState {
  final String message;

  const VoiceTranslationError({
    required this.message,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
    super.isListening,
    super.isSpeaking,
  });

  @override
  List<Object?> get props => [
        message,
        sourceLanguage,
        targetLanguage,
        autoDetectMode,
        messages,
        partialTranscription,
        isListening,
        isSpeaking,
      ];
}

/// Language detected state
class VoiceTranslationLanguageDetected extends VoiceTranslationState {
  final String detectedLanguage;

  const VoiceTranslationLanguageDetected({
    required this.detectedLanguage,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  });

  @override
  List<Object?> get props => [
        detectedLanguage,
        sourceLanguage,
        targetLanguage,
        autoDetectMode,
        messages,
        partialTranscription,
      ];
}

/// History loaded state
class VoiceTranslationHistoryLoaded extends VoiceTranslationState {
  final List<VoiceTranslation> conversations;

  const VoiceTranslationHistoryLoaded({
    required this.conversations,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.autoDetectMode,
    required super.messages,
    super.partialTranscription,
  });

  @override
  List<Object?> get props => [
        conversations,
        sourceLanguage,
        targetLanguage,
        autoDetectMode,
        messages,
        partialTranscription,
      ];
}
