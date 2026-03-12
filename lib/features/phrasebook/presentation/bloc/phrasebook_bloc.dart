import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_phrases.dart';
import '../../domain/usecases/add_phrase.dart';
import '../../domain/usecases/delete_phrase.dart';
import '../../domain/usecases/toggle_favorite_phrase.dart';
import 'phrasebook_event.dart';
import 'phrasebook_state.dart';

class PhrasebookBloc extends Bloc<PhrasebookEvent, PhrasebookState> {
  final GetPhrases getPhrases;
  final AddPhrase addPhrase;
  final DeletePhrase deletePhrase;
  final ToggleFavoritePhrase toggleFavorite;

  PhrasebookBloc({
    required this.getPhrases,
    required this.addPhrase,
    required this.deletePhrase,
    required this.toggleFavorite,
  }) : super(const PhrasebookInitial()) {
    on<LoadPhrasesRequested>(_onLoadPhrasesRequested);
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<CategoryFilterChanged>(_onCategoryFilterChanged);
    on<AddPhraseRequested>(_onAddPhraseRequested);
    on<DeletePhraseRequested>(_onDeletePhraseRequested);
    on<ToggleFavoriteRequested>(_onToggleFavoriteRequested);
  }

  Future<void> _onLoadPhrasesRequested(
    LoadPhrasesRequested event,
    Emitter<PhrasebookState> emit,
  ) async {
    emit(const PhrasebookLoading());

    final result = await getPhrases(GetPhrasesParams(
      categoryId: event.categoryId,
      searchQuery: event.searchQuery,
    ));

    result.fold(
      (failure) => emit(PhrasebookError(failure.message)),
      (phrases) => emit(PhrasebookLoaded(
        phrases: phrases,
        selectedCategory: event.categoryId ?? 'all',
        searchQuery: event.searchQuery ?? '',
      )),
    );
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<PhrasebookState> emit,
  ) async {
    if (state is PhrasebookLoaded) {
      final currentState = state as PhrasebookLoaded;

      final result = await getPhrases(GetPhrasesParams(
        categoryId: currentState.selectedCategory == 'all'
            ? null
            : currentState.selectedCategory,
        searchQuery: event.query.isEmpty ? null : event.query,
      ));

      result.fold(
        (failure) => emit(PhrasebookError(failure.message)),
        (phrases) => emit(currentState.copyWith(
          phrases: phrases,
          searchQuery: event.query,
        )),
      );
    }
  }

  Future<void> _onCategoryFilterChanged(
    CategoryFilterChanged event,
    Emitter<PhrasebookState> emit,
  ) async {
    if (state is PhrasebookLoaded) {
      final currentState = state as PhrasebookLoaded;

      final result = await getPhrases(GetPhrasesParams(
        categoryId: event.categoryId == 'all' ? null : event.categoryId,
        searchQuery:
            currentState.searchQuery.isEmpty ? null : currentState.searchQuery,
      ));

      result.fold(
        (failure) => emit(PhrasebookError(failure.message)),
        (phrases) => emit(currentState.copyWith(
          phrases: phrases,
          selectedCategory: event.categoryId,
        )),
      );
    }
  }

  Future<void> _onAddPhraseRequested(
    AddPhraseRequested event,
    Emitter<PhrasebookState> emit,
  ) async {
    if (state is PhrasebookLoaded) {
      final currentState = state as PhrasebookLoaded;

      final result = await addPhrase(event.phrase);

      result.fold(
        (failure) => emit(PhrasebookError(failure.message)),
        (_) {
          // Reload phrases after adding
          add(LoadPhrasesRequested(
            categoryId: currentState.selectedCategory == 'all'
                ? null
                : currentState.selectedCategory,
            searchQuery: currentState.searchQuery.isEmpty
                ? null
                : currentState.searchQuery,
          ));
        },
      );
    }
  }

  Future<void> _onDeletePhraseRequested(
    DeletePhraseRequested event,
    Emitter<PhrasebookState> emit,
  ) async {
    if (state is PhrasebookLoaded) {
      final currentState = state as PhrasebookLoaded;

      final result = await deletePhrase(event.id);

      result.fold(
        (failure) => emit(PhrasebookError(failure.message)),
        (_) {
          // Remove phrase from list without reloading
          final updatedPhrases = currentState.phrases
              .where((phrase) => phrase.id != event.id)
              .toList();
          emit(currentState.copyWith(phrases: updatedPhrases));
        },
      );
    }
  }

  Future<void> _onToggleFavoriteRequested(
    ToggleFavoriteRequested event,
    Emitter<PhrasebookState> emit,
  ) async {
    if (state is PhrasebookLoaded) {
      final currentState = state as PhrasebookLoaded;

      final result = await toggleFavorite(event.id);

      result.fold(
        (failure) => emit(PhrasebookError(failure.message)),
        (updatedPhrase) {
          // Update phrase in list without reloading
          final updatedPhrases = currentState.phrases.map((phrase) {
            return phrase.id == event.id ? updatedPhrase : phrase;
          }).toList();
          emit(currentState.copyWith(phrases: updatedPhrases));
        },
      );
    }
  }
}
