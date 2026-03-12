import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class TranslateVoice implements UseCase<String, TranslateVoiceParams> {
  final VoiceTranslationRepository repository;

  TranslateVoice(this.repository);

  @override
  Future<Either<Failure, String>> call(TranslateVoiceParams params) async {
    if (params.text.trim().isEmpty) {
      return const Left(ValidationFailure('Text cannot be empty'));
    }

    if (params.text.length > 5000) {
      return const Left(ValidationFailure('Text too long (max 5000 characters)'));
    }

    return await repository.translateVoice(
      text: params.text,
      sourceLanguage: params.sourceLanguage,
      targetLanguage: params.targetLanguage,
    );
  }
}

class TranslateVoiceParams {
  final String text;
  final String sourceLanguage;
  final String targetLanguage;

  TranslateVoiceParams({
    required this.text,
    required this.sourceLanguage,
    required this.targetLanguage,
  });
}
