import 'package:equatable/equatable.dart';
import 'detected_text_entity.dart';

/// Overlay position for translated text in AR view
class OverlayPosition extends Equatable {
  final double x;
  final double y;
  final double width;
  final double height;

  const OverlayPosition({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Create position from bounding box
  factory OverlayPosition.fromBoundingBox(TextBoundingBox box) {
    return OverlayPosition(
      x: box.left,
      y: box.top,
      width: box.width,
      height: box.height,
    );
  }

  @override
  List<Object?> get props => [x, y, width, height];
}

/// Represents translated text with overlay information for AR display
class ARTranslationEntity extends Equatable {
  final String id;
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final OverlayPosition position;
  final double confidence;
  final DateTime timestamp;
  final bool isVisible;

  const ARTranslationEntity({
    required this.id,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.position,
    required this.confidence,
    required this.timestamp,
    this.isVisible = true,
  });

  /// Create from detected text
  factory ARTranslationEntity.fromDetectedText({
    required String id,
    required DetectedTextLine detectedLine,
    required String translatedText,
    required String targetLanguage,
  }) {
    return ARTranslationEntity(
      id: id,
      sourceText: detectedLine.text,
      translatedText: translatedText,
      sourceLanguage: detectedLine.language ?? 'auto',
      targetLanguage: targetLanguage,
      position: OverlayPosition.fromBoundingBox(detectedLine.boundingBox),
      confidence: detectedLine.confidence,
      timestamp: DateTime.now(),
    );
  }

  ARTranslationEntity copyWith({
    String? id,
    String? sourceText,
    String? translatedText,
    String? sourceLanguage,
    String? targetLanguage,
    OverlayPosition? position,
    double? confidence,
    DateTime? timestamp,
    bool? isVisible,
  }) {
    return ARTranslationEntity(
      id: id ?? this.id,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      position: position ?? this.position,
      confidence: confidence ?? this.confidence,
      timestamp: timestamp ?? this.timestamp,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sourceText,
        translatedText,
        sourceLanguage,
        targetLanguage,
        position,
        confidence,
        timestamp,
        isVisible,
      ];

  @override
  bool get stringify => true;
}
