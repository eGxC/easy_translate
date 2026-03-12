import 'package:equatable/equatable.dart';
import '../../domain/entities/translation_history_entity.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<TranslationHistory> allHistory;
  final List<TranslationHistory> filteredHistory;
  final String searchQuery;
  final String selectedFilter;

  const HistoryLoaded({
    required this.allHistory,
    required this.filteredHistory,
    this.searchQuery = '',
    this.selectedFilter = 'all',
  });

  HistoryLoaded copyWith({
    List<TranslationHistory>? allHistory,
    List<TranslationHistory>? filteredHistory,
    String? searchQuery,
    String? selectedFilter,
  }) {
    return HistoryLoaded(
      allHistory: allHistory ?? this.allHistory,
      filteredHistory: filteredHistory ?? this.filteredHistory,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }

  @override
  List<Object?> get props => [allHistory, filteredHistory, searchQuery, selectedFilter];
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class HistoryEmpty extends HistoryState {
  const HistoryEmpty();
}
