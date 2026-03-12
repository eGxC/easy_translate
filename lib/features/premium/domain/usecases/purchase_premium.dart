import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/subscription_status_entity.dart';
import '../repositories/premium_repository.dart';

/// Purchase Premium Use Case
/// Initiates purchase of a premium plan
@injectable
class PurchasePremium
    implements UseCase<SubscriptionStatusEntity, PurchasePremiumParams> {
  final PremiumRepository repository;

  PurchasePremium(this.repository);

  @override
  Future<Either<Failure, SubscriptionStatusEntity>> call(
    PurchasePremiumParams params,
  ) async {
    // Validate product ID
    if (params.productId.trim().isEmpty) {
      return const Left(
        ValidationFailure('Product ID cannot be empty'),
      );
    }

    return await repository.purchasePremium(params.productId);
  }
}

class PurchasePremiumParams {
  final String productId;

  PurchasePremiumParams({required this.productId});
}
