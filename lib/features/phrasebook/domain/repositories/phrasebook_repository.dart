import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/phrase.dart';

abstract class PhrasebookRepository {
  Future<Either<Failure, List<Phrase>>> getPhrases({
    String? categoryId,
    String? searchQuery,
  });

  Future<Either<Failure, void>> addPhrase(Phrase phrase);

  Future<Either<Failure, void>> deletePhrase(String id);

  Future<Either<Failure, Phrase>> toggleFavorite(String id);

  Future<Either<Failure, void>> clearAll();
}
