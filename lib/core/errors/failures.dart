import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class TranslationFailure extends Failure {
  const TranslationFailure(super.message);
}

class OCRFailure extends Failure {
  const OCRFailure(super.message);
}

class SpeechRecognitionFailure extends Failure {
  const SpeechRecognitionFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class CameraFailure extends Failure {
  const CameraFailure({required String message}) : super(message);
}

class TTSFailure extends Failure {
  const TTSFailure({required String message}) : super(message);
}
