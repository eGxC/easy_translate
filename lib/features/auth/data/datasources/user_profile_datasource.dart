import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/foundation.dart';
import '../../../../core/services/appwrite_service.dart';
import '../../../../core/errors/exceptions.dart';

/// Data model for user profile information
class UserProfileData {
  final String? name;
  final String? email;
  final String? avatar;
  final String? bio;
  final bool isPremium;
  final DateTime? premiumExpiryDate;

  UserProfileData({
    this.name,
    this.email,
    this.avatar,
    this.bio,
    this.isPremium = false,
    this.premiumExpiryDate,
  });

  /// Convert to JSON for Appwrite database
  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'avatar': avatar,
    'bio': bio,
    'isPremium': isPremium,
    'premiumExpiryDate': premiumExpiryDate?.toIso8601String(),
  };
}

/// Model for user profile from database
class UserProfileModel {
  final String id;
  final String? name;
  final String? email;
  final String? avatar;
  final String? bio;
  final bool isPremium;
  final DateTime? premiumExpiryDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserProfileModel({
    required this.id,
    this.name,
    this.email,
    this.avatar,
    this.bio,
    this.isPremium = false,
    this.premiumExpiryDate,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from Appwrite document
  factory UserProfileModel.fromDocument(models.Document doc) {
    return UserProfileModel(
      id: doc.$id,
      name: doc.data['name'] as String?,
      email: doc.data['email'] as String?,
      avatar: doc.data['avatar'] as String?,
      bio: doc.data['bio'] as String?,
      isPremium: doc.data['isPremium'] as bool? ?? false,
      premiumExpiryDate: doc.data['premiumExpiryDate'] != null
          ? DateTime.parse(doc.data['premiumExpiryDate'] as String)
          : null,
      createdAt: DateTime.parse(doc.data['createdAt'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: doc.data['updatedAt'] != null
          ? DateTime.parse(doc.data['updatedAt'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'avatar': avatar,
    'bio': bio,
    'isPremium': isPremium,
    'premiumExpiryDate': premiumExpiryDate?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

/// Abstract datasource for user profile operations
abstract class UserProfileDataSource {
  /// Create a new user profile
  Future<UserProfileModel> createProfile(String userId, UserProfileData data);

  /// Get user profile by ID
  Future<UserProfileModel?> getProfile(String userId);

  /// Update existing user profile
  Future<UserProfileModel> updateProfile(String userId, UserProfileData data);

  /// Delete user profile
  Future<void> deleteProfile(String userId);
}

/// Implementation of UserProfileDataSource using Appwrite
class UserProfileDataSourceImpl implements UserProfileDataSource {
  static const String databaseId = 'default';
  static const String collectionId = 'users';

  @override
  Future<UserProfileModel> createProfile(String userId, UserProfileData data) async {
    try {
      final document = await AppwriteService.createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: userId,
        data: {
          'name': data.name,
          'email': data.email,
          'avatar': data.avatar,
          'bio': data.bio,
          'isPremium': data.isPremium,
          'premiumExpiryDate': data.premiumExpiryDate?.toIso8601String(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      );

      debugPrint('✅ User profile created for $userId');
      return UserProfileModel.fromDocument(document);
    } on AppwriteException catch (e) {
      throw Exception('Failed to create user profile: ${e.message}');
    }
  }

  @override
  Future<UserProfileModel?> getProfile(String userId) async {
    try {
      final document = await AppwriteService.getDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: userId,
      );
      return UserProfileModel.fromDocument(document);
    } on AppwriteException catch (e) {
      if (e.code == 'document_not_found') {
        debugPrint('ℹ️  User profile not found for $userId');
        return null;
      }
      throw Exception('Failed to get user profile: ${e.message}');
    }
  }

  @override
  Future<UserProfileModel> updateProfile(String userId, UserProfileData data) async {
    try {
      final document = await AppwriteService.updateDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: userId,
        data: {
          if (data.name != null) 'name': data.name,
          if (data.avatar != null) 'avatar': data.avatar,
          if (data.bio != null) 'bio': data.bio,
          if (data.isPremium) 'isPremium': data.isPremium,
          if (data.premiumExpiryDate != null) 'premiumExpiryDate': data.premiumExpiryDate?.toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );

      debugPrint('✅ User profile updated for $userId');
      return UserProfileModel.fromDocument(document);
    } on AppwriteException catch (e) {
      throw Exception('Failed to update user profile: ${e.message}');
    }
  }

  @override
  Future<void> deleteProfile(String userId) async {
    try {
      await AppwriteService.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: userId,
      );
      debugPrint('✅ User profile deleted for $userId');
    } on AppwriteException catch (e) {
      throw Exception('Failed to delete user profile: ${e.message}');
    }
  }
}
