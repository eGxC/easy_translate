import 'package:equatable/equatable.dart';

abstract class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordEmailSubmitted extends ForgotPasswordEvent {
  final String email;

  const ForgotPasswordEmailSubmitted(this.email);

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordCodeSubmitted extends ForgotPasswordEvent {
  final String code;

  const ForgotPasswordCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class ForgotPasswordNewPasswordSubmitted extends ForgotPasswordEvent {
  final String newPassword;
  final String confirmPassword;

  const ForgotPasswordNewPasswordSubmitted({
    required this.newPassword,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [newPassword, confirmPassword];
}

class ForgotPasswordResetFlow extends ForgotPasswordEvent {
  const ForgotPasswordResetFlow();
}

class ForgotPasswordResendCode extends ForgotPasswordEvent {
  final String email;

  const ForgotPasswordResendCode(this.email);

  @override
  List<Object?> get props => [email];
}

class ResetPasswordWithRecoveryRequested extends ForgotPasswordEvent {
  final String userId;
  final String secret;
  final String newPassword;

  const ResetPasswordWithRecoveryRequested({
    required this.userId,
    required this.secret,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [userId, secret, newPassword];
}
