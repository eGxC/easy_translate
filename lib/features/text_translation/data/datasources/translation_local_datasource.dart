import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../core/errors/exceptions.dart';
import '../models/translation_model.dart';

abstract class TranslationLocalDataSource {
  Future<List<TranslationModel>> getHistory({int? limit, int? offset});
  Future<void> saveTranslation(TranslationModel translation);
  Future<void> deleteTranslation(String id);
  Future<void> clearHistory();
  Future<TranslationModel> toggleFavorite(String id);
}

@Injectable(as: TranslationLocalDataSource)
class TranslationLocalDataSourceImpl implements TranslationLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String historyKey = 'translation_history';

  TranslationLocalDataSourceImpl(this.sharedPreferences);

  Future<List<TranslationModel>> _getAll() async {
    try {
      final jsonString = sharedPreferences.getString(historyKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((item) => TranslationModel.fromJson(item))
          .toList();
    } catch (e) {
      throw CacheException('Failed to load history: ${e.toString()}');
    }
  }

  Future<void> _saveAll(List<TranslationModel> translations) async {
    try {
      final jsonList = translations.map((t) => t.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await sharedPreferences.setString(historyKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to save history: ${e.toString()}');
    }
  }

  @override
  Future<List<TranslationModel>> getHistory({int? limit, int? offset}) async {
    final translations = await _getAll();
    translations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final start = offset ?? 0;
    final end = limit != null ? start + limit : translations.length;

    return translations.sublist(
      start.clamp(0, translations.length),
      end.clamp(0, translations.length),
    );
  }

  @override
  Future<void> saveTranslation(TranslationModel translation) async {
    final translations = await _getAll();
    translations.insert(0, translation);

    // Keep only last 500 translations
    if (translations.length > 500) {
      translations.removeRange(500, translations.length);
    }

    await _saveAll(translations);
  }

  @override
  Future<void> deleteTranslation(String id) async {
    final translations = await _getAll();
    translations.removeWhere((t) => t.id == id);
    await _saveAll(translations);
  }

  @override
  Future<void> clearHistory() async {
    await sharedPreferences.remove(historyKey);
  }

  @override
  Future<TranslationModel> toggleFavorite(String id) async {
    final translations = await _getAll();
    final index = translations.indexWhere((t) => t.id == id);

    if (index == -1) {
      throw CacheException('Translation not found');
    }

    final translation = translations[index];
    final updated = TranslationModel.fromEntity(
      translation.copyWith(isFavorite: !translation.isFavorite),
    );

    translations[index] = updated;
    await _saveAll(translations);

    return updated;
  }
}

@module
abstract class SharedPreferencesModule {
  @preResolve
  @singleton
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}
