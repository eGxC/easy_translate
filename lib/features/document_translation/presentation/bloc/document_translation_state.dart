import 'package:equatable/equatable.dart';
import '../../domain/entities/document_entity.dart';

/// Base class for all document translation states
abstract class DocumentTranslationState extends Equatable {
  const DocumentTranslationState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class DocumentTranslationInitial extends DocumentTranslationState {
  const DocumentTranslationInitial();
}

/// State when picking a document
class DocumentPickingInProgress extends DocumentTranslationState {
  const DocumentPickingInProgress();
}

/// State when document is picked successfully
class DocumentPickedSuccess extends DocumentTranslationState {
  final DocumentEntity document;

  const DocumentPickedSuccess(this.document);

  @override
  List<Object?> get props => [document];
}

/// State when translation is in progress
class DocumentTranslationInProgress extends DocumentTranslationState {
  final DocumentEntity document;
  final int currentPage;
  final int totalPages;

  const DocumentTranslationInProgress({
    required this.document,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  List<Object?> get props => [document, currentPage, totalPages];
}

/// State when document translation is completed
class DocumentTranslationSuccess extends DocumentTranslationState {
  final DocumentEntity document;
  final String viewMode;

  const DocumentTranslationSuccess({
    required this.document,
    this.viewMode = 'translated',
  });

  @override
  List<Object?> get props => [document, viewMode];
}

/// State when export is in progress
class DocumentExportInProgress extends DocumentTranslationState {
  final DocumentEntity document;

  const DocumentExportInProgress(this.document);

  @override
  List<Object?> get props => [document];
}

/// State when document export is successful
class DocumentExportSuccess extends DocumentTranslationState {
  final DocumentEntity document;
  final String exportPath;
  final String viewMode;

  const DocumentExportSuccess({
    required this.document,
    required this.exportPath,
    this.viewMode = 'translated',
  });

  @override
  List<Object?> get props => [document, exportPath, viewMode];
}

/// State when an error occurs
class DocumentTranslationError extends DocumentTranslationState {
  final String message;

  const DocumentTranslationError(this.message);

  @override
  List<Object?> get props => [message];
}
