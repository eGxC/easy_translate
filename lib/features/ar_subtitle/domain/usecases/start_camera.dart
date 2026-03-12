import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ar_subtitle_repository.dart';

/// Use case for starting the camera
class StartCamera implements UseCase<CameraController, CameraDescription> {
  final ARSubtitleRepository repository;

  StartCamera(this.repository);

  @override
  Future<Either<Failure, CameraController>> call(
    CameraDescription params,
  ) async {
    return await repository.startCamera(params);
  }
}
