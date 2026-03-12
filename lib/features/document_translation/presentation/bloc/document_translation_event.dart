import 'package:equatable/equatable.dart';
import '../../domain/entities/document_entity.dart';
import '../../domain/usecases/export_document.dart';

/// Base class for all document translation events
abstract class DocumentTranslationEvent extends Equatable {
  const DocumentTranslationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to pick a document from device storage
class PickDocumentEvent extends DocumentTranslationEvent {
  final String sourceLanguage;
  final String targetLanguage;

  const PickDocumentEvent({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  @override
  List<Object?> get props => [sourceLanguage, targetLanguage];
}

/// Event to translate the entire document
class TranslateDocumentEvent extends DocumentTranslationEvent {
  final DocumentEntity document;

  const TranslateDocumentEvent(this.document);

  @override
  List<Object?> get props => [document];
}

/// Event to export the translated document
class ExportDocumentEvent extends DocumentTranslationEvent {
  final DocumentEntity document;
  final ExportFormat format;

  const ExportDocumentEvent({
    required this.document,
    required this.format,
  });

  @override
  List<Object?> get props => [document, format];
}

/// Event to change view mode
class ChangeViewModeEvent extends DocumentTranslationEvent {
  final String viewMode;

  const ChangeViewModeEvent(this.viewMode);

  @override
  List<Object?> get props => [viewMode];
}

/// Event to reset the document translation state
class ResetDocumentTranslationEvent extends DocumentTranslationEvent {
  const ResetDocumentTranslationEvent();
}
