import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';
import '../../../../core/services/appwrite_service.dart';

/// Data model for user preferences
class PreferencesData {
  final String language;
  final String theme;
  final bool notificationsEnabled;
  final double speechRate;
  final double fontSize;

  PreferencesData({
    this.language = 'en',
    this.theme = 'dark',
    this.notificationsEnabled = true,
    this.speechRate = 1.0,
    this.fontSize = 16.0,
  });

  /// Convert to JSON for Appwrite database
  Map<String, dynamic> toJson() => {
    'language': language,
    'theme': theme,
    'notificationsEnabled': notificationsEnabled,
    'speechRate': speechRate,
    'fontSize': fontSize,
  };

  /// Create from Appwrite document
  factory PreferencesData.fromDocument(models.Document doc) {
    return PreferencesData(
      language: doc.data['language'] as String? ?? 'en',
      theme: doc.data['theme'] as String? ?? 'dark',
      notificationsEnabled: doc.data['notificationsEnabled'] as bool? ?? true,
      speechRate: (doc.data['speechRate'] as num? ?? 1.0).toDouble(),
      fontSize: (doc.data['fontSize'] as num? ?? 16.0).toDouble(),
    );
  }
}

/// Abstract datasource for user preferences
abstract class UserPreferencesDataSource {
  /// Save user preferences
  Future<void> savePreferences(String userId, PreferencesData data);

  /// Get user preferences
  Future<PreferencesData> getPreferences(String userId);
}

/// Implementation of UserPreferencesDataSource using Appwrite
class UserPreferencesDataSourceImpl implements UserPreferencesDataSource {
  static const String databaseId = 'default';
  static const String collectionId = 'user_preferences';

  @override
  Future<void> savePreferences(String userId, PreferencesData data) async {
    try {
      // Try to update first
      try {
        await AppwriteService.updateDocument(
          databaseId: databaseId,
          collectionId: collectionId,
          documentId: userId,
          data: {
            'language': data.language,
            'theme': data.theme,
            'notificationsEnabled': data.notificationsEnabled,
            'speechRate': data.speechRate,
            'fontSize': data.fontSize,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        );
      } on AppwriteException catch (e) {
        // If document doesn't exist, create it
        if (e.code == 'document_not_found') {
          await AppwriteService.createDocument(
            databaseId: databaseId,
            collectionId: collectionId,
            documentId: userId,
            data: {
              'language': data.language,
              'theme': data.theme,
              'notificationsEnabled': data.notificationsEnabled,
              'speechRate': data.speechRate,
              'fontSize': data.fontSize,
              'createdAt': DateTime.now().toIso8601String(),
            },
          );
        } else {
          rethrow;
        }
      }

      debugPrint('✅ User preferences saved for $userId');
    } on AppwriteException catch (e) {
      throw Exception('Failed to save user preferences: ${e.message}');
    }
  }

  @override
  Future<PreferencesData> getPreferences(String userId) async {
    try {
      final document = await AppwriteService.getDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: userId,
      );
      debugPrint('✅ User preferences retrieved for $userId');
      return PreferencesData.fromDocument(document);
    } on AppwriteException catch (e) {
      if (e.code == 'document_not_found') {
        debugPrint('ℹ️  No preferences found for $userId, returning defaults');
        // Return default preferences
        return PreferencesData();
      }
      throw Exception('Failed to get user preferences: ${e.message}');
    }
  }
}
