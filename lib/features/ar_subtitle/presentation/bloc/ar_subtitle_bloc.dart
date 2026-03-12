import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/debounce_throttle.dart';
import '../../domain/usecases/start_camera.dart';
import '../../domain/usecases/detect_text_from_camera.dart';
import '../../domain/usecases/translate_detected_text.dart';
import '../../domain/usecases/scan_document.dart';
import '../../domain/usecases/speak_translation.dart';
import '../../domain/repositories/ar_subtitle_repository.dart';
import '../../../../core/usecases/usecase.dart';
import 'ar_subtitle_event.dart';
import 'ar_subtitle_state.dart';

/// BLoC for AR Subtitle feature
///
/// Manages camera, OCR, translation, and TTS functionality
/// with performance optimization through throttling.
class ARSubtitleBloc extends Bloc<ARSubtitleEvent, ARSubtitleState> {
  final StartCamera _startCamera;
  final DetectTextFromCamera _detectTextFromCamera;
  final TranslateDetectedText _translateDetectedText;
  final ScanDocumentPage _scanDocumentPage;
  final CreateDocumentScan _createDocumentScan;
  final AddPageToDocument _addPageToDocument;
  final SpeakTranslation _speakTranslation;
  final StopSpeaking _stopSpeaking;
  final ARSubtitleRepository _repository;
  final ImagePicker _imagePicker;

  // Throttle for camera frame processing (1 frame per 500ms)
  final Throttle<CameraImage> _frameThrottle;

  ARSubtitleBloc({
    required StartCamera startCamera,
    required DetectTextFromCamera detectTextFromCamera,
    required TranslateDetectedText translateDetectedText,
    required ScanDocumentPage scanDocumentPage,
    required CreateDocumentScan createDocumentScan,
    required AddPageToDocument addPageToDocument,
    required SpeakTranslation speakTranslation,
    required StopSpeaking stopSpeaking,
    required ARSubtitleRepository repository,
    required ImagePicker imagePicker,
  })  : _startCamera = startCamera,
        _detectTextFromCamera = detectTextFromCamera,
        _translateDetectedText = translateDetectedText,
        _scanDocumentPage = scanDocumentPage,
        _createDocumentScan = createDocumentScan,
        _addPageToDocument = addPageToDocument,
        _speakTranslation = speakTranslation,
        _stopSpeaking = stopSpeaking,
        _repository = repository,
        _imagePicker = imagePicker,
        _frameThrottle = Throttle<CameraImage>(
          delay: const Duration(milliseconds: 500),
          callback: (image) {
            // This will be handled by the event
          },
        ),
        super(const ARSubtitleState()) {
    on<InitializeCameraEvent>(_onInitializeCamera);
    on<SwitchCameraEvent>(_onSwitchCamera);
    on<ToggleFlashEvent>(_onToggleFlash);
    on<StartRealtimeDetectionEvent>(_onStartRealtimeDetection);
    on<StopRealtimeDetectionEvent>(_onStopRealtimeDetection);
    on<ProcessCameraFrameEvent>(_onProcessCameraFrame);
    on<CaptureImageEvent>(_onCaptureImage);
    on<PickFromGalleryEvent>(_onPickFromGallery);
    on<ChangeSourceLanguageEvent>(_onChangeSourceLanguage);
    on<ChangeTargetLanguageEvent>(_onChangeTargetLanguage);
    on<SpeakTranslationEvent>(_onSpeakTranslation);
    on<StopSpeakingEvent>(_onStopSpeaking);
    on<ChangeModeEvent>(_onChangeMode);
    on<CreateDocumentScanEvent>(_onCreateDocumentScan);
    on<AddPageToDocumentEvent>(_onAddPageToDocument);
    on<DisposeEvent>(_onDispose);
  }

