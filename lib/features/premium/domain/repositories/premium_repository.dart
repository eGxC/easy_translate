import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/premium_plan_entity.dart';
import '../entities/subscription_status_entity.dart';

/// Premium Repository Interface
/// Defines contract for premium subscription operations
abstract class PremiumRepository {
  /// Get available premium plans from the store
  /// Returns list of available premium plans (monthly, yearly, lifetime)
  Future<Either<Failure, List<PremiumPlanEntity>>> getPremiumPlans();

  /// Purchase a premium plan
  /// [productId] - The product ID to purchase
  /// Returns the updated subscription status after successful purchase
  Future<Either<Failure, SubscriptionStatusEntity>> purchasePremium(
    String productId,
  );

  /// Restore previous purchases
  /// Useful when user reinstalls the app or switches devices
  /// Returns the restored subscription status
  Future<Either<Failure, SubscriptionStatusEntity>> restorePurchases();

  /// Get current subscription status
  /// Returns the user's current subscription status
  Future<Either<Failure, SubscriptionStatusEntity>> getSubscriptionStatus();

  /// Cancel subscription (if platform supports it)
  /// Note: Most platforms handle cancellation through their store UI
  /// This may just provide a link to the store settings
  Future<Either<Failure, void>> cancelSubscription();

  /// Check if in-app purchase is available on this device
  Future<Either<Failure, bool>> isPurchaseAvailable();

  /// Complete pending purchase
  /// Required by some platforms after purchase is verified
  Future<Either<Failure, void>> completePurchase(String purchaseId);
}
