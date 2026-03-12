import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';

/// Base class for AR Subtitle events
abstract class ARSubtitleEvent extends Equatable {
  const ARSubtitleEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize camera
class InitializeCameraEvent extends ARSubtitleEvent {
  final CameraDescription cameraDescription;

  const InitializeCameraEvent(this.cameraDescription);

  @override
  List<Object?> get props => [cameraDescription];
}

/// Switch camera (front/back)
class SwitchCameraEvent extends ARSubtitleEvent {
  const SwitchCameraEvent();
}

/// Toggle flash
class ToggleFlashEvent extends ARSubtitleEvent {
  const ToggleFlashEvent();
}

/// Start real-time text detection from camera stream
class StartRealtimeDetectionEvent extends ARSubtitleEvent {
  const StartRealtimeDetectionEvent();
}

/// Stop real-time text detection
class StopRealtimeDetectionEvent extends ARSubtitleEvent {
  const StopRealtimeDetectionEvent();
}

/// Process camera frame for text detection
class ProcessCameraFrameEvent extends ARSubtitleEvent {
  final CameraImage cameraImage;

  const ProcessCameraFrameEvent(this.cameraImage);

  @override
  List<Object?> get props => [cameraImage];
}

/// Capture and process single image
class CaptureImageEvent extends ARSubtitleEvent {
  const CaptureImageEvent();
}

/// Pick image from gallery
class PickFromGalleryEvent extends ARSubtitleEvent {
  const PickFromGalleryEvent();
}

/// Change source language
class ChangeSourceLanguageEvent extends ARSubtitleEvent {
  final String languageCode;

  const ChangeSourceLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Change target language
class ChangeTargetLanguageEvent extends ARSubtitleEvent {
  final String languageCode;

  const ChangeTargetLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Speak translation
class SpeakTranslationEvent extends ARSubtitleEvent {
  final String text;
  final String languageCode;

  const SpeakTranslationEvent({
    required this.text,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [text, languageCode];
}

/// Stop speaking
class StopSpeakingEvent extends ARSubtitleEvent {
  const StopSpeakingEvent();
}

/// Change mode (Live Subtitle, Document, Text, Object)
class ChangeModeEvent extends ARSubtitleEvent {
  final String mode;

  const ChangeModeEvent(this.mode);

  @override
  List<Object?> get props => [mode];
}

/// Create new document scan
class CreateDocumentScanEvent extends ARSubtitleEvent {
  final String title;
  final String sourceLanguage;

  const CreateDocumentScanEvent({
    required this.title,
    required this.sourceLanguage,
  });

  @override
  List<Object?> get props => [title, sourceLanguage];
}

/// Add page to document scan
class AddPageToDocumentEvent extends ARSubtitleEvent {
  final String imagePath;

  const AddPageToDocumentEvent(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}

/// Translate document
class TranslateDocumentEvent extends ARSubtitleEvent {
  final String documentId;
  final String targetLanguage;

  const TranslateDocumentEvent({
    required this.documentId,
    required this.targetLanguage,
  });

  @override
  List<Object?> get props => [documentId, targetLanguage];
}

/// Dispose resources
class DisposeEvent extends ARSubtitleEvent {
  const DisposeEvent();
}
