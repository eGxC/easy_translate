import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/voice_message_entity.dart';
import '../entities/voice_translation_entity.dart';

abstract class VoiceTranslationRepository {
  /// Start listening for voice input
  /// Returns Either<Failure, Stream<String>> for real-time transcription
  Future<Either<Failure, Stream<String>>> startListening({
    required String languageCode,
  });

  /// Stop listening for voice input
  Future<Either<Failure, String>> stopListening();

  /// Translate spoken text to target language
  Future<Either<Failure, String>> translateVoice({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  /// Speak text using TTS
  Future<Either<Failure, void>> speak({
    required String text,
    required String languageCode,
  });

  /// Stop speaking
  Future<Either<Failure, void>> stopSpeaking();

  /// Detect language from spoken text
  Future<Either<Failure, String>> detectLanguage(String text);

  /// Get voice translation conversation history
  Future<Either<Failure, List<VoiceTranslation>>> getConversationHistory({
    int? limit,
    int? offset,
  });

  /// Get messages for a specific conversation
  Future<Either<Failure, List<VoiceMessage>>> getConversationMessages({
    required String conversationId,
  });

  /// Save voice message to conversation
  Future<Either<Failure, VoiceMessage>> saveMessage({
    required String conversationId,
    required VoiceMessage message,
  });

  /// Save complete conversation
  Future<Either<Failure, VoiceTranslation>> saveConversation({
    required VoiceTranslation conversation,
  });

  /// Clear conversation history
  Future<Either<Failure, void>> clearHistory();

  /// Delete specific conversation
  Future<Either<Failure, void>> deleteConversation(String conversationId);

  /// Check if microphone permission is granted
  Future<Either<Failure, bool>> checkMicrophonePermission();

  /// Request microphone permission
  Future<Either<Failure, bool>> requestMicrophonePermission();
}
