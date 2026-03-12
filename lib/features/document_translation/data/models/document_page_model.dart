import '../../domain/entities/document_page_entity.dart';

/// Model for DocumentPageEntity
class DocumentPageModel extends DocumentPageEntity {
  const DocumentPageModel({
    required super.pageNumber,
    required super.originalText,
    super.translatedText,
    super.imagePath,
    super.confidence,
    super.isTranslating,
    super.error,
  });

  factory DocumentPageModel.fromEntity(DocumentPageEntity entity) {
    return DocumentPageModel(
      pageNumber: entity.pageNumber,
      originalText: entity.originalText,
      translatedText: entity.translatedText,
      imagePath: entity.imagePath,
      confidence: entity.confidence,
      isTranslating: entity.isTranslating,
      error: entity.error,
    );
  }

  factory DocumentPageModel.fromJson(Map<String, dynamic> json) {
    return DocumentPageModel(
      pageNumber: json['pageNumber'] as int,
      originalText: json['originalText'] as String,
      translatedText: json['translatedText'] as String?,
      imagePath: json['imagePath'] as String?,
      confidence: json['confidence'] as double?,
      isTranslating: json['isTranslating'] as bool? ?? false,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pageNumber': pageNumber,
      'originalText': originalText,
      'translatedText': translatedText,
      'imagePath': imagePath,
      'confidence': confidence,
      'isTranslating': isTranslating,
      'error': error,
    };
  }

  DocumentPageModel copyWith({
    int? pageNumber,
    String? originalText,
    String? translatedText,
    String? imagePath,
    double? confidence,
    bool? isTranslating,
    String? error,
  }) {
    return DocumentPageModel(
      pageNumber: pageNumber ?? this.pageNumber,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      imagePath: imagePath ?? this.imagePath,
      confidence: confidence ?? this.confidence,
      isTranslating: isTranslating ?? this.isTranslating,
      error: error ?? this.error,
    );
  }
}
