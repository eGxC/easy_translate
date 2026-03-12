// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:translator/translator.dart' as _i164;
import 'package:uuid/uuid.dart' as _i706;

import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i161;
import '../../features/auth/data/datasources/user_preferences_datasource.dart'
    as _i832;
import '../../features/auth/data/datasources/user_profile_datasource.dart'
    as _i483;
import '../../features/auth/di/auth_injection.dart' as _i736;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/get_current_user.dart' as _i111;
import '../../features/auth/domain/usecases/sign_in_anonymously.dart' as _i208;
import '../../features/auth/domain/usecases/sign_in_with_apple.dart' as _i263;
import '../../features/auth/domain/usecases/sign_in_with_email.dart' as _i485;
import '../../features/auth/domain/usecases/sign_in_with_facebook.dart'
    as _i861;
import '../../features/auth/domain/usecases/sign_in_with_google.dart' as _i692;
import '../../features/auth/domain/usecases/sign_out.dart' as _i568;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/forgot_password/data/datasources/forgot_password_remote_datasource.dart'
    as _i732;
import '../../features/forgot_password/di/forgot_password_injection.dart'
    as _i551;
import '../../features/forgot_password/domain/repositories/forgot_password_repository.dart'
    as _i112;
import '../../features/forgot_password/domain/usecases/reset_password.dart'
    as _i194;
import '../../features/forgot_password/domain/usecases/reset_password_with_recovery.dart'
    as _i885;
import '../../features/forgot_password/domain/usecases/send_password_reset_email.dart'
    as _i623;
import '../../features/forgot_password/domain/usecases/verify_reset_code.dart'
    as _i452;
import '../../features/forgot_password/presentation/bloc/forgot_password_bloc.dart'
    as _i161;
import '../../features/phrasebook/data/datasources/phrasebook_local_datasource.dart'
    as _i640;
import '../../features/phrasebook/di/phrasebook_injection.dart' as _i687;
import '../../features/phrasebook/domain/repositories/phrasebook_repository.dart'
    as _i966;
import '../../features/phrasebook/domain/usecases/add_phrase.dart' as _i962;
import '../../features/phrasebook/domain/usecases/delete_phrase.dart' as _i367;
import '../../features/phrasebook/domain/usecases/get_phrases.dart' as _i693;
import '../../features/phrasebook/domain/usecases/toggle_favorite_phrase.dart'
    as _i844;
import '../../features/phrasebook/presentation/bloc/phrasebook_bloc.dart'
    as _i373;
import '../../features/settings/data/datasources/settings_local_datasource.dart'
    as _i723;
import '../../features/settings/di/settings_injection.dart' as _i254;
import '../../features/settings/presentation/cubit/settings_cubit.dart'
    as _i792;
import '../../features/text_translation/data/datasources/cloudflare_translation_datasource.dart'
    as _i1047;
import '../../features/text_translation/data/datasources/translation_local_datasource.dart'
    as _i576;
import '../../features/text_translation/data/datasources/translation_remote_datasource.dart'
    as _i3;
import '../../features/text_translation/data/repositories/translation_repository_impl.dart'
    as _i202;
import '../../features/text_translation/di/translation_injection.dart' as _i699;
import '../../features/text_translation/domain/repositories/translation_repository.dart'
    as _i905;
import '../../features/text_translation/domain/usecases/translate_text.dart'
    as _i199;
import '../../features/text_translation/presentation/bloc/translation_bloc.dart'
    as _i438;
