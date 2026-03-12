import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/voice_translation_entity.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class GetVoiceHistory implements UseCase<List<VoiceTranslation>, GetVoiceHistoryParams> {
  final VoiceTranslationRepository repository;

  GetVoiceHistory(this.repository);

  @override
  Future<Either<Failure, List<VoiceTranslation>>> call(GetVoiceHistoryParams params) async {
    return await repository.getConversationHistory(
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetVoiceHistoryParams {
  final int? limit;
  final int? offset;

  GetVoiceHistoryParams({
    this.limit,
    this.offset,
  });
}
