import '../../domain/entities/user_entity.dart';
import 'package:appwrite/models.dart' as models;

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.email,
    super.displayName,
    super.photoUrl,
    required super.provider,
    super.isPremium = false,
    super.premiumExpiryDate,
    super.deviceId,
    super.bio,
    super.avatarUrl,
    super.createdAt,
    super.updatedAt,
  });

  /// Create UserModel from Appwrite User
  factory UserModel.fromAppwriteUser(models.User user, {AuthProvider? provider}) {
    return UserModel(
      id: user.$id,
      email: user.email,
      displayName: user.name.isNotEmpty ? user.name : null,
      photoUrl: null,
      provider: provider ?? AuthProvider.email,
      isPremium: false,
      premiumExpiryDate: null,
    );
  }

  /// Create anonymous UserModel with device ID
  factory UserModel.anonymous(String deviceId) {
    return UserModel(
      id: deviceId,
      provider: AuthProvider.anonymous,
      deviceId: deviceId,
      isPremium: false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'provider': provider.name,
      'isPremium': isPremium,
      'premiumExpiryDate': premiumExpiryDate?.toIso8601String(),
      'deviceId': deviceId,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      provider: AuthProvider.values.firstWhere(
        (e) => e.name == json['provider'],
        orElse: () => AuthProvider.anonymous,
      ),
      isPremium: json['isPremium'] as bool? ?? false,
      premiumExpiryDate: json['premiumExpiryDate'] != null
          ? DateTime.parse(json['premiumExpiryDate'] as String)
          : null,
      deviceId: json['deviceId'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  /// Copy with method
  @override
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    AuthProvider? provider,
    bool? isPremium,
    DateTime? premiumExpiryDate,
    String? deviceId,
    String? bio,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      provider: provider ?? this.provider,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiryDate: premiumExpiryDate ?? this.premiumExpiryDate,
      deviceId: deviceId ?? this.deviceId,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
