import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/offline_language_entity.dart';
import '../repositories/language_management_repository.dart';

/// Use case to get all available languages for offline translation
class GetAvailableLanguages
    implements UseCase<List<OfflineLanguageEntity>, NoParams> {
  final LanguageManagementRepository repository;

  GetAvailableLanguages(this.repository);

  @override
  Future<Either<Failure, List<OfflineLanguageEntity>>> call(
    NoParams params,
  ) async {
    return await repository.getAvailableLanguages();
  }
}
