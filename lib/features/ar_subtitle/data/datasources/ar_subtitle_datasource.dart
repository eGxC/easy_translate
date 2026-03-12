import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/mlkit_ocr_service.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/services/translation_service_provider.dart';
import '../../../text_translation/data/datasources/translation_remote_datasource.dart';
import '../../domain/entities/detected_text_entity.dart';
import '../models/detected_text_model.dart';
import '../models/ar_translation_model.dart';

/// Data source for AR Subtitle feature
///
/// Integrates camera, OCR, translation, and TTS services
/// to provide real-time AR translation capabilities.
abstract class ARSubtitleDataSource {
  /// Initialize and start camera
  Future<CameraController> startCamera(CameraDescription cameraDescription);

  /// Stop and dispose camera
  Future<void> stopCamera();

  /// Detect text from camera frame
  Future<DetectedTextModel> detectTextFromCamera(CameraImage cameraImage);

  /// Detect text from image file
  Future<DetectedTextModel> detectTextFromImage(String imagePath);

  /// Translate detected text lines
  Future<List<ARTranslationModel>> translateDetectedText({
    required DetectedTextEntity detectedText,
    required String targetLanguage,
  });

  /// Translate single text
  Future<String> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  /// Speak translated text
  Future<void> speakTranslation({
    required String text,
    required String languageCode,
  });

  /// Stop TTS playback
  Future<void> stopSpeaking();

  /// Check if currently speaking
  bool get isSpeaking;
}

/// Implementation of AR Subtitle data source
class ARSubtitleDataSourceImpl implements ARSubtitleDataSource {
  final MLKitOcrService _ocrService;
  final TtsService _ttsService;
  final TranslationServiceProvider _translationServiceProvider;
  final Uuid _uuid;

  CameraController? _cameraController;

  ARSubtitleDataSourceImpl({
    required MLKitOcrService ocrService,
    required TtsService ttsService,
    required TranslationServiceProvider translationServiceProvider,
    required Uuid uuid,
  })  : _ocrService = ocrService,
        _ttsService = ttsService,
        _translationServiceProvider = translationServiceProvider,
        _uuid = uuid;

  @override
  Future<CameraController> startCamera(
    CameraDescription cameraDescription,
  ) async {
    // Dispose existing controller if any
    if (_cameraController != null) {
      await stopCamera();
    }

    _cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.bgra8888,
    );

    await _cameraController!.initialize();
    return _cameraController!;
  }

  @override
  Future<void> stopCamera() async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }
  }

  @override
  Future<DetectedTextModel> detectTextFromCamera(
    CameraImage cameraImage,
  ) async {
    try {
      // Convert CameraImage to format suitable for ML Kit
      final bytes = _convertCameraImageToBytes(cameraImage);

      // Perform OCR
      final recognizedText = await _ocrService.recognizeFromBytes(
        bytes,
        imageWidth: cameraImage.width,
        imageHeight: cameraImage.height,
      );

      // Convert to DetectedTextModel
      return _convertToDetectedTextModel(recognizedText);
    } catch (e) {
      throw Exception('Failed to detect text from camera: $e');
    }
  }

  @override
  Future<DetectedTextModel> detectTextFromImage(String imagePath) async {
    try {
      final xFile = XFile(imagePath);
      final recognizedText = await _ocrService.recognizeFromFile(xFile);

      return _convertToDetectedTextModel(recognizedText);
    } catch (e) {
      throw Exception('Failed to detect text from image: $e');
    }
  }

  @override
  Future<List<ARTranslationModel>> translateDetectedText({
    required DetectedTextEntity detectedText,
    required String targetLanguage,
  }) async {
    final translations = <ARTranslationModel>[];

    // Get translation data source
    final translationDataSource =
        _translationServiceProvider.getActiveDataSource();

    // Translate each line
    for (final line in detectedText.lines) {
      if (line.text.trim().isEmpty) continue;

      try {
        final result = await translationDataSource.translateText(
          text: line.text,
          sourceLanguage: line.language ?? 'auto',
          targetLanguage: targetLanguage,
        );

        final translation = ARTranslationModel(
          id: _uuid.v4(),
          sourceText: line.text,
          translatedText: result.translatedText,
          sourceLanguage: line.language ?? 'auto',
          targetLanguage: targetLanguage,
          position: OverlayPositionModel(
            x: line.boundingBox.left,
            y: line.boundingBox.top,
            width: line.boundingBox.width,
            height: line.boundingBox.height,
          ),
          confidence: line.confidence,
          timestamp: DateTime.now(),
          isVisible: true,
        );

        translations.add(translation);
      } catch (e) {
        // Log error but continue with other lines
        print('Failed to translate line "${line.text}": $e');
      }
    }

    return translations;
  }

  @override
  Future<String> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final translationDataSource =
        _translationServiceProvider.getActiveDataSource();

    final result = await translationDataSource.translateText(
      text: text,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );

    return result.translatedText;
  }

  @override
  Future<void> speakTranslation({
    required String text,
    required String languageCode,
  }) async {
    await _ttsService.speak(text, languageCode);
  }

  @override
  Future<void> stopSpeaking() async {
    await _ttsService.stop();
  }

  @override
  bool get isSpeaking => _ttsService.isSpeaking;

  /// Convert CameraImage to bytes for ML Kit processing
  Uint8List _convertCameraImageToBytes(CameraImage image) {
    try {
      // For BGRA8888 format, we can use the planes directly
      if (image.format.group == ImageFormatGroup.bgra8888) {
        return image.planes[0].bytes;
      }

      // For other formats, we need to convert
      // This is a simplified conversion - production code might need more robust handling
      final allBytes = <int>[];
      for (final plane in image.planes) {
        allBytes.addAll(plane.bytes);
      }
      return Uint8List.fromList(allBytes);
    } catch (e) {
      throw Exception('Failed to convert camera image to bytes: $e');
    }
  }

  /// Convert ML Kit RecognizedText to DetectedTextModel
  DetectedTextModel _convertToDetectedTextModel(
    RecognizedText recognizedText,
  ) {
    final lines = <DetectedTextLineModel>[];

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        // Extract bounding box if available
        // Note: ML Kit provides corner points, we need to calculate bounding box
        final boundingBox = TextBoundingBoxModel(
          left: 0, // These would need to be calculated from line.cornerPoints
          top: 0,
          width: 0,
          height: 0,
        );

        lines.add(
          DetectedTextLineModel(
            text: line.text,
            boundingBox: boundingBox,
            confidence: line.confidence,
            language: null, // ML Kit doesn't provide per-line language
          ),
        );
      }
    }

    return DetectedTextModel(
      id: _uuid.v4(),
      fullText: recognizedText.text,
      lines: lines,
      averageConfidence: recognizedText.confidence,
      timestamp: DateTime.now(),
      detectedLanguage: null,
    );
  }
}
