import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/forgot_password_repository.dart';

class ResetPasswordParams {
  final String newPassword;
  final String confirmPassword;

  ResetPasswordParams({
    required this.newPassword,
    required this.confirmPassword,
  });
}

class ResetPassword implements UseCase<void, ResetPasswordParams> {
  final ForgotPasswordRepository repository;

  ResetPassword(this.repository);

  @override
  Future<Either<Failure, void>> call(ResetPasswordParams params) async {
    // Validate password
    final validationError = _validatePassword(params.newPassword);
    if (validationError != null) {
      return Left(ValidationFailure(validationError));
    }

    // Validate passwords match
    if (params.newPassword != params.confirmPassword) {
      return Left(ValidationFailure('Passwords do not match'));
    }

    return await repository.resetPassword(params.newPassword);
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }
}
