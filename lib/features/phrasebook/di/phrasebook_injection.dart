import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/datasources/phrasebook_local_datasource.dart';
import '../data/repositories/phrasebook_repository_impl.dart';
import '../domain/repositories/phrasebook_repository.dart';
import '../domain/usecases/get_phrases.dart';
import '../domain/usecases/add_phrase.dart';
import '../domain/usecases/delete_phrase.dart';
import '../domain/usecases/toggle_favorite_phrase.dart';
import '../presentation/bloc/phrasebook_bloc.dart';

@module
abstract class PhrasebookModule {
  @lazySingleton
  PhrasebookLocalDataSource phrasebookLocalDataSource(
    SharedPreferences sharedPreferences,
  ) =>
      PhrasebookLocalDataSourceImpl(sharedPreferences: sharedPreferences);

  @lazySingleton
  PhrasebookRepository phrasebookRepository(
    PhrasebookLocalDataSource localDataSource,
  ) =>
      PhrasebookRepositoryImpl(localDataSource: localDataSource);

  @lazySingleton
  GetPhrases getPhrases(PhrasebookRepository repository) =>
      GetPhrases(repository);

  @lazySingleton
  AddPhrase addPhrase(PhrasebookRepository repository) =>
      AddPhrase(repository);

  @lazySingleton
  DeletePhrase deletePhrase(PhrasebookRepository repository) =>
      DeletePhrase(repository);

  @lazySingleton
  ToggleFavoritePhrase toggleFavoritePhrase(PhrasebookRepository repository) =>
      ToggleFavoritePhrase(repository);

  @lazySingleton
  PhrasebookBloc phrasebookBloc(
    GetPhrases getPhrases,
    AddPhrase addPhrase,
    DeletePhrase deletePhrase,
    ToggleFavoritePhrase toggleFavorite,
  ) =>
      PhrasebookBloc(
        getPhrases: getPhrases,
        addPhrase: addPhrase,
        deletePhrase: deletePhrase,
        toggleFavorite: toggleFavorite,
      );
}
