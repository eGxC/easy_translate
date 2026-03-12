import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/phrase_model.dart';

abstract class PhrasebookLocalDataSource {
  Future<List<PhraseModel>> getPhrases();
  Future<void> savePhrase(PhraseModel phrase);
  Future<void> deletePhrase(String id);
  Future<PhraseModel> toggleFavorite(String id);
  Future<void> clearAll();
}

class PhrasebookLocalDataSourceImpl implements PhrasebookLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String phrasebookKey = 'phrasebook_data';

  PhrasebookLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<PhraseModel>> getPhrases() async {
    try {
      final jsonString = sharedPreferences.getString(phrasebookKey);
      if (jsonString == null || jsonString.isEmpty) {
        // Return seed data on first load
        return _getSeedData();
      }

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => PhraseModel.fromJson(json)).toList();
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> savePhrase(PhraseModel phrase) async {
    try {
      final phrases = await getPhrases();
      phrases.add(phrase);
      await _savePhrases(phrases);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> deletePhrase(String id) async {
    try {
      final phrases = await getPhrases();
      phrases.removeWhere((phrase) => phrase.id == id);
      await _savePhrases(phrases);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<PhraseModel> toggleFavorite(String id) async {
    try {
      final phrases = await getPhrases();
      final index = phrases.indexWhere((phrase) => phrase.id == id);

      if (index == -1) {
        throw CacheException('Phrase not found');
      }

      final phrase = phrases[index];
      final updatedPhrase = PhraseModel(
        id: phrase.id,
        sourceText: phrase.sourceText,
        translatedText: phrase.translatedText,
        sourceLanguage: phrase.sourceLanguage,
        targetLanguage: phrase.targetLanguage,
        categoryId: phrase.categoryId,
        timestamp: phrase.timestamp,
        isFavorite: !phrase.isFavorite,
      );

      phrases[index] = updatedPhrase;
      await _savePhrases(phrases);

      return updatedPhrase;
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await sharedPreferences.remove(phrasebookKey);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  Future<void> _savePhrases(List<PhraseModel> phrases) async {
    final jsonList = phrases.map((phrase) => phrase.toJson()).toList();
    final jsonString = json.encode(jsonList);
    await sharedPreferences.setString(phrasebookKey, jsonString);
  }

  List<PhraseModel> _getSeedData() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    return [
      PhraseModel(
        id: '1',
        sourceText: 'Where is the nearest subway station?',
        translatedText: 'Ga tàu điện ngầm gần nhất ở đâu?',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
        categoryId: 'travel',
        timestamp: now,
        isFavorite: false,
      ),
      PhraseModel(
        id: '2',
        sourceText: 'Thank you very much for your help',
        translatedText: 'Cảm ơn bạn rất nhiều vì đã giúp đỡ',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
        categoryId: 'favorite',
        timestamp: now,
        isFavorite: true,
      ),
      PhraseModel(
        id: '3',
        sourceText: 'Can I have the bill, please?',
        translatedText: 'Cho tôi xin hóa đơn được không?',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
        categoryId: 'travel',
        timestamp: yesterday,
        isFavorite: false,
      ),
      PhraseModel(
        id: '4',
        sourceText: 'I don\'t understand',
        translatedText: 'Tôi không hiểu',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
        categoryId: 'work',
        timestamp: yesterday,
        isFavorite: false,
      ),
      PhraseModel(
        id: '5',
        sourceText: 'How much is this?',
        translatedText: 'Cái này bao nhiêu tiền?',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
        categoryId: 'travel',
        timestamp: yesterday,
        isFavorite: false,
      ),
    ];
  }
}
