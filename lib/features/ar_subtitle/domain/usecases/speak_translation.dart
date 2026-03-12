import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ar_subtitle_repository.dart';

/// Parameters for speaking translation
class SpeakTranslationParams {
  final String text;
  final String languageCode;

  const SpeakTranslationParams({
    required this.text,
    required this.languageCode,
  });
}

/// Use case for speaking translated text using TTS
class SpeakTranslation implements UseCase<Unit, SpeakTranslationParams> {
  final ARSubtitleRepository repository;

  SpeakTranslation(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SpeakTranslationParams params) async {
    return await repository.speakTranslation(
      text: params.text,
      languageCode: params.languageCode,
    );
  }
}

/// Use case for stopping TTS playback
class StopSpeaking implements UseCase<Unit, NoParams> {
  final ARSubtitleRepository repository;

  StopSpeaking(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return await repository.stopSpeaking();
  }
}