  Future<void> _onInitializeCamera(
    InitializeCameraEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    try {
      // Get available cameras
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        emit(state.copyWith(
          cameraError: 'No camera found on this device',
        ));
        return;
      }

      // Start camera
      final result = await _startCamera(event.cameraDescription);

      result.fold(
        (failure) => emit(state.copyWith(
          cameraError: failure.message,
        )),
        (controller) => emit(state.copyWith(
          cameraController: controller,
          availableCameras: cameras,
          isCameraInitialized: true,
          cameraError: null,
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        cameraError: 'Camera initialization failed: $e',
      ));
    }
  }

  Future<void> _onSwitchCamera(
    SwitchCameraEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    if (state.availableCameras == null ||
        state.availableCameras!.length < 2) {
      return;
    }

    final nextIndex = (state.currentCameraIndex + 1) %
        state.availableCameras!.length;
    final nextCamera = state.availableCameras![nextIndex];

    // Stop current camera
    await _repository.stopCamera();

    // Start new camera
    final result = await _startCamera(nextCamera);

    result.fold(
      (failure) => emit(state.copyWith(
        cameraError: failure.message,
      )),
      (controller) => emit(state.copyWith(
        cameraController: controller,
        currentCameraIndex: nextIndex,
        isCameraInitialized: true,
        cameraError: null,
      )),
    );
  }

