import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/phrasebook_repository.dart';

class DeletePhrase implements UseCase<void, String> {
  final PhrasebookRepository repository;

  DeletePhrase(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) async {
    return await repository.deletePhrase(params);
  }
}
