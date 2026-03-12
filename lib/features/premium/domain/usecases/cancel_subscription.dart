import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/premium_repository.dart';

/// Cancel Subscription Use Case
/// Cancels the user's subscription
/// Note: Most platforms (iOS/Android) handle cancellation through their store UI
/// This use case may provide guidance or redirect to store settings
@injectable
class CancelSubscription implements UseCase<void, NoParams> {
  final PremiumRepository repository;

  CancelSubscription(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.cancelSubscription();
  }
}
