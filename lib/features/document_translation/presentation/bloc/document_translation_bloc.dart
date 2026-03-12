import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/export_document.dart';
import '../../domain/usecases/pick_document.dart';
import '../../domain/usecases/translate_document.dart';
import 'document_translation_event.dart';
import 'document_translation_state.dart';

/// BLoC for managing document translation state and logic
@injectable
class DocumentTranslationBloc
    extends Bloc<DocumentTranslationEvent, DocumentTranslationState> {
  final PickDocument pickDocumentUseCase;
  final TranslateDocument translateDocumentUseCase;
  final ExportDocument exportDocumentUseCase;

  DocumentTranslationBloc({
    required this.pickDocumentUseCase,
    required this.translateDocumentUseCase,
    required this.exportDocumentUseCase,
  }) : super(const DocumentTranslationInitial()) {
    on<PickDocumentEvent>(_onPickDocument);
    on<TranslateDocumentEvent>(_onTranslateDocument);
    on<ExportDocumentEvent>(_onExportDocument);
    on<ChangeViewModeEvent>(_onChangeViewMode);
    on<ResetDocumentTranslationEvent>(_onReset);
  }

  /// Handle pick document event
  Future<void> _onPickDocument(
    PickDocumentEvent event,
    Emitter<DocumentTranslationState> emit,
  ) async {
    emit(const DocumentPickingInProgress());

    final result = await pickDocumentUseCase(
      sourceLanguage: event.sourceLanguage,
      targetLanguage: event.targetLanguage,
    );

    result.fold(
      (failure) => emit(DocumentTranslationError(failure.message)),
      (document) {
        // Document picked successfully, emit state
        emit(DocumentPickedSuccess(document));

        // Automatically start translation
        add(TranslateDocumentEvent(document));
      },
    );
  }

  /// Handle translate document event
  Future<void> _onTranslateDocument(
    TranslateDocumentEvent event,
    Emitter<DocumentTranslationState> emit,
  ) async {
    final document = event.document;

    if (document.pages.isEmpty) {
      emit(const DocumentTranslationError('Document has no pages to translate'));
      return;
    }

    // Emit progress state
    emit(DocumentTranslationInProgress(
      document: document,
      currentPage: 0,
      totalPages: document.pages.length,
    ));

    // Translate the document
    final result = await translateDocumentUseCase(document);

    result.fold(
      (failure) => emit(DocumentTranslationError(failure.message)),
      (translatedDocument) {
        emit(DocumentTranslationSuccess(document: translatedDocument));
      },
    );
  }

  /// Handle export document event
  Future<void> _onExportDocument(
    ExportDocumentEvent event,
    Emitter<DocumentTranslationState> emit,
  ) async {
    final currentState = state;
    String currentViewMode = 'translated';

    if (currentState is DocumentTranslationSuccess) {
      currentViewMode = currentState.viewMode;
    } else if (currentState is DocumentExportSuccess) {
      currentViewMode = currentState.viewMode;
    }

    emit(DocumentExportInProgress(event.document));

    final result = await exportDocumentUseCase(
      document: event.document,
      format: event.format,
    );

    result.fold(
      (failure) => emit(DocumentTranslationError(failure.message)),
      (exportPath) {
        emit(DocumentExportSuccess(
          document: event.document,
          exportPath: exportPath,
          viewMode: currentViewMode,
        ));
      },
    );
  }

  /// Handle change view mode event
  void _onChangeViewMode(
    ChangeViewModeEvent event,
    Emitter<DocumentTranslationState> emit,
  ) {
    final currentState = state;

    if (currentState is DocumentTranslationSuccess) {
      emit(DocumentTranslationSuccess(
        document: currentState.document,
        viewMode: event.viewMode,
      ));
    } else if (currentState is DocumentExportSuccess) {
      emit(DocumentExportSuccess(
        document: currentState.document,
        exportPath: currentState.exportPath,
        viewMode: event.viewMode,
      ));
    }
  }

  /// Handle reset event
  void _onReset(
    ResetDocumentTranslationEvent event,
    Emitter<DocumentTranslationState> emit,
  ) {
    emit(const DocumentTranslationInitial());
  }
}
