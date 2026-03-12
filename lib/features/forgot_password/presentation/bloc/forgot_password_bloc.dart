import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/send_password_reset_email.dart';
import '../../domain/usecases/verify_reset_code.dart';
import '../../domain/usecases/reset_password.dart';
import '../../domain/usecases/reset_password_with_recovery.dart';
import 'forgot_password_event.dart';
import 'forgot_password_state.dart';

class ForgotPasswordBloc extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final SendPasswordResetEmail sendPasswordResetEmail;
  final VerifyResetCode verifyResetCode;
  final ResetPassword resetPassword;
  final ResetPasswordWithRecovery resetPasswordWithRecovery;

  String? _currentEmail;

  ForgotPasswordBloc({
    required this.sendPasswordResetEmail,
    required this.verifyResetCode,
    required this.resetPassword,
    required this.resetPasswordWithRecovery,
  }) : super(const ForgotPasswordInitial()) {
    on<ForgotPasswordEmailSubmitted>(_onEmailSubmitted);
    on<ForgotPasswordCodeSubmitted>(_onCodeSubmitted);
    on<ForgotPasswordNewPasswordSubmitted>(_onPasswordSubmitted);
    on<ForgotPasswordResetFlow>(_onResetFlow);
    on<ForgotPasswordResendCode>(_onResendCode);
    on<ResetPasswordWithRecoveryRequested>(_onResetPasswordWithRecovery);
  }

  Future<void> _onEmailSubmitted(
    ForgotPasswordEmailSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(const ForgotPasswordEmailLoading());

    final result = await sendPasswordResetEmail(event.email);

    result.fold(
      (failure) {
        emit(ForgotPasswordError(
          message: failure.message,
          retryableStep: 'email',
        ));
      },
      (_) {
        _currentEmail = event.email;
        emit(ForgotPasswordCodeStep(event.email));
      },
    );
  }

  Future<void> _onCodeSubmitted(
    ForgotPasswordCodeSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    if (_currentEmail == null) {
      emit(const ForgotPasswordError(
        message: 'Email not found. Please start over.',
        retryableStep: 'email',
      ));
      return;
    }

    emit(ForgotPasswordCodeLoading(_currentEmail!));

    final result = await verifyResetCode(event.code);

    result.fold(
      (failure) {
        emit(ForgotPasswordError(
          message: failure.message,
          retryableStep: 'code',
        ));
      },
      (_) {
        emit(ForgotPasswordPasswordStep(_currentEmail!));
      },
    );
  }

  Future<void> _onPasswordSubmitted(
    ForgotPasswordNewPasswordSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    if (_currentEmail == null) {
      emit(const ForgotPasswordError(
        message: 'Email not found. Please start over.',
        retryableStep: 'email',
      ));
      return;
    }

    emit(ForgotPasswordPasswordLoading(_currentEmail!));

    final params = ResetPasswordParams(
      newPassword: event.newPassword,
      confirmPassword: event.confirmPassword,
    );

    final result = await resetPassword(params);

    result.fold(
      (failure) {
        emit(ForgotPasswordError(
          message: failure.message,
          retryableStep: 'password',
        ));
      },
      (_) {
        _currentEmail = null;
        emit(const ForgotPasswordSuccess());
      },
    );
  }

  void _onResetFlow(
    ForgotPasswordResetFlow event,
    Emitter<ForgotPasswordState> emit,
  ) {
    _currentEmail = null;
    emit(const ForgotPasswordInitial());
  }

  Future<void> _onResendCode(
    ForgotPasswordResendCode event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(const ForgotPasswordEmailLoading());

    final result = await sendPasswordResetEmail(event.email);

    result.fold(
      (failure) {
        emit(ForgotPasswordError(
          message: '${failure.message} Please try again.',
          retryableStep: 'code',
        ));
      },
      (_) {
        _currentEmail = event.email;
        emit(ForgotPasswordCodeStep(event.email));
      },
    );
  }

  Future<void> _onResetPasswordWithRecovery(
    ResetPasswordWithRecoveryRequested event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(const ForgotPasswordPasswordLoading(''));

    final params = ResetPasswordWithRecoveryParams(
      userId: event.userId,
      secret: event.secret,
      newPassword: event.newPassword,
      confirmPassword: event.newPassword,
    );

    final result = await resetPasswordWithRecovery(params);

    result.fold(
      (failure) {
        emit(ForgotPasswordError(
          message: failure.message,
          retryableStep: 'password',
        ));
      },
      (_) {
        _currentEmail = null;
        emit(const ForgotPasswordSuccess());
      },
    );
  }
}
