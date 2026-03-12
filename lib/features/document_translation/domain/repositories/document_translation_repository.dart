import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/document_entity.dart';
import '../entities/document_page_entity.dart';

/// Repository for document translation operations
abstract class DocumentTranslationRepository {
  /// Pick a document (PDF or image) from device storage
  Future<Either<Failure, DocumentEntity>> pickDocument({
    required String sourceLanguage,
    required String targetLanguage,
  });

  /// Extract text from a specific page using OCR
  Future<Either<Failure, DocumentPageEntity>> extractTextFromPage(
    String imagePath,
    int pageNumber,
  );

  /// Translate a single page
  Future<Either<Failure, DocumentPageEntity>> translatePage({
    required DocumentPageEntity page,
    required String sourceLanguage,
    required String targetLanguage,
  });

  /// Translate entire document (all pages)
  Future<Either<Failure, DocumentEntity>> translateDocument(
    DocumentEntity document,
  );

  /// Export translated document as text file
  Future<Either<Failure, String>> exportAsText(DocumentEntity document);

  /// Export translated document as PDF (optional for MVP)
  Future<Either<Failure, String>> exportAsPdf(DocumentEntity document);

  /// Get supported file types
  List<String> getSupportedFileTypes();
}
