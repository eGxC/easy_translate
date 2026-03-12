import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/cancel_subscription.dart';
import '../../domain/usecases/get_premium_plans.dart';
import '../../domain/usecases/get_subscription_status.dart';
import '../../domain/usecases/purchase_premium.dart';
import '../../domain/usecases/restore_purchases.dart';
import 'premium_event.dart';
import 'premium_state.dart';

/// Premium BLoC
/// Manages premium subscription state and business logic
@injectable
class PremiumBloc extends Bloc<PremiumEvent, PremiumState> {
  final GetPremiumPlans getPremiumPlans;
  final PurchasePremium purchasePremium;
  final RestorePurchases restorePurchases;
  final GetSubscriptionStatus getSubscriptionStatus;
  final CancelSubscription cancelSubscription;

  PremiumBloc({
    required this.getPremiumPlans,
    required this.purchasePremium,
    required this.restorePurchases,
    required this.getSubscriptionStatus,
    required this.cancelSubscription,
  }) : super(const PremiumInitial()) {
    on<LoadPremiumPlans>(_onLoadPremiumPlans);
    on<PurchasePremiumPlan>(_onPurchasePremiumPlan);
    on<RestorePremiumPurchases>(_onRestorePremiumPurchases);
    on<LoadSubscriptionStatus>(_onLoadSubscriptionStatus);
    on<CancelPremiumSubscription>(_onCancelPremiumSubscription);
    on<CheckPurchaseAvailability>(_onCheckPurchaseAvailability);
  }

  /// Load premium plans from the store
  Future<void> _onLoadPremiumPlans(
    LoadPremiumPlans event,
    Emitter<PremiumState> emit,
  ) async {
    emit(const PremiumLoading());

    final result = await getPremiumPlans(NoParams());

    result.fold(
      (failure) {
        emit(PremiumError(failure.message));
      },
      (plans) async {
        // Also load subscription status
        final statusResult = await getSubscriptionStatus(NoParams());
        final subscriptionStatus = statusResult.fold(
          (failure) => null,
          (status) => status,
        );

        emit(PremiumPlansLoaded(
          plans: plans,
          subscriptionStatus: subscriptionStatus,
        ));
      },
    );
  }

  /// Purchase a premium plan
  Future<void> _onPurchasePremiumPlan(
    PurchasePremiumPlan event,
    Emitter<PremiumState> emit,
  ) async {
    emit(PurchaseInProgress(event.productId));

    final result = await purchasePremium(
      PurchasePremiumParams(productId: event.productId),
    );

    result.fold(
      (failure) {
        emit(PremiumError(failure.message));
      },
      (subscriptionStatus) {
        emit(PurchaseSuccess(subscriptionStatus: subscriptionStatus));
      },
    );
  }

  /// Restore previous purchases
  Future<void> _onRestorePremiumPurchases(
    RestorePremiumPurchases event,
    Emitter<PremiumState> emit,
  ) async {
    emit(const RestoreInProgress());

    final result = await restorePurchases(NoParams());

    result.fold(
      (failure) {
        emit(PremiumError(failure.message));
      },
      (subscriptionStatus) {
        if (subscriptionStatus.isPremium) {
          emit(RestoreSuccess(subscriptionStatus: subscriptionStatus));
        } else {
          emit(const PremiumError('No previous purchases found'));
        }
      },
    );
  }

  /// Load subscription status
  Future<void> _onLoadSubscriptionStatus(
    LoadSubscriptionStatus event,
    Emitter<PremiumState> emit,
  ) async {
    emit(const PremiumLoading());

    final result = await getSubscriptionStatus(NoParams());

    result.fold(
      (failure) {
        emit(PremiumError(failure.message));
      },
      (status) {
        emit(SubscriptionStatusLoaded(status));
      },
    );
  }

  /// Cancel subscription (shows instructions)
  Future<void> _onCancelPremiumSubscription(
    CancelPremiumSubscription event,
    Emitter<PremiumState> emit,
  ) async {
    final result = await cancelSubscription(NoParams());

    result.fold(
      (failure) {
        // The failure message contains the cancellation instructions
        emit(CancellationInfo(failure.message));
      },
      (_) {
        // This shouldn't happen as the use case returns a failure
        emit(const CancellationInfo(
          'Please cancel your subscription through your device settings',
        ));
      },
    );
  }

  /// Check if purchase is available
  Future<void> _onCheckPurchaseAvailability(
    CheckPurchaseAvailability event,
    Emitter<PremiumState> emit,
  ) async {
    // This will be handled by the repository when loading plans
    // For now, just trigger loading plans
    add(const LoadPremiumPlans());
  }
}
