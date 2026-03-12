import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/language_management_repository.dart';

/// Use case to delete a downloaded language model
class DeleteLanguage implements UseCase<bool, DeleteLanguageParams> {
  final LanguageManagementRepository repository;

  DeleteLanguage(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteLanguageParams params) async {
    return await repository.deleteLanguage(params.languageCode);
  }
}

class DeleteLanguageParams extends Equatable {
  final String languageCode;

  const DeleteLanguageParams({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}
