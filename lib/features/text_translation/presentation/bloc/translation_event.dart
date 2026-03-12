import 'package:equatable/equatable.dart';
import 'translation_state.dart';

abstract class TranslationEvent extends Equatable {
  const TranslationEvent();

  @override
  List<Object?> get props => [];
}

class TranslateTextRequested extends TranslationEvent {
  final String text;
  final String sourceLanguage;
  final String targetLanguage;

  const TranslateTextRequested({
    required this.text,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  @override
  List<Object?> get props => [text, sourceLanguage, targetLanguage];
}

class DetectLanguageRequested extends TranslationEvent {
  final String text;

  const DetectLanguageRequested(this.text);

  @override
  List<Object?> get props => [text];
}

class SwapLanguagesRequested extends TranslationEvent {}

class ClearTranslationRequested extends TranslationEvent {}

class SourceLanguageChanged extends TranslationEvent {
  final String languageCode;

  const SourceLanguageChanged(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

class TargetLanguageChanged extends TranslationEvent {
  final String languageCode;

  const TargetLanguageChanged(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Connectivity status changed event
class ConnectivityStatusChanged extends TranslationEvent {
  final ConnectivityStatus status;

  const ConnectivityStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}

/// Check current connectivity and update state
class CheckConnectivityRequested extends TranslationEvent {
  const CheckConnectivityRequested();
}

/// Download offline translation model for a language
class DownloadLanguageModelRequested extends TranslationEvent {
  final String languageCode;

  const DownloadLanguageModelRequested(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Offline model availability changed
class OfflineModelStatusChanged extends TranslationEvent {
  final String languageCode;
  final bool isAvailable;

  const OfflineModelStatusChanged({
    required this.languageCode,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [languageCode, isAvailable];
}
