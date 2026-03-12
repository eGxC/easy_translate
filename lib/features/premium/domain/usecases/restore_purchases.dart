import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/subscription_status_entity.dart';
import '../repositories/premium_repository.dart';

/// Restore Purchases Use Case
/// Restores previous purchases from the app store
/// Useful when user reinstalls the app or switches devices
@injectable
class RestorePurchases
    implements UseCase<SubscriptionStatusEntity, NoParams> {
  final PremiumRepository repository;

  RestorePurchases(this.repository);

  @override
  Future<Either<Failure, SubscriptionStatusEntity>> call(NoParams params) async {
    return await repository.restorePurchases();
  }
}
