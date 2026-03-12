import 'package:equatable/equatable.dart';
import '../../domain/entities/phrase.dart';

abstract class PhrasebookState extends Equatable {
  const PhrasebookState();

  @override
  List<Object?> get props => [];
}

class PhrasebookInitial extends PhrasebookState {
  const PhrasebookInitial();
}

class PhrasebookLoading extends PhrasebookState {
  const PhrasebookLoading();
}

class PhrasebookLoaded extends PhrasebookState {
  final List<Phrase> phrases;
  final String selectedCategory;
  final String searchQuery;

  const PhrasebookLoaded({
    required this.phrases,
    this.selectedCategory = 'all',
    this.searchQuery = '',
  });

  PhrasebookLoaded copyWith({
    List<Phrase>? phrases,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return PhrasebookLoaded(
      phrases: phrases ?? this.phrases,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [phrases, selectedCategory, searchQuery];
}

class PhrasebookError extends PhrasebookState {
  final String message;

  const PhrasebookError(this.message);

  @override
  List<Object?> get props => [message];
}
