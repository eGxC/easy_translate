import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/premium_plan_entity.dart';
import '../repositories/premium_repository.dart';

/// Get Premium Plans Use Case
/// Fetches available premium subscription plans from the app store
@injectable
class GetPremiumPlans implements UseCase<List<PremiumPlanEntity>, NoParams> {
  final PremiumRepository repository;

  GetPremiumPlans(this.repository);

  @override
  Future<Either<Failure, List<PremiumPlanEntity>>> call(NoParams params) async {
    return await repository.getPremiumPlans();
  }
}
