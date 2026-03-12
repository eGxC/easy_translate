import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/mlkit_ocr_service.dart';
import '../../../../core/services/translation_service_provider.dart';
import '../models/document_model.dart';
import '../models/document_page_model.dart';

/// Data source for document translation operations
@lazySingleton
class DocumentTranslationDataSource {
  final ImagePicker _imagePicker;
  final MLKitOcrService _ocrService;
  final TranslationServiceProvider _translationService;
  final Uuid _uuid;

  DocumentTranslationDataSource(
    this._imagePicker,
    this._ocrService,
    this._translationService,
    this._uuid,
  );

  /// Pick a document from device storage
  Future<DocumentModel> pickDocument({
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      // Allow user to pick either image or PDF
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result == null || result.files.isEmpty) {
        throw Exception('No file selected');
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        throw Exception('Invalid file path');
      }

      // Create document with basic info
      // For images, create a single page
      // For PDFs, we'll just treat it as a single page for MVP
      final pages = <DocumentPageModel>[];
      final fileName = file.name;

      // Generate unique ID
      final docId = _uuid.v4();

      return DocumentModel(
        id: docId,
        fileName: fileName,
        filePath: filePath,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        pages: pages,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to pick document: $e');
    }
  }

  /// Pick image using camera or gallery
  Future<String?> pickImage({bool useCamera = false}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: useCamera ? ImageSource.camera : ImageSource.gallery,
      );

      return image?.path;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  /// Extract text from an image using OCR
  Future<DocumentPageModel> extractTextFromImage(
    String imagePath,
    int pageNumber,
  ) async {
    try {
      if (!_ocrService.isInitialized) {
        await _ocrService.initialize();
      }

      final xFile = XFile(imagePath);
      final recognizedText = await _ocrService.recognizeFromFile(xFile);

      return DocumentPageModel(
        pageNumber: pageNumber,
        originalText: recognizedText.text,
        imagePath: imagePath,
        confidence: recognizedText.confidence,
      );
    } catch (e) {
      throw Exception('Failed to extract text: $e');
    }
  }

  /// Translate text using the translation service
  Future<String> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final result = await _translationService.translateWithFallback(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      return result.model.translatedText;
    } catch (e) {
      throw Exception('Failed to translate text: $e');
    }
  }

  /// Export document as text file
  Future<String> exportAsText(DocumentModel document) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${document.fileName}_translated_${DateTime.now().millisecondsSinceEpoch}.txt';
      final filePath = '${directory.path}/$fileName';

      final buffer = StringBuffer();
      buffer.writeln('Document: ${document.fileName}');
      buffer.writeln('Source Language: ${document.sourceLanguage}');
      buffer.writeln('Target Language: ${document.targetLanguage}');
      buffer.writeln('Translated: ${document.createdAt}');
      buffer.writeln('=' * 50);
      buffer.writeln();

      for (final page in document.pages) {
        buffer.writeln('--- Page ${page.pageNumber} ---');
        buffer.writeln();
        buffer.writeln('Original:');
        buffer.writeln(page.originalText);
        buffer.writeln();
        buffer.writeln('Translation:');
        buffer.writeln(page.translatedText ?? '[Not translated]');
        buffer.writeln();
        buffer.writeln('-' * 50);
        buffer.writeln();
      }

      final file = File(filePath);
      await file.writeAsString(buffer.toString());

      return filePath;
    } catch (e) {
      throw Exception('Failed to export as text: $e');
    }
  }

  /// Export document as PDF (Basic implementation for MVP)
  /// For a full implementation, use packages like pdf or printing
  Future<String> exportAsPdf(DocumentModel document) async {
    try {
      // For MVP, we'll just export as text
      // In production, use pdf package to create proper PDF
      final textPath = await exportAsText(document);

      // Rename to .pdf extension for now (still text content)
      final pdfPath = textPath.replaceAll('.txt', '.pdf');
      final textFile = File(textPath);
      await textFile.rename(pdfPath);

      return pdfPath;
    } catch (e) {
      throw Exception('Failed to export as PDF: $e');
    }
  }

  /// Get supported file types
  List<String> getSupportedFileTypes() {
    return ['pdf', 'jpg', 'jpeg', 'png'];
  }

  /// Check if file is an image
  bool isImageFile(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png'].contains(extension);
  }

  /// Check if file is a PDF
  bool isPdfFile(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    return extension == 'pdf';
  }
}
