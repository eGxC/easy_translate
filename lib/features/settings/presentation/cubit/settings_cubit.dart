import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../data/datasources/settings_local_datasource.dart';
import '../../domain/entities/settings_entity.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsLocalDataSource _dataSource;

  SettingsCubit(this._dataSource)
      : super(const SettingsState(
          settings: SettingsEntity(),
          isLoading: false,
        ));

  Future<void> loadSettings() async {
    emit(state.copyWith(isLoading: true));
    try {
      final settings = await _dataSource.getSettings();
      emit(SettingsState(settings: settings, isLoading: false));
    } catch (e) {
      debugPrint('❌ Failed to load settings: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> updateAppLanguage(String language) async {
    try {
      await _dataSource.setAppLanguage(language);
      emit(state.copyWith(
        settings: state.settings.copyWith(appLanguage: language),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update app language: $e');
    }
  }

  Future<void> updateThemeMode(String mode) async {
    try {
      await _dataSource.setThemeMode(mode);
      emit(state.copyWith(
        settings: state.settings.copyWith(themeMode: mode),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update theme mode: $e');
    }
  }

  Future<void> updateTranslationService(String service) async {
    try {
      await _dataSource.setTranslationService(service);
      emit(state.copyWith(
        settings: state.settings.copyWith(translationService: service),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update translation service: $e');
    }
  }

  Future<void> toggleAutoDeleteHistory(bool enabled) async {
    try {
      await _dataSource.setAutoDeleteHistory(enabled);
      emit(state.copyWith(
        settings: state.settings.copyWith(autoDeleteHistory: enabled),
      ));
    } catch (e) {
      debugPrint('❌ Failed to toggle auto delete history: $e');
    }
  }

  Future<void> updateAutoDeleteAfterDays(int days) async {
    try {
      await _dataSource.setAutoDeleteAfterDays(days);
      emit(state.copyWith(
        settings: state.settings.copyWith(autoDeleteAfterDays: days),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update auto delete days: $e');
    }
  }

  Future<void> toggleOfflineMode(bool enabled) async {
    try {
      await _dataSource.setOfflineMode(enabled);
      emit(state.copyWith(
        settings: state.settings.copyWith(offlineMode: enabled),
      ));
    } catch (e) {
      debugPrint('❌ Failed to toggle offline mode: $e');
    }
  }

  Future<void> updateSpeechRate(double rate) async {
    try {
      await _dataSource.setSpeechRate(rate);
      emit(state.copyWith(
        settings: state.settings.copyWith(speechRate: rate),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update speech rate: $e');
    }
  }

  Future<void> updateFontSize(double size) async {
    try {
      await _dataSource.setFontSize(size);
      emit(state.copyWith(
        settings: state.settings.copyWith(fontSize: size),
      ));
    } catch (e) {
      debugPrint('❌ Failed to update font size: $e');
    }
  }
}
