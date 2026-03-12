import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';
import '../config/appwrite_config.dart';

/// Service để quản lý tất cả Appwrite operations
class AppwriteService {
  /// Kiểm tra xem Appwrite client đã được khởi tạo chưa
  static bool get isInitialized => isAppwriteInitialized();

  /// Kiểm tra xem user đã authenticated chưa
  static Future<bool> isAuthenticated() async {
    try {
      if (!isInitialized) return false;
      final session = await getAppwriteAccount().getSession(sessionId: 'current');
      return session != null;
    } catch (e) {
      debugPrint('Error checking authentication: $e');
      return false;
    }
  }

  /// Lấy current authenticated user
  static Future<models.User?> getCurrentUser() async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      return await getAppwriteAccount().get();
    } on AppwriteException catch (e) {
      if (e.code == 'user_unauthorized' || e.code == 'unauthorized') {
        // User not authenticated
        return null;
      }
      debugPrint('Error getting current user: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error getting current user: $e');
      rethrow;
    }
  }

  /// Create a new document in a collection
  static Future<models.Document> createDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      return await getAppwriteDatabases().createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: data,
      );
    } on AppwriteException catch (e) {
      debugPrint('Appwrite error creating document: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error creating document: $e');
      rethrow;
    }
  }

  /// Get a document from a collection
  static Future<models.Document> getDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
  }) async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      return await getAppwriteDatabases().getDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );
    } on AppwriteException catch (e) {
      debugPrint('Appwrite error getting document: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error getting document: $e');
      rethrow;
    }
  }

  /// Update a document
  static Future<models.Document> updateDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      return await getAppwriteDatabases().updateDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: data,
      );
    } on AppwriteException catch (e) {
      debugPrint('Appwrite error updating document: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error updating document: $e');
      rethrow;
    }
  }

  /// Delete a document
  static Future<void> deleteDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
  }) async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      await getAppwriteDatabases().deleteDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );
    } on AppwriteException catch (e) {
      debugPrint('Appwrite error deleting document: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error deleting document: $e');
      rethrow;
    }
  }

  /// List documents from a collection with optional queries
  static Future<models.DocumentList> listDocuments({
    required String databaseId,
    required String collectionId,
    List<String>? queries,
  }) async {
    try {
      if (!isInitialized) {
        throw Exception('Appwrite not initialized');
      }
      return await getAppwriteDatabases().listDocuments(
        databaseId: databaseId,
        collectionId: collectionId,
        queries: queries ?? [],
      );
    } on AppwriteException catch (e) {
      debugPrint('Appwrite error listing documents: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error listing documents: $e');
      rethrow;
    }
  }

  /// Debug: Print Appwrite status
  static void debugPrintStatus() {
    debugPrint('=== Appwrite Status ===');
    debugPrint('Initialized: $isInitialized');
    debugPrint('========================');
  }
}
