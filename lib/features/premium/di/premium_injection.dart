import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final getIt = GetIt.instance;

/// Premium Module for Dependency Injection
///
/// Registers all premium-related services including:
/// - Premium DataSource (handles in_app_purchase)
/// - Premium Repository
/// - Premium Use Cases
/// - Premium BLoC
///
/// All dependencies are automatically registered via @injectable annotations
/// No manual registration needed - injectable handles it all
@module
abstract class PremiumInjectionModule {
  // All dependencies are registered via @injectable annotations
  // No manual registration needed
}
