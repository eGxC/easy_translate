# AR Subtitle Feature - Clean Architecture Implementation

## Overview

This document describes the complete clean architecture implementation for the AR Subtitle (Camera Translation) feature in the Easy Translate app. This is the most complex feature combining camera control, OCR text detection, real-time translation, and text-to-speech capabilities.

## Architecture Layers

### 1. Domain Layer (`lib/features/ar_subtitle/domain/`)

The domain layer contains the business logic and is independent of any framework or external dependencies.

#### Entities

**`entities/detected_text_entity.dart`**
- `TextBoundingBox`: Represents bounding box coordinates for detected text
- `DetectedTextLine`: Single line of text with position and confidence
- `DetectedTextEntity`: Complete OCR result with multiple text lines

**`entities/ar_translation_entity.dart`**
- `OverlayPosition`: Position coordinates for AR overlay
- `ARTranslationEntity`: Translated text with overlay positioning for AR display

**`entities/document_scan_entity.dart`**
- `ScanStatus`: Enum for document scan states
- `DocumentPageEntity`: Single scanned document page
- `DocumentScanEntity`: Complete document with multiple pages

#### Repository Interface

**`repositories/ar_subtitle_repository.dart`**

Defines the contract for all AR subtitle operations:
- Camera operations (start, stop)
- Text detection (from camera frame or image file)
- Translation (detected text or single text)
- Document scanning (create, add pages, retrieve)
- TTS (speak, stop)

#### Use Cases

**`usecases/start_camera.dart`**
- Initialize and start camera with specified camera description

**`usecases/detect_text_from_camera.dart`**
- Detect text from camera frame in real-time

**`usecases/translate_detected_text.dart`**
- Translate all detected text lines with AR overlay positions

**`usecases/scan_document.dart`**
- `ScanDocumentPage`: Scan single document page
- `CreateDocumentScan`: Create new document scan session
- `AddPageToDocument`: Add page to existing document

**`usecases/speak_translation.dart`**
- `SpeakTranslation`: Speak translated text using TTS
- `StopSpeaking`: Stop TTS playback

### 2. Data Layer (`lib/features/ar_subtitle/data/`)

The data layer handles data operations and implements the repository interface.

#### Models

**`models/detected_text_model.dart`**
- `TextBoundingBoxModel`: Model with JSON serialization
- `DetectedTextLineModel`: Model with JSON serialization
- `DetectedTextModel`: Model with JSON serialization

**`models/ar_translation_model.dart`**
- `OverlayPositionModel`: Model with JSON serialization
- `ARTranslationModel`: Model with JSON serialization

**`models/document_scan_model.dart`**
- `DocumentPageModel`: Model with JSON serialization
- `DocumentScanModel`: Model with JSON serialization

#### Data Source

**`datasources/ar_subtitle_datasource.dart`**

Integrates multiple services:
- **MLKitOcrService**: Text recognition from images
- **TtsService**: Text-to-speech functionality
- **TranslationServiceProvider**: Translation with multiple backends
- **Camera**: Camera control and frame capture

Key responsibilities:
- Convert camera images to ML Kit format
- Process OCR results into domain entities
- Coordinate translation of detected text lines
- Manage TTS playback

#### Repository Implementation

**`repositories/ar_subtitle_repository_impl.dart`**

Implements `ARSubtitleRepository` interface:
- Delegates operations to data source
- Handles error mapping to Failure types
- Manages in-memory document scan storage
- Returns `Either<Failure, Success>` for all operations

### 3. Presentation Layer (`lib/features/ar_subtitle/presentation/`)

The presentation layer handles UI and user interactions using BLoC pattern.

#### BLoC (Business Logic Component)

**`bloc/ar_subtitle_event.dart`**

