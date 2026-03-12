import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/forgot_password_repository.dart';

class VerifyResetCode implements UseCase<void, String> {
  final ForgotPasswordRepository repository;

  VerifyResetCode(this.repository);

  @override
  Future<Either<Failure, void>> call(String code) async {
    if (code.isEmpty) {
      return Left(ValidationFailure('Verification code is required'));
    }

    if (code.length < 6) {
      return Left(ValidationFailure('Verification code must be at least 6 characters'));
    }

    return await repository.verifyResetCode(code);
  }
}
