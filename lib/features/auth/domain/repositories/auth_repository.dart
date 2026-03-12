import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Get current authenticated user (or anonymous if not logged in)
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Sign in with Google
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Sign in with Facebook
  Future<Either<Failure, UserEntity>> signInWithFacebook();

  /// Sign in with Apple (iOS only)
  Future<Either<Failure, UserEntity>> signInWithApple();

  /// Sign in with email and password
  Future<Either<Failure, UserEntity>> signInWithEmail(String email, String password);

  /// Sign in anonymously (using device ID)
  Future<Either<Failure, UserEntity>> signInAnonymously();

  /// Sign out
  Future<Either<Failure, void>> signOut();

  /// Check if user is logged in
  Future<bool> isLoggedIn();

  /// Get device ID for anonymous users
  Future<String> getDeviceId();

  /// Stream of auth state changes
  Stream<UserEntity?> get authStateChanges;
}
