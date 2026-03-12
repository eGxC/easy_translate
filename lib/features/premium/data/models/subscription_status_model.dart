import '../../domain/entities/subscription_status_entity.dart';

/// Subscription Status Model
/// Extends SubscriptionStatusEntity with data layer functionality
class SubscriptionStatusModel extends SubscriptionStatusEntity {
  const SubscriptionStatusModel({
    super.isPremium,
    super.activeProductId,
    super.subscriptionType,
    super.expirationDate,
    super.isAutoRenewEnabled,
    super.isInGracePeriod,
    super.isInTrialPeriod,
    super.purchaseDate,
    super.platform,
  });

  /// Create from Entity
  factory SubscriptionStatusModel.fromEntity(SubscriptionStatusEntity entity) {
    return SubscriptionStatusModel(
      isPremium: entity.isPremium,
      activeProductId: entity.activeProductId,
      subscriptionType: entity.subscriptionType,
      expirationDate: entity.expirationDate,
      isAutoRenewEnabled: entity.isAutoRenewEnabled,
      isInGracePeriod: entity.isInGracePeriod,
      isInTrialPeriod: entity.isInTrialPeriod,
      purchaseDate: entity.purchaseDate,
      platform: entity.platform,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'isPremium': isPremium,
      'activeProductId': activeProductId,
      'subscriptionType': subscriptionType,
      'expirationDate': expirationDate?.toIso8601String(),
      'isAutoRenewEnabled': isAutoRenewEnabled,
      'isInGracePeriod': isInGracePeriod,
      'isInTrialPeriod': isInTrialPeriod,
      'purchaseDate': purchaseDate?.toIso8601String(),
      'platform': platform,
    };
  }

  /// Create from JSON
  factory SubscriptionStatusModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatusModel(
      isPremium: json['isPremium'] as bool? ?? false,
      activeProductId: json['activeProductId'] as String?,
      subscriptionType: json['subscriptionType'] as String?,
      expirationDate: json['expirationDate'] != null
          ? DateTime.parse(json['expirationDate'] as String)
          : null,
      isAutoRenewEnabled: json['isAutoRenewEnabled'] as bool? ?? false,
      isInGracePeriod: json['isInGracePeriod'] as bool? ?? false,
      isInTrialPeriod: json['isInTrialPeriod'] as bool? ?? false,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'] as String)
          : null,
      platform: json['platform'] as String?,
    );
  }

  @override
  SubscriptionStatusModel copyWith({
    bool? isPremium,
    String? activeProductId,
    String? subscriptionType,
    DateTime? expirationDate,
    bool? isAutoRenewEnabled,
    bool? isInGracePeriod,
    bool? isInTrialPeriod,
    DateTime? purchaseDate,
    String? platform,
  }) {
    return SubscriptionStatusModel(
      isPremium: isPremium ?? this.isPremium,
      activeProductId: activeProductId ?? this.activeProductId,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      expirationDate: expirationDate ?? this.expirationDate,
      isAutoRenewEnabled: isAutoRenewEnabled ?? this.isAutoRenewEnabled,
      isInGracePeriod: isInGracePeriod ?? this.isInGracePeriod,
      isInTrialPeriod: isInTrialPeriod ?? this.isInTrialPeriod,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      platform: platform ?? this.platform,
    );
  }
}
