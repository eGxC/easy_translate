import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/appwrite_service.dart';
import '../../../../core/config/appwrite_config.dart' show getAppwriteClient;

abstract class ForgotPasswordRemoteDataSource {
  /// Send password reset email to the user
  Future<void> sendPasswordResetEmail(String email);

  /// Verify reset code (if Appwrite supports it)
  Future<void> verifyResetCode(String code);

  /// Reset password using reset code and new password
  Future<void> resetPassword(String code, String newPassword);

  /// Reset password using recovery token from deep link (userId + secret)
  Future<void> resetPasswordWithRecovery(
    String userId,
    String secret,
    String newPassword,
  );
}

class ForgotPasswordRemoteDataSourceImpl
    implements ForgotPasswordRemoteDataSource {
  ForgotPasswordRemoteDataSourceImpl();

  /// Verify Appwrite is initialized
  void _verifyAppwriteInitialized() {
    if (!AppwriteService.isInitialized) {
      throw AuthException(
        'Appwrite not initialized. '
        'Make sure initializeAppwrite() is called in main()',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    _verifyAppwriteInitialized();

    try {
      final account = Account(getAppwriteClient());

      // Send recovery email with deep link callback
      await account.createRecovery(
        email: email,
        url: 'easytranslate://reset-password', // Deep link for handling reset
      );

      debugPrint('✅ Password reset email sent to: $email');
    } on AppwriteException catch (e) {
      if (e.code == 'user_not_found' || e.code == 'user_email_not_found') {
        throw AuthException('ไม่พบบัญชีผู้ใช้ที่มีอีเมลนี้');
      } else if (e.code == 'user_invalid_email') {
        throw AuthException('รูปแบบอีเมลไม่ถูกต้อง');
      }
      throw AuthException('ไม่สามารถส่งอีเมลรีเซ็ต: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดที่ไม่คาดคิดเมื่อส่งอีเมลรีเซ็ต: $e');
    }
  }

  @override
  Future<void> verifyResetCode(String code) async {
    _verifyAppwriteInitialized();

    try {
      // Appwrite validates the code in the updateRecovery step,
      // but we can validate format here
      if (code.isEmpty || code.length < 8) {
        throw AuthException('รหัสการรีเซ็ตไม่ถูกต้อง');
      }

      debugPrint('✅ Reset code format validated: ${code.substring(0, 3)}***');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดเมื่อตรวจสอบรหัส: $e');
    }
  }

  /// Reset password using userId and secret from recovery link
  /// This method is called after user clicks the reset link in their email
  /// The userId and secret are extracted by DeepLinkService
  @override
  Future<void> resetPasswordWithRecovery(
    String userId,
    String secret,
    String newPassword,
  ) async {
    _verifyAppwriteInitialized();

    try {
      // Validate password strength
      if (newPassword.isEmpty || newPassword.length < 8) {
        throw AuthException('รหัสผ่านต้องมีความยาวอย่างน้อย 8 อักขระ');
      }

      final account = Account(getAppwriteClient());

      // Use Appwrite's updateRecovery with userId and secret from the link
      await account.updateRecovery(
        userId: userId,
        secret: secret,
        password: newPassword,
      );

      debugPrint('✅ Password reset successful for user: ${userId.substring(0, 8)}...');
    } on AppwriteException catch (e) {
      if (e.code == 'user_invalid_token' || e.code == 'user_recovery_invalid') {
        throw AuthException('ลิงก์รีเซ็ตหมดอายุหรือไม่ถูกต้อง');
      } else if (e.code == 'user_disabled') {
        throw AuthException('บัญชีนี้ถูกปิดใช้งาน');
      } else if (e.code == 'password_personally_invalid') {
        throw AuthException('รหัสผ่านอ่อนแอเกินไป โปรดเลือกรหัสผ่านที่แข็งแกร่งกว่า');
      }
      throw AuthException('ไม่สามารถรีเซ็ตรหัสผ่าน: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดที่ไม่คาดคิดเมื่อรีเซ็ตรหัสผ่าน: $e');
    }
  }

  @override
  Future<void> resetPassword(String code, String newPassword) async {
    _verifyAppwriteInitialized();

    try {
      // This method is deprecated in favor of resetPasswordWithRecovery
      // which requires userId and secret from the deep link
      // Kept for backward compatibility but will throw error

      // Validate password
      if (newPassword.isEmpty || newPassword.length < 8) {
        throw AuthException('รหัสผ่านต้องมีความยาวอย่างน้อย 8 อักขระ');
      }

      throw AuthException(
        'การรีเซ็ตรหัสผ่านต้องใช้ใหม่ resetPasswordWithRecovery(userId, secret, password)\n'
        'โปรดคลิกลิงก์ในอีเมลรีเซ็ตรหัสผ่านเพื่อใช้ฟีเจอร์นี้',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดที่ไม่คาดคิดเมื่อรีเซ็ตรหัสผ่าน: $e');
    }
  }
}
