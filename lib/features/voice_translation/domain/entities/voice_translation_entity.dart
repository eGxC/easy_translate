import 'package:equatable/equatable.dart';
import 'voice_message_entity.dart';

/// Voice translation conversation entity
/// Represents a complete voice translation session with all messages
class VoiceTranslation extends Equatable {
  final String id;
  final String sourceLanguage;
  final String targetLanguage;
  final List<VoiceMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VoiceTranslation({
    required this.id,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  VoiceTranslation copyWith({
    String? id,
    String? sourceLanguage,
    String? targetLanguage,
    List<VoiceMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VoiceTranslation(
      id: id ?? this.id,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sourceLanguage,
        targetLanguage,
        messages,
        createdAt,
        updatedAt,
      ];
}
