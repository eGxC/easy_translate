import 'package:equatable/equatable.dart';

/// Represents a single page in a document
class DocumentPageEntity extends Equatable {
  final int pageNumber;
  final String originalText;
  final String? translatedText;
  final String? imagePath;
  final double? confidence;
  final bool isTranslating;
  final String? error;

  const DocumentPageEntity({
    required this.pageNumber,
    required this.originalText,
    this.translatedText,
    this.imagePath,
    this.confidence,
    this.isTranslating = false,
    this.error,
  });

  DocumentPageEntity copyWith({
    int? pageNumber,
    String? originalText,
    String? translatedText,
    String? imagePath,
    double? confidence,
    bool? isTranslating,
    String? error,
  }) {
    return DocumentPageEntity(
      pageNumber: pageNumber ?? this.pageNumber,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      imagePath: imagePath ?? this.imagePath,
      confidence: confidence ?? this.confidence,
      isTranslating: isTranslating ?? this.isTranslating,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        pageNumber,
        originalText,
        translatedText,
        imagePath,
        confidence,
        isTranslating,
        error,
      ];
}
