import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import '../data/datasources/forgot_password_remote_datasource.dart';
import '../data/repositories/forgot_password_repository_impl.dart';
import '../domain/repositories/forgot_password_repository.dart';
import '../domain/usecases/reset_password.dart';
import '../domain/usecases/reset_password_with_recovery.dart';
import '../domain/usecases/send_password_reset_email.dart';
import '../domain/usecases/verify_reset_code.dart';
import '../presentation/bloc/forgot_password_bloc.dart';

final getIt = GetIt.instance;

@module
abstract class ForgotPasswordModule {
  @lazySingleton
  ForgotPasswordRemoteDataSource get forgotPasswordRemoteDataSource {
    return ForgotPasswordRemoteDataSourceImpl();
  }

  @lazySingleton
  ForgotPasswordRepository forgotPasswordRepository(
    ForgotPasswordRemoteDataSource remoteDataSource,
  ) {
    return ForgotPasswordRepositoryImpl(remoteDataSource: remoteDataSource);
  }

  @lazySingleton
  SendPasswordResetEmail sendPasswordResetEmail(
    ForgotPasswordRepository repository,
  ) {
    return SendPasswordResetEmail(repository);
  }

  @lazySingleton
  VerifyResetCode verifyResetCode(
    ForgotPasswordRepository repository,
  ) {
    return VerifyResetCode(repository);
  }

  @lazySingleton
  ResetPassword resetPassword(
    ForgotPasswordRepository repository,
  ) {
    return ResetPassword(repository);
  }

  @lazySingleton
  ResetPasswordWithRecovery resetPasswordWithRecovery(
    ForgotPasswordRepository repository,
  ) {
    return ResetPasswordWithRecovery(repository);
  }

  @lazySingleton
  ForgotPasswordBloc forgotPasswordBloc(
    SendPasswordResetEmail sendPasswordResetEmailUseCase,
    VerifyResetCode verifyResetCodeUseCase,
    ResetPassword resetPasswordUseCase,
    ResetPasswordWithRecovery resetPasswordWithRecoveryUseCase,
  ) {
    return ForgotPasswordBloc(
      sendPasswordResetEmail: sendPasswordResetEmailUseCase,
      verifyResetCode: verifyResetCodeUseCase,
      resetPassword: resetPasswordUseCase,
      resetPasswordWithRecovery: resetPasswordWithRecoveryUseCase,
    );
  }
}
