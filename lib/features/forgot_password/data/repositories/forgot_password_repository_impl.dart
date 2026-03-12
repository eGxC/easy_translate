import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/forgot_password_repository.dart';
import '../datasources/forgot_password_remote_datasource.dart';

class ForgotPasswordRepositoryImpl implements ForgotPasswordRepository {
  final ForgotPasswordRemoteDataSource remoteDataSource;

  // Store code during the flow
  String? _currentCode;

  ForgotPasswordRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(AuthFailure('Failed to send reset email'));
    }
  }

  @override
  Future<Either<Failure, void>> verifyResetCode(String code) async {
    try {
      // In Firebase, verification happens during password reset
      // We just store the code for now
      _currentCode = code;
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure('Failed to verify code'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(String newPassword) async {
    if (_currentCode == null) {
      return Left(AuthFailure('Verification code is missing'));
    }

    try {
      await remoteDataSource.resetPassword(_currentCode!, newPassword);
      _currentCode = null;
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(AuthFailure('Failed to reset password'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPasswordWithRecovery(
    String userId,
    String secret,
    String newPassword,
  ) async {
    try {
      await remoteDataSource.resetPasswordWithRecovery(userId, secret, newPassword);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(AuthFailure('Failed to reset password'));
    }
  }
}
