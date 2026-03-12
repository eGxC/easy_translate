import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/forgot_password_repository.dart';

class ResetPasswordWithRecoveryParams {
  final String userId;
  final String secret;
  final String newPassword;
  final String confirmPassword;

  ResetPasswordWithRecoveryParams({
    required this.userId,
    required this.secret,
    required this.newPassword,
    required this.confirmPassword,
  });
}

class ResetPasswordWithRecovery implements UseCase<void, ResetPasswordWithRecoveryParams> {
  final ForgotPasswordRepository repository;

  ResetPasswordWithRecovery(this.repository);

  @override
  Future<Either<Failure, void>> call(ResetPasswordWithRecoveryParams params) async {
    // Validate userId and secret
    if (params.userId.isEmpty || params.secret.isEmpty) {
      return Left(ValidationFailure('Invalid reset link: missing userId or secret'));
    }

    // Validate password
    final validationError = _validatePassword(params.newPassword);
    if (validationError != null) {
      return Left(ValidationFailure(validationError));
    }

    // Validate passwords match
    if (params.newPassword != params.confirmPassword) {
      return Left(ValidationFailure('Passwords do not match'));
    }

    return await repository.resetPasswordWithRecovery(
      params.userId,
      params.secret,
      params.newPassword,
    );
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
