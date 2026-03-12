import 'package:equatable/equatable.dart';

/// Subscription Status Entity
/// Represents the user's current subscription status
class SubscriptionStatusEntity extends Equatable {
  /// Whether the user has an active premium subscription
  final bool isPremium;

  /// Product ID of the active subscription (if any)
  final String? activeProductId;

  /// Subscription type (monthly, yearly, lifetime)
  final String? subscriptionType;

  /// Expiration date (null for lifetime or if not premium)
  final DateTime? expirationDate;

  /// Whether auto-renewal is enabled (for subscriptions)
  final bool isAutoRenewEnabled;

  /// Whether the subscription is in grace period
  final bool isInGracePeriod;

  /// Whether the subscription is in trial period
  final bool isInTrialPeriod;

  /// Purchase date
  final DateTime? purchaseDate;

  /// Platform where the subscription was purchased (ios, android)
  final String? platform;

  const SubscriptionStatusEntity({
    this.isPremium = false,
    this.activeProductId,
    this.subscriptionType,
    this.expirationDate,
    this.isAutoRenewEnabled = false,
    this.isInGracePeriod = false,
    this.isInTrialPeriod = false,
    this.purchaseDate,
    this.platform,
  });

  /// Check if subscription is expired
  bool get isExpired {
    if (expirationDate == null) return false;
    return DateTime.now().isAfter(expirationDate!);
  }

  /// Check if subscription will expire soon (within 7 days)
  bool get isExpiringSoon {
    if (expirationDate == null) return false;
    final daysUntilExpiration = expirationDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiration > 0 && daysUntilExpiration <= 7;
  }

  /// Get days until expiration
  int get daysUntilExpiration {
    if (expirationDate == null) return 0;
    return expirationDate!.difference(DateTime.now()).inDays;
  }

  SubscriptionStatusEntity copyWith({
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
    return SubscriptionStatusEntity(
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

  @override
  List<Object?> get props => [
        isPremium,
        activeProductId,
        subscriptionType,
        expirationDate,
        isAutoRenewEnabled,
        isInGracePeriod,
        isInTrialPeriod,
        purchaseDate,
        platform,
      ];
}
