import 'package:equatable/equatable.dart';
import '../../domain/entities/premium_plan_entity.dart';
import '../../domain/entities/subscription_status_entity.dart';

/// Premium States
abstract class PremiumState extends Equatable {
  const PremiumState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class PremiumInitial extends PremiumState {
  const PremiumInitial();
}

/// Loading state
class PremiumLoading extends PremiumState {
  const PremiumLoading();
}

/// Plans loaded successfully
class PremiumPlansLoaded extends PremiumState {
  final List<PremiumPlanEntity> plans;
  final SubscriptionStatusEntity? subscriptionStatus;

  const PremiumPlansLoaded({
    required this.plans,
    this.subscriptionStatus,
  });

  @override
  List<Object?> get props => [plans, subscriptionStatus];
}

/// Subscription status loaded
class SubscriptionStatusLoaded extends PremiumState {
  final SubscriptionStatusEntity status;

  const SubscriptionStatusLoaded(this.status);

  @override
  List<Object?> get props => [status];
}

/// Purchase in progress
class PurchaseInProgress extends PremiumState {
  final String productId;

  const PurchaseInProgress(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// Purchase successful
class PurchaseSuccess extends PremiumState {
  final SubscriptionStatusEntity subscriptionStatus;
  final String message;

  const PurchaseSuccess({
    required this.subscriptionStatus,
    this.message = 'Thank you for subscribing to Premium!',
  });

  @override
  List<Object?> get props => [subscriptionStatus, message];
}

/// Restore in progress
class RestoreInProgress extends PremiumState {
  const RestoreInProgress();
}

/// Restore successful
class RestoreSuccess extends PremiumState {
  final SubscriptionStatusEntity subscriptionStatus;
  final String message;

  const RestoreSuccess({
    required this.subscriptionStatus,
    this.message = 'Purchases restored successfully!',
  });

  @override
  List<Object?> get props => [subscriptionStatus, message];
}

/// Purchase not available
class PurchaseNotAvailable extends PremiumState {
  final String message;

  const PurchaseNotAvailable({
    this.message = 'In-app purchase is not available on this device',
  });

  @override
  List<Object?> get props => [message];
}

/// Error state
class PremiumError extends PremiumState {
  final String message;

  const PremiumError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cancellation info state (shows how to cancel)
class CancellationInfo extends PremiumState {
  final String message;

  const CancellationInfo(this.message);

  @override
  List<Object?> get props => [message];
}
