import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/phrase.dart';
import '../repositories/phrasebook_repository.dart';

class GetPhrases implements UseCase<List<Phrase>, GetPhrasesParams> {
  final PhrasebookRepository repository;

  GetPhrases(this.repository);

  @override
  Future<Either<Failure, List<Phrase>>> call(GetPhrasesParams params) async {
    return await repository.getPhrases(
      categoryId: params.categoryId,
      searchQuery: params.searchQuery,
    );
  }
}

class GetPhrasesParams {
  final String? categoryId;
  final String? searchQuery;

  GetPhrasesParams({this.categoryId, this.searchQuery});
}
