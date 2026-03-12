import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/history_repository.dart';

@injectable
class DeleteTranslation implements UseCase<void, DeleteTranslationParams> {
  final HistoryRepository repository;

  DeleteTranslation(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteTranslationParams params) async {
    if (params.id.trim().isEmpty) {
      return const Left(ValidationFailure('Translation ID cannot be empty'));
    }

    return await repository.deleteTranslation(params.id);
  }
}

class DeleteTranslationParams {
  final String id;

  DeleteTranslationParams({required this.id});
}
