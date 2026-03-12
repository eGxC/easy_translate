import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/mlkit_ocr_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/translation_service_provider.dart';
import '../data/datasources/ar_subtitle_datasource.dart';
import '../data/repositories/ar_subtitle_repository_impl.dart';
import '../domain/repositories/ar_subtitle_repository.dart';
import '../domain/usecases/start_camera.dart';
import '../domain/usecases/detect_text_from_camera.dart';
import '../domain/usecases/translate_detected_text.dart';
import '../domain/usecases/scan_document.dart';
import '../domain/usecases/speak_translation.dart';
import '../presentation/bloc/ar_subtitle_bloc.dart';

final getIt = GetIt.instance;

/// AR Subtitle Module for Dependency Injection
///
/// Registers all AR subtitle-related services including:
/// - Data sources (camera, OCR, translation integration)
/// - Repository implementation
/// - Use cases
/// - BLoC
@module
abstract class ARSubtitleInjectionModule {
  /// AR Subtitle Data Source
  @lazySingleton
  ARSubtitleDataSource arSubtitleDataSource(
    MLKitOcrService ocrService,
    TtsService ttsService,
    TranslationServiceProvider translationServiceProvider,
    Uuid uuid,
  ) {
    return ARSubtitleDataSourceImpl(
      ocrService: ocrService,
      ttsService: ttsService,
      translationServiceProvider: translationServiceProvider,
      uuid: uuid,
    );
  }

  /// AR Subtitle Repository
  @lazySingleton
  ARSubtitleRepository arSubtitleRepository(
    ARSubtitleDataSource dataSource,
    Uuid uuid,
  ) {
    return ARSubtitleRepositoryImpl(
      dataSource: dataSource,
      uuid: uuid,
    );
  }

  /// Image Picker
  @lazySingleton
  ImagePicker imagePicker() => ImagePicker();

  // Use Cases

  @lazySingleton
  StartCamera startCamera(ARSubtitleRepository repository) {
    return StartCamera(repository);
  }

  @lazySingleton
  DetectTextFromCamera detectTextFromCamera(ARSubtitleRepository repository) {
    return DetectTextFromCamera(repository);
  }

  @lazySingleton
  TranslateDetectedText translateDetectedText(ARSubtitleRepository repository) {
    return TranslateDetectedText(repository);
  }

  @lazySingleton
  ScanDocumentPage scanDocumentPage(ARSubtitleRepository repository) {
    return ScanDocumentPage(repository);
  }

  @lazySingleton
  CreateDocumentScan createDocumentScan(ARSubtitleRepository repository) {
    return CreateDocumentScan(repository);
  }

  @lazySingleton
  AddPageToDocument addPageToDocument(ARSubtitleRepository repository) {
    return AddPageToDocument(repository);
  }

  @lazySingleton
  SpeakTranslation speakTranslation(ARSubtitleRepository repository) {
    return SpeakTranslation(repository);
  }

  @lazySingleton
  StopSpeaking stopSpeaking(ARSubtitleRepository repository) {
    return StopSpeaking(repository);
  }

  // BLoC

  @injectable
  ARSubtitleBloc arSubtitleBloc(
    StartCamera startCamera,
    DetectTextFromCamera detectTextFromCamera,
    TranslateDetectedText translateDetectedText,
    ScanDocumentPage scanDocumentPage,
    CreateDocumentScan createDocumentScan,
    AddPageToDocument addPageToDocument,
    SpeakTranslation speakTranslation,
    StopSpeaking stopSpeaking,
    ARSubtitleRepository repository,
    ImagePicker imagePicker,
  ) {
    return ARSubtitleBloc(
      startCamera: startCamera,
      detectTextFromCamera: detectTextFromCamera,
      translateDetectedText: translateDetectedText,
      scanDocumentPage: scanDocumentPage,
      createDocumentScan: createDocumentScan,
      addPageToDocument: addPageToDocument,
      speakTranslation: speakTranslation,
      stopSpeaking: stopSpeaking,
      repository: repository,
      imagePicker: imagePicker,
    );
  }
}
