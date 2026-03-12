import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/document_scan_entity.dart';
import '../repositories/ar_subtitle_repository.dart';

/// Parameters for scanning document page
class ScanDocumentPageParams {
  final String imagePath;
  final int pageNumber;

  const ScanDocumentPageParams({
    required this.imagePath,
    required this.pageNumber,
  });
}

/// Use case for scanning a document page
class ScanDocumentPage
    implements UseCase<DocumentPageEntity, ScanDocumentPageParams> {
  final ARSubtitleRepository repository;

  ScanDocumentPage(this.repository);

  @override
  Future<Either<Failure, DocumentPageEntity>> call(
    ScanDocumentPageParams params,
  ) async {
    return await repository.scanDocumentPage(
      imagePath: params.imagePath,
      pageNumber: params.pageNumber,
    );
  }
}

/// Parameters for creating document scan
class CreateDocumentScanParams {
  final String title;
  final String sourceLanguage;

  const CreateDocumentScanParams({
    required this.title,
    required this.sourceLanguage,
  });
}

/// Use case for creating a new document scan
class CreateDocumentScan
    implements UseCase<DocumentScanEntity, CreateDocumentScanParams> {
  final ARSubtitleRepository repository;

  CreateDocumentScan(this.repository);

  @override
  Future<Either<Failure, DocumentScanEntity>> call(
    CreateDocumentScanParams params,
  ) async {
    return await repository.createDocumentScan(
      title: params.title,
      sourceLanguage: params.sourceLanguage,
    );
  }
}

/// Parameters for adding page to document
class AddPageToDocumentParams {
  final String documentId;
  final DocumentPageEntity page;

  const AddPageToDocumentParams({
    required this.documentId,
    required this.page,
  });
}

/// Use case for adding page to existing document
class AddPageToDocument
    implements UseCase<DocumentScanEntity, AddPageToDocumentParams> {
  final ARSubtitleRepository repository;

  AddPageToDocument(this.repository);

  @override
  Future<Either<Failure, DocumentScanEntity>> call(
    AddPageToDocumentParams params,
  ) async {
    return await repository.addPageToDocument(
      documentId: params.documentId,
      page: params.page,
    );
  }
}
