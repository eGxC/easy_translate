import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/settings_model.dart';

abstract class SettingsLocalDataSource {
  Future<SettingsModel> getSettings();
  Future<void> saveSettings(SettingsModel settings);
  Future<void> setAppLanguage(String language);
  Future<void> setThemeMode(String mode);
  Future<void> setTranslationService(String service);
  Future<void> setAutoDeleteHistory(bool enabled);
  Future<void> setAutoDeleteAfterDays(int days);
  Future<void> setOfflineMode(bool enabled);
  Future<void> setSpeechRate(double rate);
  Future<void> setFontSize(double size);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  static const String _keyAppLanguage = 'app_language';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyTranslationService = 'translation_service';
  static const String _keyAutoDeleteHistory = 'auto_delete_history';
  static const String _keyAutoDeleteDays = 'auto_delete_days';
  static const String _keyOfflineMode = 'offline_mode';
  static const String _keySpeechRate = 'speech_rate';
  static const String _keyFontSize = 'font_size';

  final SharedPreferences _prefs;

  SettingsLocalDataSourceImpl(this._prefs);

  @override
  Future<SettingsModel> getSettings() async {
    try {
      final settings = SettingsModel(
        appLanguage: _prefs.getString(_keyAppLanguage) ?? 'vi',
        themeMode: _prefs.getString(_keyThemeMode) ?? 'dark',
        translationService: _prefs.getString(_keyTranslationService) ?? 'google',
        autoDeleteHistory: _prefs.getBool(_keyAutoDeleteHistory) ?? false,
        autoDeleteAfterDays: _prefs.getInt(_keyAutoDeleteDays) ?? 30,
        offlineMode: _prefs.getBool(_keyOfflineMode) ?? false,
        speechRate: _prefs.getDouble(_keySpeechRate) ?? 1.0,
        fontSize: _prefs.getDouble(_keyFontSize) ?? 16.0,
      );
      debugPrint('✅ Settings loaded from local storage');
      return settings;
    } catch (e) {
      debugPrint('❌ Failed to load settings: $e');
      return const SettingsModel();
    }
  }

  @override
  Future<void> saveSettings(SettingsModel settings) async {
    try {
      await Future.wait([
        _prefs.setString(_keyAppLanguage, settings.appLanguage),
        _prefs.setString(_keyThemeMode, settings.themeMode),
        _prefs.setString(_keyTranslationService, settings.translationService),
        _prefs.setBool(_keyAutoDeleteHistory, settings.autoDeleteHistory),
        _prefs.setInt(_keyAutoDeleteDays, settings.autoDeleteAfterDays),
        _prefs.setBool(_keyOfflineMode, settings.offlineMode),
        _prefs.setDouble(_keySpeechRate, settings.speechRate),
        _prefs.setDouble(_keyFontSize, settings.fontSize),
      ]);
      debugPrint('✅ All settings saved to local storage');
    } catch (e) {
      debugPrint('❌ Failed to save settings: $e');
      rethrow;
    }
  }

  @override
  Future<void> setAppLanguage(String language) async {
    try {
      await _prefs.setString(_keyAppLanguage, language);
      debugPrint('✅ App language changed to: $language');
    } catch (e) {
      debugPrint('❌ Failed to set app language: $e');
      rethrow;
    }
  }

  @override
  Future<void> setThemeMode(String mode) async {
    try {
      await _prefs.setString(_keyThemeMode, mode);
      debugPrint('✅ Theme mode changed to: $mode');
    } catch (e) {
      debugPrint('❌ Failed to set theme mode: $e');
      rethrow;
    }
  }

  @override
  Future<void> setTranslationService(String service) async {
    try {
      await _prefs.setString(_keyTranslationService, service);
      debugPrint('✅ Translation service changed to: $service');
    } catch (e) {
      debugPrint('❌ Failed to set translation service: $e');
      rethrow;
    }
  }

  @override
  Future<void> setAutoDeleteHistory(bool enabled) async {
    try {
      await _prefs.setBool(_keyAutoDeleteHistory, enabled);
      debugPrint('✅ Auto delete history: ${enabled ? 'enabled' : 'disabled'}');
    } catch (e) {
      debugPrint('❌ Failed to set auto delete history: $e');
      rethrow;
    }
  }

  @override
  Future<void> setAutoDeleteAfterDays(int days) async {
    try {
      await _prefs.setInt(_keyAutoDeleteDays, days);
      debugPrint('✅ Auto delete after days changed to: $days');
    } catch (e) {
      debugPrint('❌ Failed to set auto delete days: $e');
      rethrow;
    }
  }

  @override
  Future<void> setOfflineMode(bool enabled) async {
    try {
      await _prefs.setBool(_keyOfflineMode, enabled);
      debugPrint('✅ Offline mode: ${enabled ? 'enabled' : 'disabled'}');
    } catch (e) {
      debugPrint('❌ Failed to set offline mode: $e');
      rethrow;
    }
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    try {
      await _prefs.setDouble(_keySpeechRate, rate);
      debugPrint('✅ Speech rate changed to: $rate');
    } catch (e) {
      debugPrint('❌ Failed to set speech rate: $e');
      rethrow;
    }
  }

  @override
  Future<void> setFontSize(double size) async {
    try {
      await _prefs.setDouble(_keyFontSize, size);
      debugPrint('✅ Font size changed to: $size');
    } catch (e) {
      debugPrint('❌ Failed to set font size: $e');
      rethrow;
    }
  }
}
