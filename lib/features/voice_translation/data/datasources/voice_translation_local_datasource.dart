import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/voice_message_model.dart';
import '../models/voice_translation_model.dart';

abstract class VoiceTranslationLocalDataSource {
  Future<List<VoiceTranslationModel>> getConversationHistory({int? limit, int? offset});
  Future<List<VoiceMessageModel>> getConversationMessages({required String conversationId});
  Future<VoiceMessageModel> saveMessage({
    required String conversationId,
    required VoiceMessageModel message,
  });
  Future<VoiceTranslationModel> saveConversation(VoiceTranslationModel conversation);
  Future<void> deleteConversation(String conversationId);
  Future<void> clearHistory();
}

@Injectable(as: VoiceTranslationLocalDataSource)
class VoiceTranslationLocalDataSourceImpl implements VoiceTranslationLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String conversationsKey = 'voice_translation_conversations';

  VoiceTranslationLocalDataSourceImpl(this.sharedPreferences);

  Future<List<VoiceTranslationModel>> _getAll() async {
    try {
      final jsonString = sharedPreferences.getString(conversationsKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((item) => VoiceTranslationModel.fromJson(item))
          .toList();
    } catch (e) {
      throw CacheException('Failed to load conversation history: ${e.toString()}');
    }
  }

  Future<void> _saveAll(List<VoiceTranslationModel> conversations) async {
    try {
      final jsonList = conversations.map((c) => c.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await sharedPreferences.setString(conversationsKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to save conversation history: ${e.toString()}');
    }
  }

  @override
  Future<List<VoiceTranslationModel>> getConversationHistory({
    int? limit,
    int? offset,
  }) async {
    final conversations = await _getAll();
    conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final start = offset ?? 0;
    final end = limit != null ? start + limit : conversations.length;

    return conversations.sublist(
      start.clamp(0, conversations.length),
      end.clamp(0, conversations.length),
    );
  }

  @override
  Future<List<VoiceMessageModel>> getConversationMessages({
    required String conversationId,
  }) async {
    final conversations = await _getAll();
    final conversation = conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => throw CacheException('Conversation not found'),
    );

    return conversation.messages.map((m) => VoiceMessageModel.fromEntity(m)).toList();
  }

  @override
  Future<VoiceMessageModel> saveMessage({
    required String conversationId,
    required VoiceMessageModel message,
  }) async {
    final conversations = await _getAll();
    final index = conversations.indexWhere((c) => c.id == conversationId);

    if (index == -1) {
      throw CacheException('Conversation not found');
    }

    final conversation = conversations[index];
    final updatedMessages = [...conversation.messages, message];
    final updatedConversation = VoiceTranslationModel.fromEntity(
      conversation.copyWith(
        messages: updatedMessages,
        updatedAt: DateTime.now(),
      ),
    );

    conversations[index] = updatedConversation;
    await _saveAll(conversations);

    return message;
  }

  @override
  Future<VoiceTranslationModel> saveConversation(VoiceTranslationModel conversation) async {
    final conversations = await _getAll();
    final index = conversations.indexWhere((c) => c.id == conversation.id);

    if (index == -1) {
      // New conversation
      conversations.insert(0, conversation);
    } else {
      // Update existing conversation
      conversations[index] = conversation;
    }

    // Keep only last 100 conversations
    if (conversations.length > 100) {
      conversations.removeRange(100, conversations.length);
    }

    await _saveAll(conversations);
    return conversation;
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    final conversations = await _getAll();
    conversations.removeWhere((c) => c.id == conversationId);
    await _saveAll(conversations);
  }

  @override
  Future<void> clearHistory() async {
    await sharedPreferences.remove(conversationsKey);
  }
}
