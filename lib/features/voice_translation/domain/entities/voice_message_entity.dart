import 'package:equatable/equatable.dart';

/// Voice message entity representing a single message in the conversation
/// Can be either user message or assistant response
class VoiceMessage extends Equatable {
  final String id;
  final bool isUser;
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final DateTime timestamp;
  final bool isTyping;
  final String? avatarUrl;

  const VoiceMessage({
    required this.id,
    required this.isUser,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.timestamp,
    this.isTyping = false,
    this.avatarUrl,
  });

  VoiceMessage copyWith({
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
    return VoiceMessage(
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

  @override
  List<Object?> get props => [
        id,
        isUser,
        sourceText,
        translatedText,
        sourceLanguage,
        targetLanguage,
        timestamp,
        isTyping,
        avatarUrl,
      ];
}
