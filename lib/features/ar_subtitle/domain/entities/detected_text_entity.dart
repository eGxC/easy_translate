import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Represents a bounding box for detected text
class TextBoundingBox extends Equatable {
  final double left;
  final double top;
  final double width;
  final double height;

  const TextBoundingBox({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  @override
  List<Object?> get props => [left, top, width, height];
}

/// Represents a single line of detected text with its position
class DetectedTextLine extends Equatable {
  final String text;
  final TextBoundingBox boundingBox;
  final double confidence;
  final String? language;

  const DetectedTextLine({
    required this.text,
    required this.boundingBox,
    required this.confidence,
    this.language,
  });

  @override
  List<Object?> get props => [text, boundingBox, confidence, language];
}

/// Represents detected text from OCR with metadata
class DetectedTextEntity extends Equatable {
  final String id;
  final String fullText;
  final List<DetectedTextLine> lines;
  final double averageConfidence;
  final DateTime timestamp;
  final String? detectedLanguage;

  const DetectedTextEntity({
    required this.id,
    required this.fullText,
    required this.lines,
    required this.averageConfidence,
    required this.timestamp,
    this.detectedLanguage,
  });

  bool get hasText => fullText.trim().isNotEmpty;

  bool get hasHighConfidence => averageConfidence >= 0.7;

  @override
  List<Object?> get props => [
        id,
        fullText,
        lines,
        averageConfidence,
        timestamp,
        detectedLanguage,
      ];

  @override
  bool get stringify => true;
}
