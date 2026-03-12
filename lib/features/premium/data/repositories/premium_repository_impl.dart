import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/premium_plan_entity.dart';
import '../../domain/entities/subscription_status_entity.dart';
import '../../domain/repositories/premium_repository.dart';
import '../datasources/premium_datasource.dart';

/// Premium Repository Implementation
/// Implements the PremiumRepository interface using PremiumDataSource
@LazySingleton(as: PremiumRepository)
class PremiumRepositoryImpl implements PremiumRepository {
  final PremiumDataSource dataSource;

  PremiumRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<PremiumPlanEntity>>> getPremiumPlans() async {
    try {
      // Check if purchase is available
      final isAvailable = await dataSource.isPurchaseAvailable();
      if (!isAvailable) {
        return const Left(
          PremiumFailure('In-app purchase is not available on this device'),
        );
      }

      final plans = await dataSource.getPremiumPlans();
      return Right(plans);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, SubscriptionStatusEntity>> purchasePremium(
    String productId,
  ) async {
    try {
      // Check if purchase is available
      final isAvailable = await dataSource.isPurchaseAvailable();
      if (!isAvailable) {
        return const Left(
          PremiumFailure('In-app purchase is not available on this device'),
        );
      }

      final status = await dataSource.purchasePremium(productId);
      return Right(status);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, SubscriptionStatusEntity>> restorePurchases() async {
    try {
      // Check if purchase is available
      final isAvailable = await dataSource.isPurchaseAvailable();
      if (!isAvailable) {
        return const Left(
          PremiumFailure('In-app purchase is not available on this device'),
        );
      }

      final status = await dataSource.restorePurchases();
      return Right(status);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, SubscriptionStatusEntity>>
      getSubscriptionStatus() async {
    try {
      final status = await dataSource.getSubscriptionStatus();
      return Right(status);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> cancelSubscription() async {
    // Note: iOS and Android handle subscription cancellation through their
    // respective store UIs. This method can provide guidance or redirect.
    return const Left(
      PremiumFailure(
        'Please cancel your subscription through your device settings:\n'
        '• iOS: Settings > [Your Name] > Subscriptions\n'
        '• Android: Play Store > Menu > Subscriptions',
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> isPurchaseAvailable() async {
    try {
      final isAvailable = await dataSource.isPurchaseAvailable();
      return Right(isAvailable);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> completePurchase(String purchaseId) async {
    try {
      await dataSource.completePurchase(purchaseId);
      return const Right(null);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  /// Handle errors and convert to Failure
  Failure _handleError(dynamic error) {
    print('Premium repository error: $error');

    if (error is PurchaseException) {
      if (error.code == 'user_canceled') {
        return const PremiumFailure('Purchase was canceled');
      }
      return PremiumFailure(error.message ?? 'Purchase failed');
    }

    // Network errors
    if (error.toString().contains('network') ||
        error.toString().contains('connection')) {
      return const NetworkFailure('Network connection error');
    }

    // Default to generic premium failure
    return PremiumFailure(error.toString());
  }
}

/// Premium-specific failure
class PremiumFailure extends Failure {
  const PremiumFailure(super.message);
}
