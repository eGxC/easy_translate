import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/document_entity.dart';
import '../../domain/entities/document_page_entity.dart';
import '../../domain/repositories/document_translation_repository.dart';
import '../datasources/document_translation_datasource.dart';
import '../models/document_model.dart';
import '../models/document_page_model.dart';

/// Implementation of DocumentTranslationRepository
@LazySingleton(as: DocumentTranslationRepository)
class DocumentTranslationRepositoryImpl implements DocumentTranslationRepository {
  final DocumentTranslationDataSource dataSource;

  DocumentTranslationRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, DocumentEntity>> pickDocument({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final document = await dataSource.pickDocument(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      // If it's an image file, extract text immediately
      if (dataSource.isImageFile(document.filePath)) {
        final page = await dataSource.extractTextFromImage(
          document.filePath,
          1,
        );

        final updatedDocument = document.copyWith(
          pages: [page],
        );

        return Right(updatedDocument);
      }

      // For PDFs, we'll need to convert to images first
      // For MVP, we'll treat PDF as a single page
      if (dataSource.isPdfFile(document.filePath)) {
        // TODO: For full implementation, convert PDF pages to images
        // For now, return document with empty pages
        return Right(document);
      }

      return Right(document);
    } on FileFailure catch (e) {
      return Left(FileFailure(e.message));
    } catch (e) {
      return Left(FileFailure('Failed to pick document: $e'));
    }
  }

  @override
  Future<Either<Failure, DocumentPageEntity>> extractTextFromPage(
    String imagePath,
    int pageNumber,
  ) async {
    try {
      final page = await dataSource.extractTextFromImage(
        imagePath,
        pageNumber,
      );
      return Right(page);
    } on OcrFailure catch (e) {
      return Left(OcrFailure(e.message));
    } catch (e) {
      return Left(OcrFailure('Failed to extract text: $e'));
    }
  }

  @override
  Future<Either<Failure, DocumentPageEntity>> translatePage({
    required DocumentPageEntity page,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      if (page.originalText.isEmpty) {
        return Left(TranslationFailure('No text to translate'));
      }

      final translatedText = await dataSource.translateText(
        text: page.originalText,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      final translatedPage = DocumentPageModel(
        pageNumber: page.pageNumber,
        originalText: page.originalText,
        translatedText: translatedText,
        imagePath: page.imagePath,
        confidence: page.confidence,
      );

      return Right(translatedPage);
    } on TranslationFailure catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to translate page: $e'));
    }
  }

  @override
  Future<Either<Failure, DocumentEntity>> translateDocument(
    DocumentEntity document,
  ) async {
    try {
      final translatedPages = <DocumentPageModel>[];

      for (final page in document.pages) {
        if (page.originalText.isEmpty) {
          // Skip pages with no text
          translatedPages.add(DocumentPageModel.fromEntity(page));
          continue;
        }

        final translatedText = await dataSource.translateText(
          text: page.originalText,
          sourceLanguage: document.sourceLanguage,
          targetLanguage: document.targetLanguage,
        );

        translatedPages.add(
          DocumentPageModel(
            pageNumber: page.pageNumber,
            originalText: page.originalText,
            translatedText: translatedText,
            imagePath: page.imagePath,
            confidence: page.confidence,
          ),
        );
      }

      final translatedDocument = DocumentModel(
        id: document.id,
        fileName: document.fileName,
        filePath: document.filePath,
        sourceLanguage: document.sourceLanguage,
        targetLanguage: document.targetLanguage,
        pages: translatedPages,
        createdAt: document.createdAt,
        exportPath: document.exportPath,
      );

      return Right(translatedDocument);
    } on TranslationFailure catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(TranslationFailure('Failed to translate document: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportAsText(DocumentEntity document) async {
    try {
      final documentModel = DocumentModel.fromEntity(document);
      final path = await dataSource.exportAsText(documentModel);
      return Right(path);
    } catch (e) {
      return Left(FileFailure('Failed to export as text: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportAsPdf(DocumentEntity document) async {
    try {
      final documentModel = DocumentModel.fromEntity(document);
      final path = await dataSource.exportAsPdf(documentModel);
      return Right(path);
    } catch (e) {
      return Left(FileFailure('Failed to export as PDF: $e'));
    }
  }

  @override
  List<String> getSupportedFileTypes() {
    return dataSource.getSupportedFileTypes();
  }
}
