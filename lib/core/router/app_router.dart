import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/social_login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/forgot_password/presentation/pages/forgot_password_page.dart';
import '../../features/forgot_password/presentation/pages/reset_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/text_translation/presentation/pages/text_translation_page.dart';
import '../../features/voice_translation/presentation/pages/voice_translation_page.dart';
import '../../features/ar_subtitle/presentation/pages/ar_subtitle_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/phrasebook/presentation/pages/phrasebook_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/premium/presentation/pages/premium_page.dart';
import '../../features/keyboard_config/presentation/pages/keyboard_config_page.dart';
import '../../features/document_translation/presentation/pages/document_translation_page.dart';
import '../../features/language_management/presentation/pages/language_management_page.dart';
import '../constants/app_constants.dart';
import '../di/injection.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.routeOnboarding,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppConstants.routeOnboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppConstants.routeLogin,
        name: 'login',
        builder: (context, state) => BlocProvider<AuthBloc>.value(
          value: getIt<AuthBloc>(),
          child: const SocialLoginPage(),
        ),
      ),
      GoRoute(
        path: AppConstants.routeRegister,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppConstants.routeHome,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppConstants.routeTextTranslation,
        name: 'text-translation',
        builder: (context, state) => TextTranslationPage(
          navigationData: state.extra as Map<String, dynamic>?,
        ),
      ),
      GoRoute(
        path: AppConstants.routeVoiceTranslation,
        name: 'voice-translation',
        builder: (context, state) => const VoiceTranslationPage(),
      ),
      GoRoute(
        path: AppConstants.routeCameraTranslation,
        name: 'camera-translation',
        builder: (context, state) => ARSubtitlePage(
          initialTab: state.extra as String? ?? 'Text',
        ),
      ),
      GoRoute(
        path: AppConstants.routeARSubtitle,
        name: 'ar-subtitle',
        builder: (context, state) => ARSubtitlePage(
          initialTab: state.extra as String? ?? 'Live Subtitle',
        ),
      ),
      GoRoute(
        path: AppConstants.routeHistory,
        name: 'history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: AppConstants.routePhrasebook,
        name: 'phrasebook',
        builder: (context, state) => const PhrasebookPage(),
      ),
      GoRoute(
        path: AppConstants.routeSettings,
        name: 'settings',
        builder: (context, state) => BlocProvider<AuthBloc>.value(
          value: getIt<AuthBloc>(),
          child: const SettingsPage(),
        ),
      ),
      GoRoute(
        path: AppConstants.routePremium,
        name: 'premium',
        builder: (context, state) => const PremiumPage(),
      ),
      GoRoute(
        path: AppConstants.routeForgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) {
          final extra = state.extra as Map<String, String?>?;
          return ResetPasswordPage(
            userId: extra?['userId'],
            secret: extra?['secret'],
          );
        },
      ),
      GoRoute(
        path: AppConstants.routeKeyboardConfig,
        name: 'keyboard-config',
        builder: (context, state) => const KeyboardConfigPage(),
      ),
      GoRoute(
        path: AppConstants.routeDocumentTranslation,
        name: 'document-translation',
        builder: (context, state) => const DocumentTranslationPage(),
      ),
      GoRoute(
        path: AppConstants.routeOfflineLanguages,
        name: 'offline-languages',
        builder: (context, state) => const LanguageManagementPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
