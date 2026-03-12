import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/voice_translation_entity.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class SaveVoiceTranslation implements UseCase<VoiceTranslation, SaveVoiceTranslationParams> {
  final VoiceTranslationRepository repository;

  SaveVoiceTranslation(this.repository);

  @override
  Future<Either<Failure, VoiceTranslation>> call(SaveVoiceTranslationParams params) async {
    return await repository.saveConversation(conversation: params.conversation);
  }
}

class SaveVoiceTranslationParams {
  final VoiceTranslation conversation;

  SaveVoiceTranslationParams({
    required this.conversation,
  });
}
