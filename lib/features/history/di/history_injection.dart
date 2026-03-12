import 'package:injectable/injectable.dart';

/// History Module for Dependency Injection
///
/// Registers all history-related services including:
/// - History Repository
/// - History Data Sources
/// - History Use Cases
/// - History BLoC
///
/// All dependencies are automatically registered via @injectable annotations
/// in their respective files. This module serves as a marker for the
/// history feature module.
@module
abstract class HistoryInjectionModule {
  // All dependencies are registered via @injectable in their respective files
  // This module is here for future expansion if needed
}
