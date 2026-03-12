import 'package:equatable/equatable.dart';

/// Base class for all failures in the app
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Server-related failures
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error occurred']) : super(message);
}

/// Cache-related failures
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error occurred']) : super(message);
}

/// Network-related failures
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network error occurred']) : super(message);
}

/// File-related failures
class FileFailure extends Failure {
  const FileFailure([String message = 'File operation failed']) : super(message);
}

/// OCR-related failures
class OcrFailure extends Failure {
  const OcrFailure([String message = 'OCR processing failed']) : super(message);
}

/// Translation-related failures
class TranslationFailure extends Failure {
  const TranslationFailure([String message = 'Translation failed']) : super(message);
}

/// General/unknown failures
class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'An unknown error occurred']) : super(message);
}
