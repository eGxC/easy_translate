import 'package:equatable/equatable.dart';

/// Premium Events
abstract class PremiumEvent extends Equatable {
  const PremiumEvent();

  @override
  List<Object?> get props => [];
}

/// Load premium plans from the store
class LoadPremiumPlans extends PremiumEvent {
  const LoadPremiumPlans();
}

/// Purchase a premium plan
class PurchasePremiumPlan extends PremiumEvent {
  final String productId;

  const PurchasePremiumPlan(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// Restore previous purchases
class RestorePremiumPurchases extends PremiumEvent {
  const RestorePremiumPurchases();
}

/// Load subscription status
class LoadSubscriptionStatus extends PremiumEvent {
  const LoadSubscriptionStatus();
}

/// Cancel subscription
class CancelPremiumSubscription extends PremiumEvent {
  const CancelPremiumSubscription();
}

/// Check if purchase is available on this device
class CheckPurchaseAvailability extends PremiumEvent {
  const CheckPurchaseAvailability();
}
