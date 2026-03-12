import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/forgot_password_repository.dart';

class SendPasswordResetEmail implements UseCase<void, String> {
  final ForgotPasswordRepository repository;

  SendPasswordResetEmail(this.repository);

  @override
  Future<Either<Failure, void>> call(String email) async {
    // Validate email format
    if (email.isEmpty) {
      return Left(ValidationFailure('Email is required'));
    }

    if (!_isValidEmail(email)) {
      return Left(ValidationFailure('Please enter a valid email address'));
    }

    return await repository.sendPasswordResetEmail(email);
  }

  bool _isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }
}
