import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/document_entity.dart';
import '../repositories/document_translation_repository.dart';

/// Use case for picking a document from device storage
@injectable
class PickDocument {
  final DocumentTranslationRepository repository;

  PickDocument(this.repository);

  /// Pick a document with specified source and target languages
  Future<Either<Failure, DocumentEntity>> call({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    return await repository.pickDocument(
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }
}
