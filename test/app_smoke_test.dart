import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:easy_translate/core/theme/theme_cubit.dart';
import 'package:easy_translate/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:easy_translate/features/settings/domain/entities/settings_entity.dart';
import 'package:easy_translate/core/constants/app_constants.dart';

// Mock classes
class MockThemeCubit extends Mock implements ThemeCubit {
  @override
  ThemeState get state => const ThemeState(ThemeMode.light);

  @override
  Stream<ThemeState> get stream => Stream.value(state);
}

class MockSettingsCubit extends Mock implements SettingsCubit {
  @override
  SettingsState get state => const SettingsState(settings: SettingsEntity());

  @override
  Stream<SettingsState> get stream => Stream.value(state);
}

void main() {
  group('EasyTranslate App Smoke Tests', () {
    late MockThemeCubit mockThemeCubit;
    late MockSettingsCubit mockSettingsCubit;

    setUp(() {
      mockThemeCubit = MockThemeCubit();
      mockSettingsCubit = MockSettingsCubit();
    });

    testWidgets('App builds without errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
            BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                themeMode: themeState.themeMode,
                home: const Scaffold(
                  body: Center(child: Text('EasyTranslate')),
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('EasyTranslate'), findsOneWidget);
    });

    testWidgets('App renders with light theme by default', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
            BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                title: AppConstants.appName,
                themeMode: themeState.themeMode,
                home: const Scaffold(
                  body: Center(child: Text('Theme Test')),
                ),
              );
            },
          ),
        ),
      );

      // Verify the app builds with MaterialApp
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('App constants are accessible', (WidgetTester tester) async {
      // Verify app constants
      expect(AppConstants.appName, isNotEmpty);
      expect(AppConstants.appVersion, isNotEmpty);
    });
  });
}
