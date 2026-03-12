import '../../domain/entities/document_entity.dart';
import 'document_page_model.dart';

/// Model for DocumentEntity
class DocumentModel extends DocumentEntity {
  const DocumentModel({
    required super.id,
    required super.fileName,
    required super.filePath,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.pages,
    required super.createdAt,
    super.exportPath,
  });

  factory DocumentModel.fromEntity(DocumentEntity entity) {
    return DocumentModel(
      id: entity.id,
      fileName: entity.fileName,
      filePath: entity.filePath,
      sourceLanguage: entity.sourceLanguage,
      targetLanguage: entity.targetLanguage,
      pages: entity.pages
          .map((page) => DocumentPageModel.fromEntity(page))
          .toList(),
      createdAt: entity.createdAt,
      exportPath: entity.exportPath,
    );
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      pages: (json['pages'] as List)
          .map((page) => DocumentPageModel.fromJson(page as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      exportPath: json['exportPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'pages': pages
          .map((page) => DocumentPageModel.fromEntity(page).toJson())
          .toList(),
      'createdAt': createdAt.toIso8601String(),
      'exportPath': exportPath,
    };
  }

  DocumentModel copyWith({
    String? id,
    String? fileName,
    String? filePath,
    String? sourceLanguage,
    String? targetLanguage,
    List<DocumentPageModel>? pages,
    DateTime? createdAt,
    String? exportPath,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      pages: pages ?? this.pages.map((p) => DocumentPageModel.fromEntity(p)).toList(),
      createdAt: createdAt ?? this.createdAt,
      exportPath: exportPath ?? this.exportPath,
    );
  }
}
