import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/document_entity.dart';
import '../repositories/document_translation_repository.dart';

/// Use case for translating an entire document
@injectable
class TranslateDocument {
  final DocumentTranslationRepository repository;

  TranslateDocument(this.repository);

  /// Translate all pages in the document
  Future<Either<Failure, DocumentEntity>> call(
    DocumentEntity document,
  ) async {
    return await repository.translateDocument(document);
  }
}