import '../services/device_id_service.dart' as _i148;
import '../services/language_detection_service.dart' as _i422;
import '../services/mlkit_ocr_service.dart' as _i48;
import '../services/offline_translation_service.dart' as _i981;
import '../services/premium_service.dart' as _i608;
import '../services/shared_preferences_batch_service.dart' as _i144;
import '../services/translation_cache_service.dart' as _i430;
import '../services/translation_service_provider.dart' as _i752;
import '../services/tts_service.dart' as _i27;
import '../theme/theme_cubit.dart' as _i611;
import 'core_modules.dart' as _i798;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final sharedPreferencesModule = _$SharedPreferencesModule();
    final translationModule = _$TranslationModule();
    final coreModule = _$CoreModule();
    final forgotPasswordModule = _$ForgotPasswordModule();
    final authModule = _$AuthModule();
    final settingsModule = _$SettingsModule();
    final translationInjectionModule = _$TranslationInjectionModule();
    final phrasebookModule = _$PhrasebookModule();
    await gh.singletonAsync<_i460.SharedPreferences>(
      () => sharedPreferencesModule.prefs,
      preResolve: true,
    );
    gh.singleton<_i164.GoogleTranslator>(() => translationModule.translator);
    gh.singleton<_i706.Uuid>(() => translationModule.uuid);
    gh.lazySingleton<_i608.PremiumService>(() => coreModule.premiumService());
    gh.lazySingleton<_i48.MLKitOcrService>(() => _i48.MLKitOcrService());
    gh.lazySingleton<_i422.LanguageDetectionService>(
        () => _i422.LanguageDetectionService());
    gh.lazySingleton<_i430.TranslationCacheService>(
        () => _i430.TranslationCacheService());
    gh.lazySingleton<_i981.OfflineTranslationService>(
        () => _i981.OfflineTranslationService());
    gh.lazySingleton<_i27.TtsService>(() => _i27.TtsService());
    gh.lazySingleton<_i732.ForgotPasswordRemoteDataSource>(
        () => forgotPasswordModule.forgotPasswordRemoteDataSource);
    gh.lazySingleton<_i161.AuthRemoteDataSource>(
        () => authModule.authRemoteDataSource);
    gh.lazySingleton<_i483.UserProfileDataSource>(
        () => authModule.userProfileDataSource);
    gh.lazySingleton<_i832.UserPreferencesDataSource>(
        () => authModule.userPreferencesDataSource);
    gh.lazySingleton<_i611.ThemeCubit>(
        () => coreModule.themeCubit(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i723.SettingsLocalDataSource>(() =>
        settingsModule.settingsLocalDataSource(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i1047.CloudflareTranslationDataSource>(() =>
        translationInjectionModule
            .cloudflareTranslationDataSource(gh<_i460.SharedPreferences>()));
    gh.factory<_i148.DeviceIdService>(
        () => _i148.DeviceIdService(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i144.SharedPreferencesBatchService>(() =>
        _i144.SharedPreferencesBatchService(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i112.ForgotPasswordRepository>(() => forgotPasswordModule
        .forgotPasswordRepository(gh<_i732.ForgotPasswordRemoteDataSource>()));
    gh.lazySingleton<_i792.SettingsCubit>(() =>
        settingsModule.settingsCubit(gh<_i723.SettingsLocalDataSource>()));
    gh.lazySingleton<_i787.AuthRepository>(() => authModule.authRepository(
          gh<_i161.AuthRemoteDataSource>(),
          gh<_i148.DeviceIdService>(),
        ));
    gh.lazySingleton<_i111.GetCurrentUser>(
        () => authModule.getCurrentUser(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i692.SignInWithGoogle>(
        () => authModule.signInWithGoogle(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i861.SignInWithFacebook>(
        () => authModule.signInWithFacebook(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i263.SignInWithApple>(
        () => authModule.signInWithApple(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i485.SignInWithEmail>(
        () => authModule.signInWithEmail(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i208.SignInAnonymously>(
        () => authModule.signInAnonymously(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i568.SignOut>(
        () => authModule.signOut(gh<_i787.AuthRepository>()));
    gh.lazySingleton<_i640.PhrasebookLocalDataSource>(() => phrasebookModule
        .phrasebookLocalDataSource(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i966.PhrasebookRepository>(() => phrasebookModule
        .phrasebookRepository(gh<_i640.PhrasebookLocalDataSource>()));
    gh.lazySingleton<_i623.SendPasswordResetEmail>(() => forgotPasswordModule
        .sendPasswordResetEmail(gh<_i112.ForgotPasswordRepository>()));
    gh.lazySingleton<_i452.VerifyResetCode>(() => forgotPasswordModule
        .verifyResetCode(gh<_i112.ForgotPasswordRepository>()));
    gh.lazySingleton<_i194.ResetPassword>(() => forgotPasswordModule
        .resetPassword(gh<_i112.ForgotPasswordRepository>()));
    gh.lazySingleton<_i885.ResetPasswordWithRecovery>(() => forgotPasswordModule
        .resetPasswordWithRecovery(gh<_i112.ForgotPasswordRepository>()));
    gh.factory<_i576.TranslationLocalDataSource>(() =>
        _i576.TranslationLocalDataSourceImpl(gh<_i460.SharedPreferences>()));
    gh.factory<_i3.TranslationRemoteDataSource>(
        () => _i3.TranslationRemoteDataSourceImpl(
              gh<_i164.GoogleTranslator>(),
              gh<_i706.Uuid>(),
            ));
    gh.lazySingleton<_i797.AuthBloc>(() => authModule.authBloc(
          gh<_i111.GetCurrentUser>(),
          gh<_i692.SignInWithGoogle>(),
          gh<_i861.SignInWithFacebook>(),
          gh<_i263.SignInWithApple>(),
          gh<_i485.SignInWithEmail>(),
          gh<_i208.SignInAnonymously>(),
          gh<_i568.SignOut>(),
          gh<_i787.AuthRepository>(),
        ));
    gh.lazySingleton<_i752.TranslationServiceProvider>(
        () => translationInjectionModule.translationServiceProvider(
              gh<_i3.TranslationRemoteDataSource>(),
              gh<_i1047.CloudflareTranslationDataSource>(),
              gh<_i792.SettingsCubit>(),
            ));
    gh.lazySingleton<_i161.ForgotPasswordBloc>(
        () => forgotPasswordModule.forgotPasswordBloc(
              gh<_i623.SendPasswordResetEmail>(),
              gh<_i452.VerifyResetCode>(),
              gh<_i194.ResetPassword>(),
              gh<_i885.ResetPasswordWithRecovery>(),
            ));
    gh.lazySingleton<_i693.GetPhrases>(
        () => phrasebookModule.getPhrases(gh<_i966.PhrasebookRepository>()));
    gh.lazySingleton<_i962.AddPhrase>(
        () => phrasebookModule.addPhrase(gh<_i966.PhrasebookRepository>()));
    gh.lazySingleton<_i367.DeletePhrase>(
        () => phrasebookModule.deletePhrase(gh<_i966.PhrasebookRepository>()));
    gh.lazySingleton<_i844.ToggleFavoritePhrase>(() => phrasebookModule
        .toggleFavoritePhrase(gh<_i966.PhrasebookRepository>()));
    gh.factory<_i905.TranslationRepository>(
        () => _i202.TranslationRepositoryImpl(
              gh<_i3.TranslationRemoteDataSource>(),
              gh<_i576.TranslationLocalDataSource>(),
            ));
    gh.factory<_i199.TranslateText>(
        () => _i199.TranslateText(gh<_i905.TranslationRepository>()));
    gh.lazySingleton<_i373.PhrasebookBloc>(
        () => phrasebookModule.phrasebookBloc(
              gh<_i693.GetPhrases>(),
              gh<_i962.AddPhrase>(),
              gh<_i367.DeletePhrase>(),
              gh<_i844.ToggleFavoritePhrase>(),
            ));
    gh.factory<_i438.TranslationBloc>(() => _i438.TranslationBloc(
          gh<_i199.TranslateText>(),
          gh<_i111.GetCurrentUser>(),
          gh<_i981.OfflineTranslationService>(),
          gh<_i752.TranslationServiceProvider>(),
        ));
    return this;
  }
}

class _$SharedPreferencesModule extends _i576.SharedPreferencesModule {}

class _$TranslationModule extends _i3.TranslationModule {}

class _$CoreModule extends _i798.CoreModule {}

class _$ForgotPasswordModule extends _i551.ForgotPasswordModule {}

class _$AuthModule extends _i736.AuthModule {}

class _$SettingsModule extends _i254.SettingsModule {}

class _$TranslationInjectionModule extends _i699.TranslationInjectionModule {}

class _$PhrasebookModule extends _i687.PhrasebookModule {}
