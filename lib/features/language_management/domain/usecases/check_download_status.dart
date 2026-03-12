import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/language_management_repository.dart';

/// Use case to check if a language is downloaded
class CheckDownloadStatus implements UseCase<bool, CheckDownloadStatusParams> {
  final LanguageManagementRepository repository;

  CheckDownloadStatus(this.repository);

  @override
  Future<Either<Failure, bool>> call(CheckDownloadStatusParams params) async {
    return await repository.isLanguageDownloaded(params.languageCode);
  }
}

class CheckDownloadStatusParams extends Equatable {
  final String languageCode;

  const CheckDownloadStatusParams({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}
