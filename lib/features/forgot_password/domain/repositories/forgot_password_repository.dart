import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class ForgotPasswordRepository {
  /// Send password reset email to the user
  /// Returns [Right] with unit if successful, [Left] with [Failure] if error
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Verify the reset code sent to the email
  /// Returns [Right] with unit if code is valid, [Left] with [Failure] if error
  Future<Either<Failure, void>> verifyResetCode(String code);

  /// Reset the password with new password
  /// Returns [Right] with unit if successful, [Left] with [Failure] if error
  Future<Either<Failure, void>> resetPassword(String newPassword);

  /// Reset password using recovery token from deep link (userId + secret)
  /// Returns [Right] with unit if successful, [Left] with [Failure] if error
  Future<Either<Failure, void>> resetPasswordWithRecovery(
    String userId,
    String secret,
    String newPassword,
  );
}
