import '../../domain/entities/ar_translation_entity.dart';

/// Model for OverlayPosition
class OverlayPositionModel extends OverlayPosition {
  const OverlayPositionModel({
    required super.x,
    required super.y,
    required super.width,
    required super.height,
  });

  factory OverlayPositionModel.fromEntity(OverlayPosition entity) {
    return OverlayPositionModel(
      x: entity.x,
      y: entity.y,
      width: entity.width,
      height: entity.height,
    );
  }

  factory OverlayPositionModel.fromJson(Map<String, dynamic> json) {
    return OverlayPositionModel(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    };
  }
}

/// Model for ARTranslationEntity
class ARTranslationModel extends ARTranslationEntity {
  const ARTranslationModel({
    required super.id,
    required super.sourceText,
    required super.translatedText,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.position,
    required super.confidence,
    required super.timestamp,
    super.isVisible,
  });

  factory ARTranslationModel.fromEntity(ARTranslationEntity entity) {
    return ARTranslationModel(
      id: entity.id,
      sourceText: entity.sourceText,
      translatedText: entity.translatedText,
      sourceLanguage: entity.sourceLanguage,
      targetLanguage: entity.targetLanguage,
      position: OverlayPositionModel.fromEntity(entity.position),
      confidence: entity.confidence,
      timestamp: entity.timestamp,
      isVisible: entity.isVisible,
    );
  }

  factory ARTranslationModel.fromJson(Map<String, dynamic> json) {
    return ARTranslationModel(
      id: json['id'] as String,
      sourceText: json['sourceText'] as String,
      translatedText: json['translatedText'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      position: OverlayPositionModel.fromJson(
        json['position'] as Map<String, dynamic>,
      ),
      confidence: (json['confidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isVisible: json['isVisible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceText': sourceText,
      'translatedText': translatedText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'position': (position as OverlayPositionModel).toJson(),
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
      'isVisible': isVisible,
    };
  }
}
