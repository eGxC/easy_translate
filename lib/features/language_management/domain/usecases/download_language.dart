import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/download_progress_entity.dart';
import '../repositories/language_management_repository.dart';

/// Use case to download a language model
class DownloadLanguage {
  final LanguageManagementRepository repository;

  DownloadLanguage(this.repository);

  Stream<Either<Failure, DownloadProgressEntity>> call(
    DownloadLanguageParams params,
  ) {
    return repository.downloadLanguage(params.languageCode);
  }
}

class DownloadLanguageParams extends Equatable {
  final String languageCode;

  const DownloadLanguageParams({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}
