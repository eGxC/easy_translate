import 'package:in_app_purchase/in_app_purchase.dart';
import '../../domain/entities/premium_plan_entity.dart';

/// Premium Plan Model
/// Extends PremiumPlanEntity with data layer functionality
class PremiumPlanModel extends PremiumPlanEntity {
  const PremiumPlanModel({
    required super.productId,
    required super.name,
    required super.description,
    required super.price,
    required super.priceAmountMicros,
    required super.priceCurrencyCode,
    required super.duration,
    required super.planType,
    super.isPopular,
    super.savings,
    super.features,
  });

  /// Create from ProductDetails (in_app_purchase package)
  factory PremiumPlanModel.fromProductDetails(ProductDetails productDetails) {
    // Determine plan type from product ID
    final planType = _getPlanTypeFromProductId(productDetails.id);

    // Determine duration text
    final duration = _getDurationText(planType);

    // Determine if popular (yearly plans are usually popular)
    final isPopular = planType == PremiumPlanType.yearly;

    // Calculate savings for yearly plan
    final savings = planType == PremiumPlanType.yearly ? 'Save 33%' : null;

    // Determine name from plan type
    final name = _getNameFromPlanType(planType);

    return PremiumPlanModel(
      productId: productDetails.id,
      name: name,
      description: productDetails.description,
      price: productDetails.price,
      priceAmountMicros: _getPriceAmountMicros(productDetails),
      priceCurrencyCode: _getCurrencyCode(productDetails),
      duration: duration,
      planType: planType,
      isPopular: isPopular,
      savings: savings,
      features: _getFeaturesForPlan(planType),
    );
  }

  /// Create from Entity
  factory PremiumPlanModel.fromEntity(PremiumPlanEntity entity) {
    return PremiumPlanModel(
      productId: entity.productId,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      priceAmountMicros: entity.priceAmountMicros,
      priceCurrencyCode: entity.priceCurrencyCode,
      duration: entity.duration,
      planType: entity.planType,
      isPopular: entity.isPopular,
      savings: entity.savings,
      features: entity.features,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'description': description,
      'price': price,
      'priceAmountMicros': priceAmountMicros,
      'priceCurrencyCode': priceCurrencyCode,
      'duration': duration,
      'planType': planType.name,
      'isPopular': isPopular,
      'savings': savings,
      'features': features,
    };
  }

  /// Create from JSON
  factory PremiumPlanModel.fromJson(Map<String, dynamic> json) {
    return PremiumPlanModel(
      productId: json['productId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: json['price'] as String,
      priceAmountMicros: json['priceAmountMicros'] as int,
      priceCurrencyCode: json['priceCurrencyCode'] as String,
      duration: json['duration'] as String,
      planType: PremiumPlanType.values.firstWhere(
        (e) => e.name == json['planType'],
        orElse: () => PremiumPlanType.monthly,
      ),
      isPopular: json['isPopular'] as bool? ?? false,
      savings: json['savings'] as String?,
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  // Helper methods

  static PremiumPlanType _getPlanTypeFromProductId(String productId) {
    if (productId.contains('monthly')) {
      return PremiumPlanType.monthly;
    } else if (productId.contains('yearly')) {
      return PremiumPlanType.yearly;
    } else if (productId.contains('lifetime')) {
      return PremiumPlanType.lifetime;
    }
    return PremiumPlanType.monthly;
  }

  static String _getDurationText(PremiumPlanType planType) {
    switch (planType) {
      case PremiumPlanType.monthly:
        return '/month';
      case PremiumPlanType.yearly:
        return '/year';
      case PremiumPlanType.lifetime:
        return 'one-time';
    }
  }

  static String _getNameFromPlanType(PremiumPlanType planType) {
    switch (planType) {
      case PremiumPlanType.monthly:
        return 'Monthly';
      case PremiumPlanType.yearly:
        return 'Yearly';
      case PremiumPlanType.lifetime:
        return 'Lifetime';
    }
  }

  static int _getPriceAmountMicros(ProductDetails productDetails) {
    // Try to get rawPrice (in micros) from productDetails
    // Different platforms may have different fields
    if (productDetails.rawPrice != 0.0) {
      return (productDetails.rawPrice * 1000000).toInt();
    }
    // Fallback: parse from price string
    final priceStr = productDetails.price.replaceAll(RegExp(r'[^\d.]'), '');
    final price = double.tryParse(priceStr) ?? 0.0;
    return (price * 1000000).toInt();
  }

  static String _getCurrencyCode(ProductDetails productDetails) {
    // Try to get currency code from productDetails
    // This might be in currencyCode field or need to be extracted
    return productDetails.currencyCode ?? 'USD';
  }

  static List<String> _getFeaturesForPlan(PremiumPlanType planType) {
    // All plans get the same features
    return const [
      'Unlimited translations',
      'Offline translation',
      'Camera translation',
      'Document translation',
      'Ad-free experience',
      'Priority support',
    ];
  }
}
