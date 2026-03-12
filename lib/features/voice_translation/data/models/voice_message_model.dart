import '../../domain/entities/voice_message_entity.dart';

class VoiceMessageModel extends VoiceMessage {
  const VoiceMessageModel({
    required super.id,
    required super.isUser,
    required super.sourceText,
    required super.translatedText,
    required super.sourceLanguage,
    required super.targetLanguage,
    required super.timestamp,
    super.isTyping,
    super.avatarUrl,
  });

  factory VoiceMessageModel.fromEntity(VoiceMessage message) {
    return VoiceMessageModel(
      id: message.id,
      isUser: message.isUser,
      sourceText: message.sourceText,
      translatedText: message.translatedText,
      sourceLanguage: message.sourceLanguage,
      targetLanguage: message.targetLanguage,
      timestamp: message.timestamp,
      isTyping: message.isTyping,
      avatarUrl: message.avatarUrl,
    );
  }

  factory VoiceMessageModel.fromJson(Map<String, dynamic> json) {
    return VoiceMessageModel(
      id: json['id'] as String,
      isUser: json['isUser'] as bool,
      sourceText: json['sourceText'] as String,
      translatedText: json['translatedText'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isTyping: json['isTyping'] as bool? ?? false,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'isUser': isUser,
      'sourceText': sourceText,
      'translatedText': translatedText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'timestamp': timestamp.toIso8601String(),
      'isTyping': isTyping,
      'avatarUrl': avatarUrl,
    };
  }

  @override
  VoiceMessageModel copyWith({
    String? id,
    bool? isUser,
    String? sourceText,
    String? translatedText,
    String? sourceLanguage,
    String? targetLanguage,
    DateTime? timestamp,
    bool? isTyping,
    String? avatarUrl,
  }) {
    return VoiceMessageModel(
      id: id ?? this.id,
      isUser: isUser ?? this.isUser,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      timestamp: timestamp ?? this.timestamp,
      isTyping: isTyping ?? this.isTyping,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
