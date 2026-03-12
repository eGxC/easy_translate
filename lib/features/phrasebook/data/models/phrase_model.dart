import '../../domain/entities/phrase.dart';

class PhraseModel extends Phrase {
  const PhraseModel({
    required super.id,
    required super.sourceText,
    required super.translatedText,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.categoryId,
    required super.timestamp,
    super.isFavorite,
  });

  factory PhraseModel.fromJson(Map<String, dynamic> json) {
    return PhraseModel(
      id: json['id'] as String,
      sourceText: json['sourceText'] as String,
      translatedText: json['translatedText'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      categoryId: json['categoryId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceText': sourceText,
      'translatedText': translatedText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'categoryId': categoryId,
      'timestamp': timestamp.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory PhraseModel.fromEntity(Phrase phrase) {
    return PhraseModel(
      id: phrase.id,
      sourceText: phrase.sourceText,
      translatedText: phrase.translatedText,
      sourceLanguage: phrase.sourceLanguage,
      targetLanguage: phrase.targetLanguage,
      categoryId: phrase.categoryId,
      timestamp: phrase.timestamp,
      isFavorite: phrase.isFavorite,
    );
  }

  Phrase toEntity() {
    return Phrase(
      id: id,
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      categoryId: categoryId,
      timestamp: timestamp,
      isFavorite: isFavorite,
    );
  }
}
