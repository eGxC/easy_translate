import 'package:equatable/equatable.dart';
import 'detected_text_entity.dart';

/// Scan status for document scanning
enum ScanStatus {
  idle,
  scanning,
  processing,
  completed,
  failed,
}

/// Represents a scanned document page
class DocumentPageEntity extends Equatable {
  final String id;
  final String imagePath;
  final DetectedTextEntity detectedText;
  final int pageNumber;
  final DateTime timestamp;

  const DocumentPageEntity({
    required this.id,
    required this.imagePath,
    required this.detectedText,
    required this.pageNumber,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        id,
        imagePath,
        detectedText,
        pageNumber,
        timestamp,
      ];
}

/// Represents a complete document scan with multiple pages
class DocumentScanEntity extends Equatable {
  final String id;
  final String title;
  final List<DocumentPageEntity> pages;
  final String sourceLanguage;
  final String? targetLanguage;
  final ScanStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? errorMessage;

  const DocumentScanEntity({
    required this.id,
    required this.title,
    required this.pages,
    required this.sourceLanguage,
    this.targetLanguage,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.errorMessage,
  });

  int get pageCount => pages.length;

  bool get hasPages => pages.isNotEmpty;

  bool get isComplete => status == ScanStatus.completed;

  bool get isFailed => status == ScanStatus.failed;

  String get fullText => pages
      .map((page) => page.detectedText.fullText)
      .join('\n\n');

  DocumentScanEntity copyWith({
    String? id,
    String? title,
    List<DocumentPageEntity>? pages,
    String? sourceLanguage,
    String? targetLanguage,
    ScanStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? errorMessage,
  }) {
    return DocumentScanEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      pages: pages ?? this.pages,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        pages,
        sourceLanguage,
        targetLanguage,
        status,
        createdAt,
        completedAt,
        errorMessage,
      ];

  @override
  bool get stringify => true;
}
