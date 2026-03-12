import 'package:equatable/equatable.dart';

/// Premium Plan Entity
/// Represents a premium subscription plan (monthly, yearly, or lifetime)
class PremiumPlanEntity extends Equatable {
  /// Unique identifier for the plan (product ID from App Store/Play Store)
  final String productId;

  /// Display name of the plan (e.g., "Monthly", "Yearly", "Lifetime")
  final String name;

  /// Plan description
  final String description;

  /// Formatted price string (e.g., "$9.99", "$79.99")
  final String price;

  /// Raw price value in cents (e.g., 999 for $9.99)
  final int priceAmountMicros;

  /// ISO 4217 currency code (e.g., "USD", "EUR")
  final String priceCurrencyCode;

  /// Duration text (e.g., "/month", "/year", "one-time")
  final String duration;

  /// Plan type (subscription or one-time purchase)
  final PremiumPlanType planType;

  /// Whether this plan is marked as popular
  final bool isPopular;

  /// Savings text (e.g., "Save 33%")
  final String? savings;

  /// Features included in this plan
  final List<String> features;

  const PremiumPlanEntity({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.priceAmountMicros,
    required this.priceCurrencyCode,
    required this.duration,
    required this.planType,
    this.isPopular = false,
    this.savings,
    this.features = const [],
  });

  @override
  List<Object?> get props => [
        productId,
        name,
        description,
        price,
        priceAmountMicros,
        priceCurrencyCode,
        duration,
        planType,
        isPopular,
        savings,
        features,
      ];
}

/// Premium Plan Types
enum PremiumPlanType {
  /// Monthly subscription (auto-renewable)
  monthly,

  /// Yearly subscription (auto-renewable)
  yearly,

  /// Lifetime purchase (one-time payment)
  lifetime,
}
