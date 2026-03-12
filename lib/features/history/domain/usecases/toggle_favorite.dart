import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/translation_history_entity.dart';
import '../repositories/history_repository.dart';

@injectable
class ToggleFavorite implements UseCase<TranslationHistory, ToggleFavoriteParams> {
  final HistoryRepository repository;

  ToggleFavorite(this.repository);

  @override
  Future<Either<Failure, TranslationHistory>> call(ToggleFavoriteParams params) async {
    if (params.id.trim().isEmpty) {
      return const Left(ValidationFailure('Translation ID cannot be empty'));
    }

    return await repository.toggleFavorite(params.id);
  }
}

class ToggleFavoriteParams {
  final String id;

  ToggleFavoriteParams({required this.id});
}
