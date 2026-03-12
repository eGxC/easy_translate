import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/phrase.dart';
import '../repositories/phrasebook_repository.dart';

class AddPhrase implements UseCase<void, Phrase> {
  final PhrasebookRepository repository;

  AddPhrase(this.repository);

  @override
  Future<Either<Failure, void>> call(Phrase params) async {
    return await repository.addPhrase(params);
  }
}
