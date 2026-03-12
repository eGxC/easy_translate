import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/translation.dart';

abstract class TranslationRepository {
  Future<Either<Failure, Translation>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  Future<Either<Failure, String>> detectLanguage(String text);

  Future<Either<Failure, List<Translation>>> getHistory({
    int? limit,
    int? offset,
  });

  Future<Either<Failure, void>> saveToHistory(Translation translation);

  Future<Either<Failure, void>> deleteFromHistory(String id);

  Future<Either<Failure, void>> clearHistory();

  Future<Either<Failure, Translation>> toggleFavorite(String id);
}
