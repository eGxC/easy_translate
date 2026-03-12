import 'package:injectable/injectable.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/datasources/user_profile_datasource.dart';
import '../data/datasources/user_preferences_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/get_current_user.dart';
import '../domain/usecases/sign_in_with_google.dart';
import '../domain/usecases/sign_in_with_facebook.dart';
import '../domain/usecases/sign_in_with_apple.dart';
import '../domain/usecases/sign_in_with_email.dart';
import '../domain/usecases/sign_in_anonymously.dart';
import '../domain/usecases/sign_out.dart';
import '../presentation/bloc/auth_bloc.dart';
import '../../../core/services/device_id_service.dart';

@module
abstract class AuthModule {
  @lazySingleton
  AuthRemoteDataSource get authRemoteDataSource =>
      AuthRemoteDataSourceImpl();

  @lazySingleton
  UserProfileDataSource get userProfileDataSource =>
      UserProfileDataSourceImpl();

  @lazySingleton
  UserPreferencesDataSource get userPreferencesDataSource =>
      UserPreferencesDataSourceImpl();

  @lazySingleton
  AuthRepository authRepository(
    AuthRemoteDataSource remoteDataSource,
    DeviceIdService deviceIdService,
  ) =>
      AuthRepositoryImpl(
        remoteDataSource: remoteDataSource,
        deviceIdService: deviceIdService,
      );

  @lazySingleton
  GetCurrentUser getCurrentUser(AuthRepository repository) =>
      GetCurrentUser(repository);

  @lazySingleton
  SignInWithGoogle signInWithGoogle(AuthRepository repository) =>
      SignInWithGoogle(repository);

  @lazySingleton
  SignInWithFacebook signInWithFacebook(AuthRepository repository) =>
      SignInWithFacebook(repository);

  @lazySingleton
  SignInWithApple signInWithApple(AuthRepository repository) =>
      SignInWithApple(repository);

  @lazySingleton
  SignInWithEmail signInWithEmail(AuthRepository repository) =>
      SignInWithEmail(repository);

  @lazySingleton
  SignInAnonymously signInAnonymously(AuthRepository repository) =>
      SignInAnonymously(repository);

  @lazySingleton
  SignOut signOut(AuthRepository repository) => SignOut(repository);

  @lazySingleton
  AuthBloc authBloc(
    GetCurrentUser getCurrentUser,
    SignInWithGoogle signInWithGoogle,
    SignInWithFacebook signInWithFacebook,
    SignInWithApple signInWithApple,
    SignInWithEmail signInWithEmail,
    SignInAnonymously signInAnonymously,
    SignOut signOut,
    AuthRepository authRepository,
  ) =>
      AuthBloc(
        getCurrentUser: getCurrentUser,
        signInWithGoogle: signInWithGoogle,
        signInWithFacebook: signInWithFacebook,
        signInWithApple: signInWithApple,
        signInWithEmail: signInWithEmail,
        signInAnonymously: signInAnonymously,
        signOut: signOut,
        authRepository: authRepository,
      );
}
