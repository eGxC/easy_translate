import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/detected_text_entity.dart';
import '../entities/ar_translation_entity.dart';
import '../entities/document_scan_entity.dart';

/// Abstract repository for AR Subtitle feature
///
/// Defines the contract for camera, OCR, translation, and document scanning operations.
/// Implementations should handle all data operations including camera setup,
/// text detection, translation, and TTS.
abstract class ARSubtitleRepository {
  /// Initialize and start camera
  ///
  /// [cameraDescription] - The camera to use (front/back)
  /// Returns [CameraController] on success or [Failure] on error
  Future<Either<Failure, CameraController>> startCamera(
    CameraDescription cameraDescription,
  );

  /// Stop and dispose camera
  Future<Either<Failure, Unit>> stopCamera();

  /// Detect text from camera frame
  ///
  /// [cameraImage] - The camera image to process
  /// Returns detected text with bounding boxes
  Future<Either<Failure, DetectedTextEntity>> detectTextFromCamera(
    CameraImage cameraImage,
  );

  /// Detect text from image file (for document scanning or gallery)
  ///
  /// [imagePath] - Path to the image file
  /// Returns detected text with bounding boxes
  Future<Either<Failure, DetectedTextEntity>> detectTextFromImage(
    String imagePath,
  );

  /// Translate detected text for AR overlay
  ///
  /// [detectedText] - The detected text entity
  /// [targetLanguage] - Target language code
  /// Returns list of translated text with overlay positions
  Future<Either<Failure, List<ARTranslationEntity>>> translateDetectedText({
    required DetectedTextEntity detectedText,
    required String targetLanguage,
  });

  /// Translate a single text line (for optimization)
  ///
  /// [text] - The text to translate
  /// [sourceLanguage] - Source language code (use 'auto' for detection)
  /// [targetLanguage] - Target language code
  /// Returns translated text
  Future<Either<Failure, String>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  /// Scan document page
  ///
  /// [imagePath] - Path to the document image
  /// [pageNumber] - Page number in the document
  /// Returns scanned page with detected text
  Future<Either<Failure, DocumentPageEntity>> scanDocumentPage({
    required String imagePath,
    required int pageNumber,
  });

  /// Create a new document scan session
  ///
  /// [title] - Document title
  /// [sourceLanguage] - Source language code
  /// Returns new document scan entity
  Future<Either<Failure, DocumentScanEntity>> createDocumentScan({
    required String title,
    required String sourceLanguage,
  });

  /// Add page to existing document scan
  ///
  /// [documentId] - Document ID
  /// [page] - Page to add
  /// Returns updated document scan entity
  Future<Either<Failure, DocumentScanEntity>> addPageToDocument({
    required String documentId,
    required DocumentPageEntity page,
  });

  /// Get document scan by ID
  Future<Either<Failure, DocumentScanEntity>> getDocumentScan(String id);

  /// Get all document scans
  Future<Either<Failure, List<DocumentScanEntity>>> getAllDocumentScans();

  /// Delete document scan
  Future<Either<Failure, Unit>> deleteDocumentScan(String id);

  /// Speak translated text using TTS
  ///
  /// [text] - Text to speak
  /// [languageCode] - Language code for TTS
  /// Returns [Unit] on success or [Failure] on error
  Future<Either<Failure, Unit>> speakTranslation({
    required String text,
    required String languageCode,
  });

  /// Stop current TTS playback
  Future<Either<Failure, Unit>> stopSpeaking();

  /// Check if TTS is currently speaking
  bool get isSpeaking;
}
