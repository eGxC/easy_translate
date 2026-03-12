import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/voice_message_entity.dart';
import '../../domain/entities/voice_translation_entity.dart';
import '../../domain/repositories/voice_translation_repository.dart';
import '../datasources/voice_translation_datasource.dart';
import '../datasources/voice_translation_local_datasource.dart';
import '../models/voice_message_model.dart';
import '../models/voice_translation_model.dart';

@Injectable(as: VoiceTranslationRepository)
class VoiceTranslationRepositoryImpl implements VoiceTranslationRepository {
  final VoiceTranslationDataSource remoteDataSource;
  final VoiceTranslationLocalDataSource localDataSource;

  VoiceTranslationRepositoryImpl(
    this.remoteDataSource,
    this.localDataSource,
  );

  @override
  Future<Either<Failure, Stream<String>>> startListening({
    required String languageCode,
  }) async {
    try {
      final stream = await remoteDataSource.startListening(
        languageCode: languageCode,
      );
      return Right(stream);
    } on SpeechRecognitionException catch (e) {
      return Left(SpeechRecognitionFailure(e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(SpeechRecognitionFailure('Failed to start listening: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> stopListening() async {
    try {
      final result = await remoteDataSource.stopListening();
      return Right(result);
    } on SpeechRecognitionException catch (e) {
      return Left(SpeechRecognitionFailure(e.message));
    } catch (e) {
      return Left(SpeechRecognitionFailure('Failed to stop listening: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> translateVoice({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final result = await remoteDataSource.translate(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      return Right(result);
    } on TranslationException catch (e) {
      return Left(TranslationFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to translate: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> speak({
    required String text,
    required String languageCode,
  }) async {
    try {
      await remoteDataSource.speak(
        text: text,
        languageCode: languageCode,
      );
      return const Right(null);
    } on TTSException catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to speak: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> stopSpeaking() async {
    try {
      await remoteDataSource.stopSpeaking();
      return const Right(null);
    } on TTSException catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to stop speaking: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> detectLanguage(String text) async {
    try {
      final result = await remoteDataSource.detectLanguage(text);
      if (result == null) {
        return const Left(TranslationFailure('Could not detect language'));
      }
      return Right(result);
    } on TranslationException catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to detect language: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<VoiceTranslation>>> getConversationHistory({
    int? limit,
    int? offset,
  }) async {
    try {
      final conversations = await localDataSource.getConversationHistory(
        limit: limit,
        offset: offset,
      );
      return Right(conversations);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get conversation history: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<VoiceMessage>>> getConversationMessages({
    required String conversationId,
  }) async {
    try {
      final messages = await localDataSource.getConversationMessages(
        conversationId: conversationId,
      );
      return Right(messages);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get conversation messages: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, VoiceMessage>> saveMessage({
    required String conversationId,
    required VoiceMessage message,
  }) async {
    try {
      final messageModel = VoiceMessageModel.fromEntity(message);
      final savedMessage = await localDataSource.saveMessage(
        conversationId: conversationId,
        message: messageModel,
      );
      return Right(savedMessage);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to save message: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, VoiceTranslation>> saveConversation({
    required VoiceTranslation conversation,
  }) async {
    try {
      final conversationModel = VoiceTranslationModel.fromEntity(conversation);
      final savedConversation = await localDataSource.saveConversation(
        conversationModel,
      );
      return Right(savedConversation);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to save conversation: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> clearHistory() async {
    try {
      await localDataSource.clearHistory();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to clear history: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteConversation(String conversationId) async {
    try {
      await localDataSource.deleteConversation(conversationId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to delete conversation: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> checkMicrophonePermission() async {
    try {
      final hasPermission = await remoteDataSource.checkMicrophonePermission();
      return Right(hasPermission);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(PermissionFailure('Failed to check microphone permission: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestMicrophonePermission() async {
    try {
      final granted = await remoteDataSource.requestMicrophonePermission();
      return Right(granted);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(PermissionFailure('Failed to request microphone permission: ${e.toString()}'));
    }
  }
}
