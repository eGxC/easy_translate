import 'package:injectable/injectable.dart';

/// Voice Translation Module for Dependency Injection
///
/// Registers all voice translation-related services including:
/// - Voice Translation DataSource (Speech recognition, TTS, Translation)
/// - Voice Translation Local DataSource (Conversation history storage)
/// - Voice Translation Repository
/// - All Use Cases (Start/Stop listening, Translate, Speak, History management)
/// - Voice Translation BLoC
///
/// All dependencies are automatically registered via @injectable annotations
/// in their respective files.
@module
abstract class VoiceTranslationInjectionModule {
  // All dependencies are registered via @injectable annotations
  // This module is here for potential future factory methods or configurations
}