Events:
- `InitializeCameraEvent`: Initialize camera
- `SwitchCameraEvent`: Switch between front/back camera
- `ToggleFlashEvent`: Toggle camera flash
- `StartRealtimeDetectionEvent`: Start continuous OCR
- `StopRealtimeDetectionEvent`: Stop continuous OCR
- `ProcessCameraFrameEvent`: Process single camera frame
- `CaptureImageEvent`: Capture and process image
- `PickFromGalleryEvent`: Pick image from gallery
- `ChangeSourceLanguageEvent`: Change source language
- `ChangeTargetLanguageEvent`: Change target language
- `SpeakTranslationEvent`: Speak translation via TTS
- `StopSpeakingEvent`: Stop TTS
- `ChangeModeEvent`: Change mode (Live Subtitle, Document, etc.)
- `CreateDocumentScanEvent`: Create new document scan
- `AddPageToDocumentEvent`: Add page to document
- `DisposeEvent`: Clean up resources

**`bloc/ar_subtitle_state.dart`**

State properties:
- Camera state (controller, initialization, flash)
- Detection state (processing, realtime active, detected text, translations)
- Language settings (source, target)
- UI state (current mode, speaking status)
- Document scan state (current document, page count)
- Error state

**`bloc/ar_subtitle_bloc.dart`**

Features:
- **Camera management**: Initialize, switch, toggle flash
- **Real-time detection**: Throttled frame processing (1 frame/500ms)
- **Translation pipeline**: OCR → Translation → AR overlay
- **Document scanning**: Multi-page document capture
- **TTS integration**: Speak translations
- **Performance optimization**: Throttling to prevent overwhelming the system

#### Widgets

**`widgets/camera_preview_widget.dart`**
- Displays camera preview with proper aspect ratio
- Handles orientation and scaling
- Shows loading indicator during initialization

**`widgets/text_overlay_widget.dart`**
- `TextOverlayWidget`: Overlays translated text bubbles on camera
- `LiveSubtitleOverlay`: Fixed-position overlay for live subtitle mode
- Features blur effects, confidence indicators, and styling

### 4. Dependency Injection (`lib/features/ar_subtitle/di/`)

**`ar_subtitle_injection.dart`**

Injectable module registering:
- Data source implementation
- Repository implementation
- All use cases
- BLoC
- ImagePicker utility

## Integration Points

### Core Services Used

1. **MLKitOcrService** (`lib/core/services/mlkit_ocr_service.dart`)
   - Text recognition from camera frames and images
   - Supports multiple scripts and languages

2. **TtsService** (`lib/core/services/tts_service.dart`)
   - Text-to-speech for translations
   - Language-specific voice synthesis

3. **TranslationServiceProvider** (`lib/core/services/translation_service_provider.dart`)
   - Abstraction over multiple translation backends
   - Fallback mechanism for reliability

4. **Camera Package** (camera: ^0.10.x)
   - Camera control and frame capture
   - Real-time image streaming

### Error Handling

Custom failure types in `lib/core/errors/failures.dart`:
- `CameraFailure`: Camera initialization/control errors
- `OCRFailure`: Text recognition errors
- `TranslationFailure`: Translation API errors
- `TTSFailure`: Text-to-speech errors
- `CacheFailure`: Local storage errors

## Performance Optimizations

1. **Frame Throttling**
   - Process 1 camera frame every 500ms
   - Prevents overwhelming OCR and translation services
   - Uses `Throttle` utility from `lib/core/utils/debounce_throttle.dart`

2. **Async Processing**
   - All heavy operations (OCR, translation) are async
   - Non-blocking UI updates via BLoC state emissions

3. **Resource Management**
   - Proper camera disposal on widget/bloc disposal
   - TTS cleanup on navigation away
   - OCR service lifecycle management

## Usage Example

### Integrating in Page

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';

class ARSubtitlePageWithBloc extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ARSubtitleBloc>()
        ..add(InitializeCameraEvent(cameras[0])),
      child: ARSubtitlePageContent(),
    );
  }
}

class ARSubtitlePageContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ARSubtitleBloc, ARSubtitleState>(
      builder: (context, state) {
        return Scaffold(
          body: Stack(
            children: [
              // Camera preview
              if (state.cameraController != null)
                CameraPreviewWidget(
                  cameraController: state.cameraController!,
                  isCameraInitialized: state.isCameraInitialized,
                ),

              // Translation overlays
              if (state.currentMode == 'Live Subtitle')
                LiveSubtitleOverlay(
                  detectedText: state.detectedText?.fullText,
                  translatedText: state.translations.firstOrNull?.translatedText,
                  isTranslating: state.isProcessing,
                ),

              // AR overlays for other modes
              TextOverlayWidget(
                translations: state.translations,
                onTap: () {
                  // Speak translation
                  final translation = state.translations.first;
                  context.read<ARSubtitleBloc>().add(
                    SpeakTranslationEvent(
                      text: translation.translatedText,
                      languageCode: translation.targetLanguage,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
```

## Testing Considerations

### Unit Tests

1. **Use Cases**: Test each use case independently
2. **Repository**: Mock data source, test error handling
3. **BLoC**: Test event → state transitions

### Integration Tests

1. **Camera Integration**: Test camera initialization and switching
2. **OCR Pipeline**: Test image → detected text flow
3. **Translation Flow**: Test detected text → translation
4. **Full Pipeline**: Camera → OCR → Translation → Display

### Widget Tests

1. **Camera Preview**: Test loading and display states
2. **Overlays**: Test translation bubble positioning and styling
3. **BLoC Integration**: Test state-driven UI updates

## Future Enhancements

1. **Offline OCR**: Add local ML Kit models for offline detection
2. **Document Storage**: Replace in-memory storage with SQLite
3. **Translation Cache**: Cache translations to reduce API calls
4. **AR Enhancements**:
   - Better text positioning tracking
   - 3D overlay effects
   - Multi-text box handling
5. **Performance**:
   - Optimize image preprocessing
   - Implement adaptive throttling
   - Add frame skipping based on device performance

## Dependencies

Required packages (already in pubspec.yaml):
- `camera`: Camera control
- `google_mlkit_text_recognition`: OCR
- `flutter_tts`: Text-to-speech
- `image_picker`: Gallery image selection
- `uuid`: Unique ID generation
- `dartz`: Functional programming (Either)
- `equatable`: Value equality
- `flutter_bloc`: State management
- `get_it`: Dependency injection
- `injectable`: Code generation for DI

## Setup Instructions

1. **Run code generation for dependency injection:**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. **Initialize services in main.dart:**
   ```dart
   await configureDependencies();
   await getIt<MLKitOcrService>().initialize();
   ```

3. **Request camera permissions** (already configured in existing code)

4. **Use BLoC provider** when navigating to AR Subtitle page

## File Structure

```
lib/features/ar_subtitle/
├── domain/
│   ├── entities/
│   │   ├── detected_text_entity.dart
│   │   ├── ar_translation_entity.dart
│   │   └── document_scan_entity.dart
│   ├── repositories/
│   │   └── ar_subtitle_repository.dart
│   └── usecases/
│       ├── start_camera.dart
│       ├── detect_text_from_camera.dart
│       ├── translate_detected_text.dart
│       ├── scan_document.dart
│       └── speak_translation.dart
├── data/
│   ├── datasources/
│   │   └── ar_subtitle_datasource.dart
│   ├── models/
│   │   ├── detected_text_model.dart
│   │   ├── ar_translation_model.dart
│   │   └── document_scan_model.dart
│   └── repositories/
│       └── ar_subtitle_repository_impl.dart
├── presentation/
│   ├── bloc/
│   │   ├── ar_subtitle_bloc.dart
│   │   ├── ar_subtitle_event.dart
│   │   └── ar_subtitle_state.dart
│   ├── pages/
│   │   └── ar_subtitle_page.dart (to be updated)
│   └── widgets/
│       ├── ar_language_switcher_pill.dart (existing)
│       ├── camera_preview_widget.dart
│       └── text_overlay_widget.dart
└── di/
    └── ar_subtitle_injection.dart
```

## Conclusion

This implementation follows clean architecture principles with clear separation of concerns:
- **Domain layer** is pure business logic
- **Data layer** handles external dependencies
- **Presentation layer** manages UI and user interactions

The architecture is:
- **Testable**: Each layer can be tested independently
- **Maintainable**: Clear boundaries between layers
- **Scalable**: Easy to add new features or change implementations
- **Flexible**: Can swap implementations (e.g., different OCR providers) without affecting other layers
