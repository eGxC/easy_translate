import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/detected_text_entity.dart';
import '../repositories/ar_subtitle_repository.dart';

/// Parameters for text detection from camera
class DetectTextFromCameraParams {
  final CameraImage cameraImage;

  const DetectTextFromCameraParams({
    required this.cameraImage,
  });
}

/// Use case for detecting text from camera frame
class DetectTextFromCamera
    implements UseCase<DetectedTextEntity, DetectTextFromCameraParams> {
  final ARSubtitleRepository repository;

  DetectTextFromCamera(this.repository);

  @override
  Future<Either<Failure, DetectedTextEntity>> call(
    DetectTextFromCameraParams params,
  ) async {
    return await repository.detectTextFromCamera(params.cameraImage);
  }
}
