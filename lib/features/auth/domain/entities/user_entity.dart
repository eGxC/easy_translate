import 'package:equatable/equatable.dart';

enum AuthProvider {
  google,
  facebook,
  apple,
  email,
  anonymous,
}

class UserEntity extends Equatable {
  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final AuthProvider provider;
  final bool isPremium;
  final DateTime? premiumExpiryDate;
  final String? deviceId;

  // NEW FIELDS for extended user profile
  final String? bio;
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserEntity({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.provider,
    this.isPremium = false,
    this.premiumExpiryDate,
    this.deviceId,
    this.bio,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAnonymous => provider == AuthProvider.anonymous;

  bool get hasActivePremium {
    if (!isPremium) return false;
    if (premiumExpiryDate == null) return true; // Lifetime premium
    return premiumExpiryDate!.isAfter(DateTime.now());
  }

  UserEntity copyWith({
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
    return UserEntity(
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

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        provider,
        isPremium,
        premiumExpiryDate,
        deviceId,
        bio,
        avatarUrl,
        createdAt,
        updatedAt,
      ];
}
