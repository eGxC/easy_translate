import 'package:equatable/equatable.dart';

class PasswordResetEntity extends Equatable {
  final String? email;
  final String? verificationCode;
  final int currentStep; // 1: email, 2: code, 3: password
  final bool isEmailVerified;
  final bool isCodeVerified;

  const PasswordResetEntity({
    this.email,
    this.verificationCode,
    this.currentStep = 1,
    this.isEmailVerified = false,
    this.isCodeVerified = false,
  });

  PasswordResetEntity copyWith({
    String? email,
    String? verificationCode,
    int? currentStep,
    bool? isEmailVerified,
    bool? isCodeVerified,
  }) {
    return PasswordResetEntity(
      email: email ?? this.email,
      verificationCode: verificationCode ?? this.verificationCode,
      currentStep: currentStep ?? this.currentStep,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isCodeVerified: isCodeVerified ?? this.isCodeVerified,
    );
  }

  @override
  List<Object?> get props => [
        email,
        verificationCode,
        currentStep,
        isEmailVerified,
        isCodeVerified,
      ];
}
