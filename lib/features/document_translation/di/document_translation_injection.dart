import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/mlkit_ocr_service.dart';
import '../../../core/services/translation_service_provider.dart';

final getIt = GetIt.instance;

/// Document Translation Module for Dependency Injection
///
/// Registers all document translation-related services including:
/// - Document Translation DataSource
/// - Document Translation Repository
/// - Document Translation Use Cases
/// - Document Translation BLoC
@module
abstract class DocumentTranslationInjectionModule {
  /// ImagePicker for selecting images
  @lazySingleton
  ImagePicker get imagePicker => ImagePicker();

  /// UUID for generating unique IDs
  @lazySingleton
  Uuid get uuid => const Uuid();
}
