import 'package:equatable/equatable.dart';
import '../../domain/entities/phrase.dart';

abstract class PhrasebookEvent extends Equatable {
  const PhrasebookEvent();

  @override
  List<Object?> get props => [];
}

class LoadPhrasesRequested extends PhrasebookEvent {
  final String? categoryId;
  final String? searchQuery;

  const LoadPhrasesRequested({this.categoryId, this.searchQuery});

  @override
  List<Object?> get props => [categoryId, searchQuery];
}

class SearchQueryChanged extends PhrasebookEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class CategoryFilterChanged extends PhrasebookEvent {
  final String categoryId;

  const CategoryFilterChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class AddPhraseRequested extends PhrasebookEvent {
  final Phrase phrase;

  const AddPhraseRequested(this.phrase);

  @override
  List<Object?> get props => [phrase];
}

class DeletePhraseRequested extends PhrasebookEvent {
  final String id;

  const DeletePhraseRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleFavoriteRequested extends PhrasebookEvent {
  final String id;

  const ToggleFavoriteRequested(this.id);

  @override
  List<Object?> get props => [id];
}
