import 'dart:typed_data';
import 'dart:ui';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// Represents recognized text from an image
class RecognizedText {
  final String text;
  final List<OcrTextBlock> blocks;
  final double confidence;

  RecognizedText({
    required this.text,
    required this.blocks,
    required this.confidence,
  });

  @override
  String toString() => 'RecognizedText: $text (confidence: $confidence)';
}

/// Represents a block of text in an image
class OcrTextBlock {
  final String text;
  final List<OcrTextLine> lines;
  final double confidence;

  OcrTextBlock({
    required this.text,
    required this.lines,
    required this.confidence,
  });
}

/// Represents a line of text
class OcrTextLine {
  final String text;
  final double confidence;

  OcrTextLine({
    required this.text,
    required this.confidence,
  });
}

/// Service for ML Kit text recognition (OCR)
@lazySingleton
class MLKitOcrService {
  late TextRecognizer _textRecognizer;
  bool _isInitialized = false;

  /// Initialize the OCR service
  /// This should be called once during app startup
  Future<void> initialize() async {
    try {
      _textRecognizer = TextRecognizer();
      _isInitialized = true;
      print('✅ ML Kit OCR Service initialized');
    } catch (e) {
      print('❌ Error initializing ML Kit OCR: $e');
      rethrow;
    }
  }

  /// Recognize text from an image file
  /// Supports multiple scripts: Latin, Chinese, Japanese, Korean, Thai, Devanagari
  Future<RecognizedText> recognizeFromFile(XFile imageFile) async {
    if (!_isInitialized) {
      throw Exception('OCR service not initialized. Call initialize() first.');
    }

    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);

      final recognizedTextFromML = await _textRecognizer.processImage(
        inputImage,
      );

      final text = recognizedTextFromML.text;
      final blocks = <OcrTextBlock>[];

      for (final block in recognizedTextFromML.blocks) {
        final lines = <OcrTextLine>[];
        double blockConfidenceSum = 0.0;
        int lineCount = 0;

        for (final line in block.lines) {
          // Calculate line confidence from elements if available
          double lineConfidence = 0.0;
          if (line.elements.isNotEmpty) {
            lineConfidence = line.elements.fold<double>(
              0.0,
              (sum, el) => sum + (el.confidence ?? 0.0),
            ) / line.elements.length;
          }

          lines.add(
            OcrTextLine(
              text: line.text,
              confidence: lineConfidence,
            ),
          );
          blockConfidenceSum += lineConfidence;
          lineCount++;
        }

        blocks.add(
          OcrTextBlock(
            text: block.text,
            lines: lines,
            confidence: lineCount > 0 ? blockConfidenceSum / lineCount : 0.0,
          ),
        );
      }

      // Calculate average confidence
      double avgConfidence = 0.0;
      if (blocks.isNotEmpty) {
        final sum = blocks.fold<double>(0.0, (sum, block) => sum + block.confidence);
        avgConfidence = sum / blocks.length;
      }

      final result = RecognizedText(
        text: text,
        blocks: blocks,
        confidence: avgConfidence,
      );

      print('✅ OCR completed: ${text.length} characters recognized');
      return result;
    } catch (e) {
      print('❌ Error recognizing text: $e');
      rethrow;
    }
  }

  /// Recognize text from image bytes
  Future<RecognizedText> recognizeFromBytes(
    Uint8List bytes, {
    required int imageWidth,
    required int imageHeight,
    int? bytesPerRow,
  }) async {
    if (!_isInitialized) {
      throw Exception('OCR service not initialized. Call initialize() first.');
    }

    try {
      // Calculate bytesPerRow if not provided (assuming BGRA8888 format = 4 bytes per pixel)
      final calculatedBytesPerRow = bytesPerRow ?? (imageWidth * 4);

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(imageWidth.toDouble(), imageHeight.toDouble()),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.bgra8888,
          bytesPerRow: calculatedBytesPerRow,
        ),
      );

      final recognizedTextFromML = await _textRecognizer.processImage(
        inputImage,
      );

      final text = recognizedTextFromML.text;
      final blocks = <OcrTextBlock>[];

      for (final block in recognizedTextFromML.blocks) {
        final lines = <OcrTextLine>[];
        double blockConfidenceSum = 0.0;
        int lineCount = 0;

        for (final line in block.lines) {
          // Calculate line confidence from elements if available
          double lineConfidence = 0.0;
          if (line.elements.isNotEmpty) {
            lineConfidence = line.elements.fold<double>(
              0.0,
              (sum, el) => sum + (el.confidence ?? 0.0),
            ) / line.elements.length;
          }

          lines.add(
            OcrTextLine(
              text: line.text,
              confidence: lineConfidence,
            ),
          );
          blockConfidenceSum += lineConfidence;
          lineCount++;
        }

        blocks.add(
          OcrTextBlock(
            text: block.text,
            lines: lines,
            confidence: lineCount > 0 ? blockConfidenceSum / lineCount : 0.0,
          ),
        );
      }

      // Calculate average confidence
      double avgConfidence = 0.0;
      if (blocks.isNotEmpty) {
        final sum = blocks.fold<double>(0.0, (sum, block) => sum + block.confidence);
        avgConfidence = sum / blocks.length;
      }

      return RecognizedText(
        text: text,
        blocks: blocks,
        confidence: avgConfidence,
      );
    } catch (e) {
      print('❌ Error recognizing text from bytes: $e');
      rethrow;
    }
  }

  /// Get current initialization status
  bool get isInitialized => _isInitialized;

  /// Close and clean up resources
  Future<void> dispose() async {
    try {
      if (_isInitialized) {
        await _textRecognizer.close();
        _isInitialized = false;
        print('✅ ML Kit OCR Service disposed');
      }
    } catch (e) {
      print('❌ Error disposing OCR service: $e');
    }
  }
}
