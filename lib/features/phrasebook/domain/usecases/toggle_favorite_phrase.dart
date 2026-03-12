import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/phrase.dart';
import '../repositories/phrasebook_repository.dart';

class ToggleFavoritePhrase implements UseCase<Phrase, String> {
  final PhrasebookRepository repository;

  ToggleFavoritePhrase(this.repository);

  @override
  Future<Either<Failure, Phrase>> call(String params) async {
    return await repository.toggleFavorite(params);
  }
}
