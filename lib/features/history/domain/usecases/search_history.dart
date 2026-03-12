import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/translation_history_entity.dart';
import '../repositories/history_repository.dart';

@injectable
class SearchHistory implements UseCase<List<TranslationHistory>, SearchHistoryParams> {
  final HistoryRepository repository;

  SearchHistory(this.repository);

  @override
  Future<Either<Failure, List<TranslationHistory>>> call(SearchHistoryParams params) async {
    return await repository.searchHistory(params.query);
  }
}

class SearchHistoryParams {
  final String query;

  SearchHistoryParams({required this.query});
}
