import '../../domain/entities/detected_text_entity.dart';

/// Model for TextBoundingBox
class TextBoundingBoxModel extends TextBoundingBox {
  const TextBoundingBoxModel({
    required super.left,
    required super.top,
    required super.width,
    required super.height,
  });

  factory TextBoundingBoxModel.fromEntity(TextBoundingBox entity) {
    return TextBoundingBoxModel(
      left: entity.left,
      top: entity.top,
      width: entity.width,
      height: entity.height,
    );
  }

  factory TextBoundingBoxModel.fromJson(Map<String, dynamic> json) {
    return TextBoundingBoxModel(
      left: (json['left'] as num).toDouble(),
      top: (json['top'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'left': left,
      'top': top,
      'width': width,
      'height': height,
    };
  }
}

/// Model for DetectedTextLine
class DetectedTextLineModel extends DetectedTextLine {
  const DetectedTextLineModel({
    required super.text,
    required super.boundingBox,
    required super.confidence,
    super.language,
  });

  factory DetectedTextLineModel.fromEntity(DetectedTextLine entity) {
    return DetectedTextLineModel(
      text: entity.text,
      boundingBox: TextBoundingBoxModel.fromEntity(entity.boundingBox),
      confidence: entity.confidence,
      language: entity.language,
    );
  }

  factory DetectedTextLineModel.fromJson(Map<String, dynamic> json) {
    return DetectedTextLineModel(
      text: json['text'] as String,
      boundingBox: TextBoundingBoxModel.fromJson(
        json['boundingBox'] as Map<String, dynamic>,
      ),
      confidence: (json['confidence'] as num).toDouble(),
      language: json['language'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'boundingBox': (boundingBox as TextBoundingBoxModel).toJson(),
      'confidence': confidence,
      'language': language,
    };
  }
}

/// Model for DetectedTextEntity
class DetectedTextModel extends DetectedTextEntity {
  const DetectedTextModel({
    required super.id,
    required super.fullText,
    required super.lines,
    required super.averageConfidence,
    required super.timestamp,
    super.detectedLanguage,
  });

  factory DetectedTextModel.fromEntity(DetectedTextEntity entity) {
    return DetectedTextModel(
      id: entity.id,
      fullText: entity.fullText,
      lines: entity.lines
          .map((line) => DetectedTextLineModel.fromEntity(line))
          .toList(),
      averageConfidence: entity.averageConfidence,
      timestamp: entity.timestamp,
      detectedLanguage: entity.detectedLanguage,
    );
  }

  factory DetectedTextModel.fromJson(Map<String, dynamic> json) {
    return DetectedTextModel(
      id: json['id'] as String,
      fullText: json['fullText'] as String,
      lines: (json['lines'] as List<dynamic>)
          .map((line) =>
              DetectedTextLineModel.fromJson(line as Map<String, dynamic>))
          .toList(),
      averageConfidence: (json['averageConfidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      detectedLanguage: json['detectedLanguage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullText': fullText,
      'lines': lines
          .map((line) => (line as DetectedTextLineModel).toJson())
          .toList(),
      'averageConfidence': averageConfidence,
      'timestamp': timestamp.toIso8601String(),
      'detectedLanguage': detectedLanguage,
    };
  }
}
