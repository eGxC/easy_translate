import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class ClearVoiceHistory implements UseCase<void, NoParams> {
  final VoiceTranslationRepository repository;

  ClearVoiceHistory(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.clearHistory();
  }
}
