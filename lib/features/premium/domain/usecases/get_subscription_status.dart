import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/subscription_status_entity.dart';
import '../repositories/premium_repository.dart';

/// Get Subscription Status Use Case
/// Retrieves the user's current subscription status
@injectable
class GetSubscriptionStatus
    implements UseCase<SubscriptionStatusEntity, NoParams> {
  final PremiumRepository repository;

  GetSubscriptionStatus(this.repository);

  @override
  Future<Either<Failure, SubscriptionStatusEntity>> call(NoParams params) async {
    return await repository.getSubscriptionStatus();
  }
}
