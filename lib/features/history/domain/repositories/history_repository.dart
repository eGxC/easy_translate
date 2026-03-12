import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/translation_history_entity.dart';

abstract class HistoryRepository {
  Future<Either<Failure, List<TranslationHistory>>> getHistory();

  Future<Either<Failure, TranslationHistory>> toggleFavorite(String id);

  Future<Either<Failure, void>> deleteTranslation(String id);

  Future<Either<Failure, void>> clearHistory();

  Future<Either<Failure, List<TranslationHistory>>> searchHistory(String query);
}
