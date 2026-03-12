import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/document_entity.dart';
import '../repositories/document_translation_repository.dart';

/// Format for exporting translated document
enum ExportFormat {
  text,
  pdf,
}

/// Use case for exporting translated document
@injectable
class ExportDocument {
  final DocumentTranslationRepository repository;

  ExportDocument(this.repository);

  /// Export document in specified format
  Future<Either<Failure, String>> call({
    required DocumentEntity document,
    required ExportFormat format,
  }) async {
    switch (format) {
      case ExportFormat.text:
        return await repository.exportAsText(document);
      case ExportFormat.pdf:
        return await repository.exportAsPdf(document);
    }
  }
}
