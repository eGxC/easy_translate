import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/document_page_entity.dart';
import '../repositories/document_translation_repository.dart';

/// Use case for extracting text from a document page using OCR
@injectable
class ExtractTextFromDocument {
  final DocumentTranslationRepository repository;

  ExtractTextFromDocument(this.repository);

  /// Extract text from a specific page
  Future<Either<Failure, DocumentPageEntity>> call({
    required String imagePath,
    required int pageNumber,
  }) async {
    return await repository.extractTextFromPage(imagePath, pageNumber);
  }
}
