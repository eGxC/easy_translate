import 'package:equatable/equatable.dart';
import '../../domain/entities/voice_message_entity.dart';

abstract class VoiceTranslationEvent extends Equatable {
  const VoiceTranslationEvent();

  @override
  List<Object?> get props => [];
}

/// Start listening for voice input in specified language
class StartListeningRequested extends VoiceTranslationEvent {
  final String languageCode;

  const StartListeningRequested({
    required this.languageCode,
  });

  @override
  List<Object?> get props => [languageCode];
}

/// Stop listening for voice input
class StopListeningRequested extends VoiceTranslationEvent {
  const StopListeningRequested();
}

/// Partial transcription result received
class PartialTranscriptionReceived extends VoiceTranslationEvent {
  final String text;

  const PartialTranscriptionReceived(this.text);

  @override
  List<Object?> get props => [text];
}

/// Final transcription received and ready to translate
class TranscriptionCompleted extends VoiceTranslationEvent {
  final String text;

  const TranscriptionCompleted(this.text);

  @override
  List<Object?> get props => [text];
}

/// Translate voice transcription
class TranslateVoiceRequested extends VoiceTranslationEvent {
  final String text;
  final String sourceLanguage;
  final String targetLanguage;

  const TranslateVoiceRequested({
    required this.text,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  @override
  List<Object?> get props => [text, sourceLanguage, targetLanguage];
}

/// Speak translated text
class SpeakTextRequested extends VoiceTranslationEvent {
  final String text;
  final String languageCode;

  const SpeakTextRequested({
    required this.text,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [text, languageCode];
}

/// Stop speaking
class StopSpeakingRequested extends VoiceTranslationEvent {
  const StopSpeakingRequested();
}

/// Detect language from spoken text
class DetectLanguageRequested extends VoiceTranslationEvent {
  final String text;

  const DetectLanguageRequested(this.text);

  @override
  List<Object?> get props => [text];
}

/// Add message to conversation
class AddMessageRequested extends VoiceTranslationEvent {
  final VoiceMessage message;

  const AddMessageRequested(this.message);

  @override
  List<Object?> get props => [message];
}

/// Update last message with translation
class UpdateMessageTranslation extends VoiceTranslationEvent {
  final String translatedText;

  const UpdateMessageTranslation(this.translatedText);

  @override
  List<Object?> get props => [translatedText];
}

/// Swap source and target languages
class SwapLanguagesRequested extends VoiceTranslationEvent {
  const SwapLanguagesRequested();
}

/// Change source language
class SourceLanguageChanged extends VoiceTranslationEvent {
  final String languageCode;

  const SourceLanguageChanged(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Change target language
class TargetLanguageChanged extends VoiceTranslationEvent {
  final String languageCode;

  const TargetLanguageChanged(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Toggle auto-detect mode
class ToggleAutoDetectMode extends VoiceTranslationEvent {
  const ToggleAutoDetectMode();
}

/// Clear conversation messages
class ClearConversationRequested extends VoiceTranslationEvent {
  const ClearConversationRequested();
}

/// Load conversation history
class LoadHistoryRequested extends VoiceTranslationEvent {
  final int? limit;
  final int? offset;

  const LoadHistoryRequested({
    this.limit,
    this.offset,
  });

  @override
  List<Object?> get props => [limit, offset];
}

/// Save current conversation
class SaveConversationRequested extends VoiceTranslationEvent {
  const SaveConversationRequested();
}

/// Clear all conversation history
class ClearHistoryRequested extends VoiceTranslationEvent {
  const ClearHistoryRequested();
}
