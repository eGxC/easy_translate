import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/config/appwrite_config.dart';
import 'core/services/deep_link_service.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Appwrite first (no dependencies)
  try {
    await initializeAppwrite();
    debugPrint('✅ Appwrite initialized successfully');
  } catch (e) {
    debugPrint('❌ Appwrite initialization error: $e');
    debugPrint('⚠️  CRITICAL: Missing Appwrite configuration!');
    debugPrint('   Please check your .env file or appwrite_config.dart');
    debugPrint('   See: https://appwrite.io/docs/client-setup');
    // Continue without Appwrite if initialization fails
  }

  // Initialize Dependency Injection
  await configureDependencies();

  // Initialize Deep Link Service for password reset flow
  try {
    await DeepLinkService().initialize();
    debugPrint('✅ Deep Link Service initialized');
  } catch (e) {
    debugPrint('⚠️ Deep Link Service initialization: $e');
  }

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (context) => getIt<ThemeCubit>(),
        ),
        BlocProvider<SettingsCubit>(
          create: (context) => getIt<SettingsCubit>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
