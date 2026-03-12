import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class StopListening implements UseCase<String, NoParams> {
  final VoiceTranslationRepository repository;

  StopListening(this.repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
    return await repository.stopListening();
  }
}
