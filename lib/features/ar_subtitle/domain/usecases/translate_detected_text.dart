import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/detected_text_entity.dart';
import '../entities/ar_translation_entity.dart';
import '../repositories/ar_subtitle_repository.dart';

/// Parameters for translating detected text
class TranslateDetectedTextParams {
  final DetectedTextEntity detectedText;
  final String targetLanguage;

  const TranslateDetectedTextParams({
    required this.detectedText,
    required this.targetLanguage,
  });
}

/// Use case for translating detected text for AR overlay
class TranslateDetectedText
    implements
        UseCase<List<ARTranslationEntity>, TranslateDetectedTextParams> {
  final ARSubtitleRepository repository;

  TranslateDetectedText(this.repository);

  @override
  Future<Either<Failure, List<ARTranslationEntity>>> call(
    TranslateDetectedTextParams params,
  ) async {
    return await repository.translateDetectedText(
      detectedText: params.detectedText,
      targetLanguage: params.targetLanguage,
    );
  }
}
