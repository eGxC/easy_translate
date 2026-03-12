import '../../domain/entities/document_scan_entity.dart';
import 'detected_text_model.dart';

/// Model for DocumentPageEntity
class DocumentPageModel extends DocumentPageEntity {
  const DocumentPageModel({
    required super.id,
    required super.imagePath,
    required super.detectedText,
    required super.pageNumber,
    required super.timestamp,
  });

  factory DocumentPageModel.fromEntity(DocumentPageEntity entity) {
    return DocumentPageModel(
      id: entity.id,
      imagePath: entity.imagePath,
      detectedText: DetectedTextModel.fromEntity(entity.detectedText),
      pageNumber: entity.pageNumber,
      timestamp: entity.timestamp,
    );
  }

  factory DocumentPageModel.fromJson(Map<String, dynamic> json) {
    return DocumentPageModel(
      id: json['id'] as String,
      imagePath: json['imagePath'] as String,
      detectedText: DetectedTextModel.fromJson(
        json['detectedText'] as Map<String, dynamic>,
      ),
      pageNumber: json['pageNumber'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'detectedText': (detectedText as DetectedTextModel).toJson(),
      'pageNumber': pageNumber,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Model for DocumentScanEntity
class DocumentScanModel extends DocumentScanEntity {
  const DocumentScanModel({
    required super.id,
    required super.title,
    required super.pages,
    required super.sourceLanguage,
    super.targetLanguage,
    required super.status,
    required super.createdAt,
    super.completedAt,
    super.errorMessage,
  });

  factory DocumentScanModel.fromEntity(DocumentScanEntity entity) {
    return DocumentScanModel(
      id: entity.id,
      title: entity.title,
      pages: entity.pages
          .map((page) => DocumentPageModel.fromEntity(page))
          .toList(),
      sourceLanguage: entity.sourceLanguage,
      targetLanguage: entity.targetLanguage,
      status: entity.status,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
      errorMessage: entity.errorMessage,
    );
  }

  factory DocumentScanModel.fromJson(Map<String, dynamic> json) {
    return DocumentScanModel(
      id: json['id'] as String,
      title: json['title'] as String,
      pages: (json['pages'] as List<dynamic>)
          .map((page) =>
              DocumentPageModel.fromJson(page as Map<String, dynamic>))
          .toList(),
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String?,
      status: ScanStatus.values.firstWhere(
        (s) => s.toString() == 'ScanStatus.${json['status']}',
        orElse: () => ScanStatus.idle,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'pages': pages
          .map((page) => (page as DocumentPageModel).toJson())
          .toList(),
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'errorMessage': errorMessage,
    };
  }
}
