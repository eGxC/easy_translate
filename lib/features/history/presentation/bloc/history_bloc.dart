import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/translation_history_entity.dart';
import '../../domain/usecases/clear_history.dart';
import '../../domain/usecases/delete_translation.dart';
import '../../domain/usecases/get_history.dart';
import '../../domain/usecases/search_history.dart';
import '../../domain/usecases/toggle_favorite.dart';
import 'history_event.dart';
import 'history_state.dart';

@injectable
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetHistory getHistory;
  final ToggleFavorite toggleFavorite;
  final DeleteTranslation deleteTranslation;
  final ClearHistory clearHistory;
  final SearchHistory searchHistory;

  HistoryBloc(
    this.getHistory,
    this.toggleFavorite,
    this.deleteTranslation,
    this.clearHistory,
    this.searchHistory,
  ) : super(const HistoryInitial()) {
    on<LoadHistoryRequested>(_onLoadHistoryRequested);
    on<SearchHistoryRequested>(_onSearchHistoryRequested);
    on<FilterHistoryRequested>(_onFilterHistoryRequested);
    on<ToggleFavoriteRequested>(_onToggleFavoriteRequested);
    on<DeleteTranslationRequested>(_onDeleteTranslationRequested);
    on<ClearHistoryRequested>(_onClearHistoryRequested);
  }

  Future<void> _onLoadHistoryRequested(
    LoadHistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());

    final result = await getHistory(NoParams());

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (history) {
        if (history.isEmpty) {
          emit(const HistoryEmpty());
        } else {
          emit(HistoryLoaded(
            allHistory: history,
            filteredHistory: history,
          ));
        }
      },
    );
  }

  Future<void> _onSearchHistoryRequested(
    SearchHistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;

    final currentState = state as HistoryLoaded;

    if (event.query.isEmpty) {
      emit(currentState.copyWith(
        searchQuery: '',
        filteredHistory: _applyFilter(
          currentState.allHistory,
          currentState.selectedFilter,
        ),
      ));
      return;
    }

    final result = await searchHistory(SearchHistoryParams(query: event.query));

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (results) {
        final filtered = _applyFilter(results, currentState.selectedFilter);
        emit(currentState.copyWith(
          searchQuery: event.query,
          filteredHistory: filtered,
        ));
      },
    );
  }

  Future<void> _onFilterHistoryRequested(
    FilterHistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;

    final currentState = state as HistoryLoaded;

    List<TranslationHistory> baseList;
    if (currentState.searchQuery.isNotEmpty) {
      final result = await searchHistory(
        SearchHistoryParams(query: currentState.searchQuery),
      );
      baseList = result.fold(
        (failure) => currentState.allHistory,
        (results) => results,
      );
    } else {
      baseList = currentState.allHistory;
    }

    final filtered = _applyFilter(baseList, event.filter);

    emit(currentState.copyWith(
      selectedFilter: event.filter,
      filteredHistory: filtered,
    ));
  }

  Future<void> _onToggleFavoriteRequested(
    ToggleFavoriteRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;

    final result = await toggleFavorite(ToggleFavoriteParams(id: event.id));

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (updatedTranslation) {
        add(const LoadHistoryRequested());
      },
    );
  }

  Future<void> _onDeleteTranslationRequested(
    DeleteTranslationRequested event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await deleteTranslation(DeleteTranslationParams(id: event.id));

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (_) {
        add(const LoadHistoryRequested());
      },
    );
  }

  Future<void> _onClearHistoryRequested(
    ClearHistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await clearHistory(NoParams());

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (_) => emit(const HistoryEmpty()),
    );
  }

  List<TranslationHistory> _applyFilter(
    List<TranslationHistory> history,
    String filter,
  ) {
    switch (filter) {
      case 'favorite':
        return history.where((h) => h.isFavorite).toList();
      case 'all':
      default:
        return history;
    }
  }
}
