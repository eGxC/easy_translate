import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/translation.dart';
import '../repositories/translation_repository.dart';

@injectable
class TranslateText implements UseCase<Translation, TranslateTextParams> {
  final TranslationRepository repository;

  TranslateText(this.repository);

  @override
  Future<Either<Failure, Translation>> call(TranslateTextParams params) async {
    if (params.text.trim().isEmpty) {
      return const Left(ValidationFailure('Text cannot be empty'));
    }

    if (params.text.length > 5000) {
      return const Left(ValidationFailure('Text too long (max 5000 characters)'));
    }

    return await repository.translateText(
      text: params.text,
      sourceLanguage: params.sourceLanguage,
      targetLanguage: params.targetLanguage,
    );
  }
}

class TranslateTextParams {
  final String text;
  final String sourceLanguage;
  final String targetLanguage;

  TranslateTextParams({
    required this.text,
    required this.sourceLanguage,
    required this.targetLanguage,
  });
}
