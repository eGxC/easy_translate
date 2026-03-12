import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/history_repository.dart';

@injectable
class ClearHistory implements UseCase<void, NoParams> {
  final HistoryRepository repository;

  ClearHistory(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.clearHistory();
  }
}
