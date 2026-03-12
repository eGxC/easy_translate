import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class SpeakText implements UseCase<void, SpeakTextParams> {
  final VoiceTranslationRepository repository;

  SpeakText(this.repository);

  @override
  Future<Either<Failure, void>> call(SpeakTextParams params) async {
    if (params.text.trim().isEmpty) {
      return const Left(ValidationFailure('Text cannot be empty'));
    }

    return await repository.speak(
      text: params.text,
      languageCode: params.languageCode,
    );
  }
}

class SpeakTextParams {
  final String text;
  final String languageCode;

  SpeakTextParams({
    required this.text,
    required this.languageCode,
  });
}
