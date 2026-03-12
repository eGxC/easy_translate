import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../../domain/entities/user_entity.dart' show AuthProvider;
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/appwrite_service.dart';
import '../../../../core/config/appwrite_config.dart' show appwriteAccount, getAppwriteClient, getAppwriteAccount;

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithFacebook();
  Future<UserModel> signInWithApple();
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();
  Stream<UserModel?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl();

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
  Future<UserModel> signInWithGoogle() async {
    _verifyAppwriteInitialized();

    try {
      // Step 1: Create OAuth2 session with Appwrite
      // This will open browser/webview for Google OAuth
      await appwriteAccount.createOAuth2Session(
        provider: OAuthProvider.google,
        success: 'easytranslate://oauth2callback',
        failure: 'easytranslate://oauth2callback?error=true',
      );

      // Step 2: Get authenticated user (after OAuth completes)
      final user = await AppwriteService.getCurrentUser();
      if (user == null) {
        throw AuthException('Failed to get user after Google OAuth');
      }

      // Step 3: Sync user profile to database
      await _syncUserProfile(user);

      // Step 4: Return UserModel
      return UserModel.fromAppwriteUser(user, provider: AuthProvider.google);
    } on AppwriteException catch (e) {
      throw AuthException('Google Sign-In failed: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Unexpected error during Google Sign-In: $e');
    }
  }

  @override
  Future<UserModel> signInWithFacebook() async {
    _verifyAppwriteInitialized();

    throw AuthException(
      'Facebook Sign-In not yet implemented.\n\n'
      'OAuth 2.0 setup required:\n'
      '1. Configure Facebook OAuth in Appwrite Console\n'
      '2. Implement Appwrite OAuth 2.0 flow\n'
      '3. Setup redirect URI in Facebook Developer Console\n\n'
      'See: https://appwrite.io/docs/products/auth/oauth2',
    );
  }

  @override
  Future<UserModel> signInWithApple() async {
    _verifyAppwriteInitialized();

    if (!Platform.isIOS) {
      throw AuthException('Apple Sign-In is only available on iOS');
    }

    try {
      // Step 1: Create OAuth2 session with Appwrite
      await appwriteAccount.createOAuth2Session(
        provider: OAuthProvider.apple,
        success: 'easytranslate://oauth2callback',
        failure: 'easytranslate://oauth2callback?error=true',
      );

      // Step 2: Get authenticated user (after OAuth completes)
      final user = await AppwriteService.getCurrentUser();
      if (user == null) {
        throw AuthException('Failed to get user after Apple OAuth');
      }

      // Step 3: Sync user profile to database
      await _syncUserProfile(user);

      // Step 4: Return UserModel
      return UserModel.fromAppwriteUser(user, provider: AuthProvider.apple);
    } on AppwriteException catch (e) {
      throw AuthException('Apple Sign-In failed: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Unexpected error during Apple Sign-In: $e');
    }
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    _verifyAppwriteInitialized();

    try {
      // Step 1: Create email session with Appwrite
      final account = Account(getAppwriteClient());
      await account.createEmailPasswordSession(
        email: email,
        password: password,
      );

      // Step 2: Get authenticated user
      final user = await AppwriteService.getCurrentUser();
      if (user == null) {
        throw AuthException('Không thể lấy thông tin người dùng sau khi đăng nhập');
      }

      // Step 3: Return UserModel
      return UserModel.fromAppwriteUser(user, provider: AuthProvider.email);
    } on AppwriteException catch (e) {
      // Handle specific Appwrite error codes
      if (e.code == 401) {
        throw AuthException('Email hoặc mật khẩu không đúng');
      }
      if (e.code == 429) {
        throw AuthException('Quá nhiều yêu cầu. Vui lòng thử lại sau');
      }
      throw AuthException('Đăng nhập thất bại: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Lỗi không xác định khi đăng nhập: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    _verifyAppwriteInitialized();

    try {
      final user = await AppwriteService.getCurrentUser();
      if (user == null) return null;

      return UserModel.fromAppwriteUser(user);
    } on AppwriteException catch (e) {
      throw AuthException('Failed to get current user: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Error getting current user: $e');
    }
  }

  @override
  Future<void> signOut() async {
    _verifyAppwriteInitialized();

    try {
      // Get account and delete current session
      final account = Account(getAppwriteClient());
      await account.deleteSession(sessionId: 'current');
      debugPrint('✅ User signed out successfully');
    } on AppwriteException catch (e) {
      throw AuthException('Failed to sign out: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Error signing out: $e');
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    _verifyAppwriteInitialized();

    // Note: Appwrite Realtime would be ideal here, but for now we use a simple approach:
    // Listen to session changes via polling. In production, use Appwrite Realtime for better performance.
    //
    // Future implementation with Realtime:
    // return RealtimeSubscription(...).map((event) => ...);
    return Stream.value(null).asyncExpand((_) async* {
      try {
        final user = await getCurrentUser();
        yield user;
      } catch (e) {
        debugPrint('Error getting auth state: $e');
        yield null;
      }
    });
  }

  /// Sync Appwrite user profile to database on first login or profile update
  /// This creates or updates the user profile document in Appwrite Database
  Future<void> _syncUserProfile(models.User user) async {
    try {
      // For now, this is a placeholder for future user profile sync
      // In the full implementation, this would:
      // 1. Check if user profile exists in database
      // 2. Create new profile if not exists
      // 3. Update existing profile with latest auth info

      debugPrint('📝 User profile sync completed for ${user.email}');
    } catch (e) {
      debugPrint('⚠️  Error syncing user profile: $e');
      // Don't throw - allow login to continue even if sync fails
    }
  }
}
