import 'package:injectable/injectable.dart';
import '../../../core/services/offline_translation_service.dart';
import '../data/datasources/language_management_datasource.dart';
import '../data/repositories/language_management_repository_impl.dart';
import '../domain/repositories/language_management_repository.dart';
import '../domain/usecases/check_download_status.dart';
import '../domain/usecases/delete_language.dart';
import '../domain/usecases/download_language.dart';
import '../domain/usecases/get_available_languages.dart';
import '../domain/usecases/get_downloaded_languages.dart';
import '../presentation/bloc/language_management_bloc.dart';

@module
abstract class LanguageManagementModule {
  // Data Source
  @lazySingleton
  LanguageManagementDataSource languageManagementDataSource(
    OfflineTranslationService offlineTranslationService,
  ) =>
      LanguageManagementDataSourceImpl(
        offlineTranslationService: offlineTranslationService,
      );

  // Repository
  @lazySingleton
  LanguageManagementRepository languageManagementRepository(
    LanguageManagementDataSource dataSource,
  ) =>
      LanguageManagementRepositoryImpl(
        dataSource: dataSource,
      );

  // Use Cases
  @lazySingleton
  GetAvailableLanguages getAvailableLanguages(
    LanguageManagementRepository repository,
  ) =>
      GetAvailableLanguages(repository);

  @lazySingleton
  GetDownloadedLanguages getDownloadedLanguages(
    LanguageManagementRepository repository,
  ) =>
      GetDownloadedLanguages(repository);

  @lazySingleton
  DownloadLanguage downloadLanguage(
    LanguageManagementRepository repository,
  ) =>
      DownloadLanguage(repository);

  @lazySingleton
  DeleteLanguage deleteLanguage(
    LanguageManagementRepository repository,
  ) =>
      DeleteLanguage(repository);

  @lazySingleton
  CheckDownloadStatus checkDownloadStatus(
    LanguageManagementRepository repository,
  ) =>
      CheckDownloadStatus(repository);

  // BLoC
  @injectable
  LanguageManagementBloc languageManagementBloc(
    GetAvailableLanguages getAvailableLanguages,
    GetDownloadedLanguages getDownloadedLanguages,
    DownloadLanguage downloadLanguage,
    DeleteLanguage deleteLanguage,
    CheckDownloadStatus checkDownloadStatus,
  ) =>
      LanguageManagementBloc(
        getAvailableLanguages: getAvailableLanguages,
        getDownloadedLanguages: getDownloadedLanguages,
        downloadLanguage: downloadLanguage,
        deleteLanguage: deleteLanguage,
        checkDownloadStatus: checkDownloadStatus,
      );
}
