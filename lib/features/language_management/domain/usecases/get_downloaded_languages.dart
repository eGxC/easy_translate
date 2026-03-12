import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/offline_language_entity.dart';
import '../repositories/language_management_repository.dart';

/// Use case to get list of downloaded languages
class GetDownloadedLanguages
    implements UseCase<List<OfflineLanguageEntity>, NoParams> {
  final LanguageManagementRepository repository;

  GetDownloadedLanguages(this.repository);

  @override
  Future<Either<Failure, List<OfflineLanguageEntity>>> call(
    NoParams params,
  ) async {
    return await repository.getDownloadedLanguages();
  }
}
