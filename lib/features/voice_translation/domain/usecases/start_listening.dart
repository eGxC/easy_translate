import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/voice_translation_repository.dart';

@injectable
class StartListening implements UseCase<Stream<String>, StartListeningParams> {
  final VoiceTranslationRepository repository;

  StartListening(this.repository);

  @override
  Future<Either<Failure, Stream<String>>> call(StartListeningParams params) async {
    // Check microphone permission first
    final permissionResult = await repository.checkMicrophonePermission();

    return permissionResult.fold(
      (failure) => Left(failure),
      (hasPermission) async {
        if (!hasPermission) {
          // Request permission
          final requestResult = await repository.requestMicrophonePermission();
          return requestResult.fold(
            (failure) => Left(failure),
            (granted) {
              if (!granted) {
                return const Left(
                  PermissionFailure('Microphone permission is required for voice translation'),
                );
              }
              return repository.startListening(languageCode: params.languageCode);
            },
          );
        }
        return repository.startListening(languageCode: params.languageCode);
      },
    );
  }
}

class StartListeningParams {
  final String languageCode;

  StartListeningParams({
    required this.languageCode,
  });
}
