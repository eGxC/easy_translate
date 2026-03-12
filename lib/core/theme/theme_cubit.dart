import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:equatable/equatable.dart';

class ThemeState extends Equatable {
  final ThemeMode themeMode;

  const ThemeState(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}

class ThemeCubit extends Cubit<ThemeState> {
  final SharedPreferences _prefs;
  static const String _keyThemeMode = 'theme_mode';

  ThemeCubit(this._prefs)
      : super(ThemeState(_loadInitialTheme(_prefs)));

  static ThemeMode _loadInitialTheme(SharedPreferences prefs) {
    final mode = prefs.getString(_keyThemeMode) ?? 'dark';
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  Future<void> setThemeMode(String mode) async {
    try {
      await _prefs.setString(_keyThemeMode, mode);

      ThemeMode themeMode;
      switch (mode) {
        case 'light':
          themeMode = ThemeMode.light;
          break;
        case 'system':
          themeMode = ThemeMode.system;
          break;
        case 'dark':
        default:
          themeMode = ThemeMode.dark;
      }

      emit(ThemeState(themeMode));
    } catch (e) {
      rethrow;
    }
  }

  String getCurrentThemeName() {
    switch (state.themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.dark:
      default:
        return 'dark';
    }
  }
}
