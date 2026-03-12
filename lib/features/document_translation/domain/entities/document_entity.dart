import 'package:equatable/equatable.dart';
import 'document_page_entity.dart';

/// Represents a document for translation
class DocumentEntity extends Equatable {
  final String id;
  final String fileName;
  final String filePath;
  final String sourceLanguage;
  final String targetLanguage;
  final List<DocumentPageEntity> pages;
  final DateTime createdAt;
  final String? exportPath;

  const DocumentEntity({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.pages,
    required this.createdAt,
    this.exportPath,
  });

  /// Calculate translation progress as a percentage
  int get progress {
    if (pages.isEmpty) return 0;
    final translatedCount = pages.where((p) => p.translatedText != null).length;
    return ((translatedCount / pages.length) * 100).round();
  }

  /// Check if all pages are translated
  bool get isFullyTranslated {
    return pages.isNotEmpty && pages.every((p) => p.translatedText != null);
  }

  /// Get total character count
  int get totalCharacters {
    return pages.fold(0, (sum, page) => sum + page.originalText.length);
  }

  DocumentEntity copyWith({
    String? id,
    String? fileName,
    String? filePath,
    String? sourceLanguage,
    String? targetLanguage,
    List<DocumentPageEntity>? pages,
    DateTime? createdAt,
    String? exportPath,
  }) {
    return DocumentEntity(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      pages: pages ?? this.pages,
      createdAt: createdAt ?? this.createdAt,
      exportPath: exportPath ?? this.exportPath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fileName,
        filePath,
        sourceLanguage,
        targetLanguage,
        pages,
        createdAt,
        exportPath,
      ];
}