  Future<void> _onToggleFlash(
    ToggleFlashEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    if (state.cameraController == null) return;

    try {
      final newFlashState = !state.isFlashOn;
      await state.cameraController!.setFlashMode(
        newFlashState ? FlashMode.torch : FlashMode.off,
      );
      emit(state.copyWith(isFlashOn: newFlashState));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to toggle flash: $e',
      ));
    }
  }

  Future<void> _onStartRealtimeDetection(
    StartRealtimeDetectionEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    emit(state.copyWith(isRealtimeDetectionActive: true));
  }

  Future<void> _onStopRealtimeDetection(
    StopRealtimeDetectionEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    emit(state.copyWith(isRealtimeDetectionActive: false));
  }

  Future<void> _onProcessCameraFrame(
    ProcessCameraFrameEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    // Skip if not in realtime mode or already processing
    if (!state.isRealtimeDetectionActive || state.isProcessing) {
      return;
    }

    emit(state.copyWith(isProcessing: true));

    try {
      // Detect text from camera frame
      final detectResult = await _detectTextFromCamera(
        DetectTextFromCameraParams(cameraImage: event.cameraImage),
      );

      await detectResult.fold(
        (failure) async {
          emit(state.copyWith(
            isProcessing: false,
            errorMessage: failure.message,
          ));
        },
        (detectedText) async {
          if (!detectedText.hasText) {
            emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
            ));
            return;
          }

          // Translate detected text
          final translateResult = await _translateDetectedText(
            TranslateDetectedTextParams(
              detectedText: detectedText,
              targetLanguage: state.targetLanguage,
            ),
          );

          translateResult.fold(
            (failure) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              errorMessage: failure.message,
            )),
            (translations) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              translations: translations,
            )),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'Frame processing failed: $e',
      ));
    }
  }

  Future<void> _onCaptureImage(
    CaptureImageEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    if (state.cameraController == null || !state.isCameraInitialized) {
      return;
    }

    emit(state.copyWith(isProcessing: true));

    try {
      final image = await state.cameraController!.takePicture();

      // Detect text from image
      final detectResult = await _repository.detectTextFromImage(image.path);

      await detectResult.fold(
        (failure) async {
          emit(state.copyWith(
            isProcessing: false,
            errorMessage: failure.message,
          ));
        },
        (detectedText) async {
          if (!detectedText.hasText) {
            emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              errorMessage: 'No text detected in image',
            ));
            return;
          }

          // Translate detected text
          final translateResult = await _translateDetectedText(
            TranslateDetectedTextParams(
              detectedText: detectedText,
              targetLanguage: state.targetLanguage,
            ),
          );

          translateResult.fold(
            (failure) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              errorMessage: failure.message,
            )),
            (translations) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              translations: translations,
            )),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'Capture failed: $e',
      ));
    }
  }

  Future<void> _onPickFromGallery(
    PickFromGalleryEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      emit(state.copyWith(isProcessing: true));

      // Process the picked image
      final detectResult = await _repository.detectTextFromImage(image.path);

      await detectResult.fold(
        (failure) async {
          emit(state.copyWith(
            isProcessing: false,
            errorMessage: failure.message,
          ));
        },
        (detectedText) async {
          if (!detectedText.hasText) {
            emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              errorMessage: 'No text detected in image',
            ));
            return;
          }

          // Translate detected text
          final translateResult = await _translateDetectedText(
            TranslateDetectedTextParams(
              detectedText: detectedText,
              targetLanguage: state.targetLanguage,
            ),
          );

          translateResult.fold(
            (failure) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              errorMessage: failure.message,
            )),
            (translations) => emit(state.copyWith(
              isProcessing: false,
              detectedText: detectedText,
              translations: translations,
            )),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'Gallery pick failed: $e',
      ));
    }
  }

  void _onChangeSourceLanguage(
    ChangeSourceLanguageEvent event,
    Emitter<ARSubtitleState> emit,
  ) {
    emit(state.copyWith(sourceLanguage: event.languageCode));
  }

  void _onChangeTargetLanguage(
    ChangeTargetLanguageEvent event,
    Emitter<ARSubtitleState> emit,
  ) {
    emit(state.copyWith(targetLanguage: event.languageCode));
  }

  Future<void> _onSpeakTranslation(
    SpeakTranslationEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    final result = await _speakTranslation(
      SpeakTranslationParams(
        text: event.text,
        languageCode: event.languageCode,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(isSpeaking: true)),
    );
  }

  Future<void> _onStopSpeaking(
    StopSpeakingEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    await _stopSpeaking(NoParams());
    emit(state.copyWith(isSpeaking: false));
  }

  void _onChangeMode(
    ChangeModeEvent event,
    Emitter<ARSubtitleState> emit,
  ) {
    emit(state.copyWith(
      currentMode: event.mode,
      // Clear translations when changing mode
      translations: [],
      detectedText: null,
    ));
  }

  Future<void> _onCreateDocumentScan(
    CreateDocumentScanEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    final result = await _createDocumentScan(
      CreateDocumentScanParams(
        title: event.title,
        sourceLanguage: event.sourceLanguage,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (document) => emit(state.copyWith(
        currentDocument: document,
        scannedPageCount: 0,
      )),
    );
  }

  Future<void> _onAddPageToDocument(
    AddPageToDocumentEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    if (state.currentDocument == null) {
      emit(state.copyWith(
        errorMessage: 'No active document scan',
      ));
      return;
    }

    emit(state.copyWith(isProcessing: true));

    // Scan the page
    final scanResult = await _scanDocumentPage(
      ScanDocumentPageParams(
        imagePath: event.imagePath,
        pageNumber: state.scannedPageCount + 1,
      ),
    );

    await scanResult.fold(
      (failure) async {
        emit(state.copyWith(
          isProcessing: false,
          errorMessage: failure.message,
        ));
      },
      (page) async {
        // Add page to document
        final addResult = await _addPageToDocument(
          AddPageToDocumentParams(
            documentId: state.currentDocument!.id,
            page: page,
          ),
        );

        addResult.fold(
          (failure) => emit(state.copyWith(
            isProcessing: false,
            errorMessage: failure.message,
          )),
          (updatedDocument) => emit(state.copyWith(
            isProcessing: false,
            currentDocument: updatedDocument,
            scannedPageCount: updatedDocument.pageCount,
          )),
        );
      },
    );
  }

  Future<void> _onDispose(
    DisposeEvent event,
    Emitter<ARSubtitleState> emit,
  ) async {
    _frameThrottle.dispose();
    await _repository.stopCamera();
    await _repository.stopSpeaking();
  }

  @override
  Future<void> close() {
    _frameThrottle.dispose();
    return super.close();
  }
}
