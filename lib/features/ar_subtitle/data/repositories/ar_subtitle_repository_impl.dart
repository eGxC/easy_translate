import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/detected_text_entity.dart';
import '../../domain/entities/ar_translation_entity.dart';
import '../../domain/entities/document_scan_entity.dart';
import '../../domain/repositories/ar_subtitle_repository.dart';
import '../datasources/ar_subtitle_datasource.dart';
import '../models/detected_text_model.dart';
import '../models/document_scan_model.dart';

/// Implementation of ARSubtitleRepository
class ARSubtitleRepositoryImpl implements ARSubtitleRepository {
  final ARSubtitleDataSource _dataSource;
  final Uuid _uuid;

  // In-memory storage for document scans (could be replaced with local DB)
  final Map<String, DocumentScanModel> _documentScans = {};

  ARSubtitleRepositoryImpl({
    required ARSubtitleDataSource dataSource,
    required Uuid uuid,
  })  : _dataSource = dataSource,
        _uuid = uuid;

  @override
  Future<Either<Failure, CameraController>> startCamera(
    CameraDescription cameraDescription,
  ) async {
    try {
      final controller = await _dataSource.startCamera(cameraDescription);
      return Right(controller);
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> stopCamera() async {
    try {
      await _dataSource.stopCamera();
      return const Right(unit);
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DetectedTextEntity>> detectTextFromCamera(
    CameraImage cameraImage,
  ) async {
    try {
      final detectedText = await _dataSource.detectTextFromCamera(cameraImage);
      return Right(detectedText);
    } catch (e) {
      return Left(OCRFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DetectedTextEntity>> detectTextFromImage(
    String imagePath,
  ) async {
    try {
      final detectedText = await _dataSource.detectTextFromImage(imagePath);
      return Right(detectedText);
    } catch (e) {
      return Left(OCRFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ARTranslationEntity>>> translateDetectedText({
    required DetectedTextEntity detectedText,
    required String targetLanguage,
  }) async {
    try {
      final translations = await _dataSource.translateDetectedText(
        detectedText: detectedText,
        targetLanguage: targetLanguage,
      );
      return Right(translations);
    } catch (e) {
      return Left(TranslationFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final translatedText = await _dataSource.translateText(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      return Right(translatedText);
    } catch (e) {
      return Left(TranslationFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DocumentPageEntity>> scanDocumentPage({
    required String imagePath,
    required int pageNumber,
  }) async {
    try {
      final detectedText = await _dataSource.detectTextFromImage(imagePath);

      final page = DocumentPageModel(
        id: _uuid.v4(),
        imagePath: imagePath,
        detectedText: detectedText,
        pageNumber: pageNumber,
        timestamp: DateTime.now(),
      );

      return Right(page);
    } catch (e) {
      return Left(OCRFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DocumentScanEntity>> createDocumentScan({
    required String title,
    required String sourceLanguage,
  }) async {
    try {
      final documentScan = DocumentScanModel(
        id: _uuid.v4(),
        title: title,
        pages: [],
        sourceLanguage: sourceLanguage,
        status: ScanStatus.idle,
        createdAt: DateTime.now(),
      );

      _documentScans[documentScan.id] = documentScan;
      return Right(documentScan);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DocumentScanEntity>> addPageToDocument({
    required String documentId,
    required DocumentPageEntity page,
  }) async {
    try {
      final existingDoc = _documentScans[documentId];
      if (existingDoc == null) {
        return Left(CacheFailure(message: 'Document not found'));
      }

      final updatedPages = [...existingDoc.pages, page];
      final updatedDoc = DocumentScanModel(
        id: existingDoc.id,
        title: existingDoc.title,
        pages: updatedPages,
        sourceLanguage: existingDoc.sourceLanguage,
        targetLanguage: existingDoc.targetLanguage,
        status: ScanStatus.scanning,
        createdAt: existingDoc.createdAt,
        completedAt: existingDoc.completedAt,
        errorMessage: existingDoc.errorMessage,
      );

      _documentScans[documentId] = updatedDoc;
      return Right(updatedDoc);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DocumentScanEntity>> getDocumentScan(
    String id,
  ) async {
    try {
      final doc = _documentScans[id];
      if (doc == null) {
        return Left(CacheFailure(message: 'Document not found'));
      }
      return Right(doc);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DocumentScanEntity>>> getAllDocumentScans() async {
    try {
      final scans = _documentScans.values.toList();
      return Right(scans);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteDocumentScan(String id) async {
    try {
      _documentScans.remove(id);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> speakTranslation({
    required String text,
    required String languageCode,
  }) async {
    try {
      await _dataSource.speakTranslation(
        text: text,
        languageCode: languageCode,
      );
      return const Right(unit);
    } catch (e) {
      return Left(TTSFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> stopSpeaking() async {
    try {
      await _dataSource.stopSpeaking();
      return const Right(unit);
    } catch (e) {
      return Left(TTSFailure(message: e.toString()));
    }
  }

  @override
  bool get isSpeaking => _dataSource.isSpeaking;
}
