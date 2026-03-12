import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../text_translation/data/datasources/translation_local_datasource.dart';
import '../../../text_translation/data/models/translation_model.dart';
import '../../domain/entities/translation_history_entity.dart';

abstract class HistoryLocalDataSource {
  Future<List<TranslationHistory>> getHistory();
  Future<TranslationHistory> toggleFavorite(String id);
  Future<void> deleteTranslation(String id);
  Future<void> clearHistory();
  Future<List<TranslationHistory>> searchHistory(String query);
}

@Injectable(as: HistoryLocalDataSource)
class HistoryLocalDataSourceImpl implements HistoryLocalDataSource {
  final TranslationLocalDataSource translationLocalDataSource;

  HistoryLocalDataSourceImpl(this.translationLocalDataSource);

  @override
  Future<List<TranslationHistory>> getHistory() async {
    try {
      final translations = await translationLocalDataSource.getHistory();
      return translations.map((t) => _toEntity(t)).toList();
    } catch (e) {
      throw CacheException('Failed to load history: ${e.toString()}');
    }
  }

  @override
  Future<TranslationHistory> toggleFavorite(String id) async {
    try {
      final translation = await translationLocalDataSource.toggleFavorite(id);
      return _toEntity(translation);
    } catch (e) {
      throw CacheException('Failed to toggle favorite: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTranslation(String id) async {
    try {
      await translationLocalDataSource.deleteTranslation(id);
    } catch (e) {
      throw CacheException('Failed to delete translation: ${e.toString()}');
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      await translationLocalDataSource.clearHistory();
    } catch (e) {
      throw CacheException('Failed to clear history: ${e.toString()}');
    }
  }

  @override
  Future<List<TranslationHistory>> searchHistory(String query) async {
    try {
      final translations = await translationLocalDataSource.getHistory();
      final lowercaseQuery = query.toLowerCase();

      final filtered = translations.where((translation) {
        return translation.sourceText.toLowerCase().contains(lowercaseQuery) ||
            translation.translatedText.toLowerCase().contains(lowercaseQuery);
      }).toList();

      return filtered.map((t) => _toEntity(t)).toList();
    } catch (e) {
      throw CacheException('Failed to search history: ${e.toString()}');
    }
  }

  TranslationHistory _toEntity(TranslationModel model) {
    return TranslationHistory(
      id: model.id,
      sourceText: model.sourceText,
      translatedText: model.translatedText,
      sourceLanguage: model.sourceLanguage,
      targetLanguage: model.targetLanguage,
      timestamp: model.timestamp,
      isFavorite: model.isFavorite,
    );
  }
}
