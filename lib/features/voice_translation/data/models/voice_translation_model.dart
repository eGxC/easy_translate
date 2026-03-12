import '../../domain/entities/voice_translation_entity.dart';
import 'voice_message_model.dart';

class VoiceTranslationModel extends VoiceTranslation {
  const VoiceTranslationModel({
    required super.id,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.messages,
    required super.createdAt,
    required super.updatedAt,
  });

  factory VoiceTranslationModel.fromEntity(VoiceTranslation translation) {
    return VoiceTranslationModel(
      id: translation.id,
      sourceLanguage: translation.sourceLanguage,
      targetLanguage: translation.targetLanguage,
      messages: translation.messages,
      createdAt: translation.createdAt,
      updatedAt: translation.updatedAt,
    );
  }

  factory VoiceTranslationModel.fromJson(Map<String, dynamic> json) {
    return VoiceTranslationModel(
      id: json['id'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      messages: (json['messages'] as List<dynamic>)
          .map((m) => VoiceMessageModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'messages': messages
          .map((m) => VoiceMessageModel.fromEntity(m).toJson())
          .toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  VoiceTranslationModel copyWith({
    String? id,
    String? sourceLanguage,
    String? targetLanguage,
    List? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VoiceTranslationModel(
      id: id ?? this.id,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
