import 'package:equatable/equatable.dart';

abstract class ForgotPasswordState extends Equatable {
  const ForgotPasswordState();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordInitial extends ForgotPasswordState {
  const ForgotPasswordInitial();
}

class ForgotPasswordEmailStep extends ForgotPasswordState {
  const ForgotPasswordEmailStep();
}

class ForgotPasswordEmailLoading extends ForgotPasswordState {
  const ForgotPasswordEmailLoading();
}

class ForgotPasswordCodeStep extends ForgotPasswordState {
  final String email;

  const ForgotPasswordCodeStep(this.email);

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordCodeLoading extends ForgotPasswordState {
  final String email;

  const ForgotPasswordCodeLoading(this.email);

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordPasswordStep extends ForgotPasswordState {
  final String email;

  const ForgotPasswordPasswordStep(this.email);

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordPasswordLoading extends ForgotPasswordState {
  final String email;

  const ForgotPasswordPasswordLoading(this.email);

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordSuccess extends ForgotPasswordState {
  const ForgotPasswordSuccess();
}

class ForgotPasswordError extends ForgotPasswordState {
  final String message;
  final String? retryableStep; // 'email', 'code', 'password'

  const ForgotPasswordError({
    required this.message,
    this.retryableStep,
  });

  @override
  List<Object?> get props => [message, retryableStep];
}
