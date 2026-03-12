import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/ar_translation_entity.dart';
import '../../domain/entities/detected_text_entity.dart';
import '../../domain/entities/document_scan_entity.dart';

/// AR Subtitle state
class ARSubtitleState extends Equatable {
  // Camera state
  final CameraController? cameraController;
  final List<CameraDescription>? availableCameras;
  final int currentCameraIndex;
  final bool isCameraInitialized;
  final bool isFlashOn;
  final String? cameraError;

  // Detection state
  final bool isProcessing;
  final bool isRealtimeDetectionActive;
  final DetectedTextEntity? detectedText;
  final List<ARTranslationEntity> translations;

  // Language settings
  final String sourceLanguage;
  final String targetLanguage;

  // UI state
  final String currentMode; // 'Live Subtitle', 'Document', 'Text', 'Object'
  final bool isSpeaking;

  // Document scan state
  final DocumentScanEntity? currentDocument;
  final int scannedPageCount;

  // Error state
  final String? errorMessage;

  const ARSubtitleState({
    this.cameraController,
    this.availableCameras,
    this.currentCameraIndex = 0,
    this.isCameraInitialized = false,
    this.isFlashOn = false,
    this.cameraError,
    this.isProcessing = false,
    this.isRealtimeDetectionActive = false,
    this.detectedText,
    this.translations = const [],
    this.sourceLanguage = 'auto',
    this.targetLanguage = 'vi',
    this.currentMode = 'Live Subtitle',
    this.isSpeaking = false,
    this.currentDocument,
    this.scannedPageCount = 0,
    this.errorMessage,
  });

  ARSubtitleState copyWith({
    CameraController? cameraController,
    List<CameraDescription>? availableCameras,
    int? currentCameraIndex,
    bool? isCameraInitialized,
    bool? isFlashOn,
    String? cameraError,
    bool? isProcessing,
    bool? isRealtimeDetectionActive,
    DetectedTextEntity? detectedText,
    List<ARTranslationEntity>? translations,
    String? sourceLanguage,
    String? targetLanguage,
    String? currentMode,
    bool? isSpeaking,
    DocumentScanEntity? currentDocument,
    int? scannedPageCount,
    String? errorMessage,
  }) {
    return ARSubtitleState(
      cameraController: cameraController ?? this.cameraController,
      availableCameras: availableCameras ?? this.availableCameras,
      currentCameraIndex: currentCameraIndex ?? this.currentCameraIndex,
      isCameraInitialized: isCameraInitialized ?? this.isCameraInitialized,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      cameraError: cameraError,
      isProcessing: isProcessing ?? this.isProcessing,
      isRealtimeDetectionActive:
          isRealtimeDetectionActive ?? this.isRealtimeDetectionActive,
      detectedText: detectedText ?? this.detectedText,
      translations: translations ?? this.translations,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      currentMode: currentMode ?? this.currentMode,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      currentDocument: currentDocument ?? this.currentDocument,
      scannedPageCount: scannedPageCount ?? this.scannedPageCount,
      errorMessage: errorMessage,
    );
  }

  /// Clear error message
  ARSubtitleState clearError() {
    return copyWith(errorMessage: null);
  }

  /// Clear translations
  ARSubtitleState clearTranslations() {
    return copyWith(
      translations: [],
      detectedText: null,
    );
  }

  @override
  List<Object?> get props => [
        cameraController,
        availableCameras,
        currentCameraIndex,
        isCameraInitialized,
        isFlashOn,
        cameraError,
        isProcessing,
        isRealtimeDetectionActive,
        detectedText,
        translations,
        sourceLanguage,
        targetLanguage,
        currentMode,
        isSpeaking,
        currentDocument,
        scannedPageCount,
        errorMessage,
      ];
}
