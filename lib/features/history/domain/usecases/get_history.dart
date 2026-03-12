import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/translation_history_entity.dart';
import '../repositories/history_repository.dart';

@injectable
class GetHistory implements UseCase<List<TranslationHistory>, NoParams> {
  final HistoryRepository repository;

  GetHistory(this.repository);

  @override
  Future<Either<Failure, List<TranslationHistory>>> call(NoParams params) async {
    return await repository.getHistory();
  }
}
