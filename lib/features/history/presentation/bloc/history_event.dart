import 'package:equatable/equatable.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadHistoryRequested extends HistoryEvent {
  const LoadHistoryRequested();
}

class SearchHistoryRequested extends HistoryEvent {
  final String query;

  const SearchHistoryRequested(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterHistoryRequested extends HistoryEvent {
  final String filter;

  const FilterHistoryRequested(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ToggleFavoriteRequested extends HistoryEvent {
  final String id;

  const ToggleFavoriteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class DeleteTranslationRequested extends HistoryEvent {
  final String id;

  const DeleteTranslationRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class ClearHistoryRequested extends HistoryEvent {
  const ClearHistoryRequested();
}
