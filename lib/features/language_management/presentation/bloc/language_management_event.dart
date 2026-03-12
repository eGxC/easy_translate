import 'package:equatable/equatable.dart';

abstract class LanguageManagementEvent extends Equatable {
  const LanguageManagementEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all available languages
class LoadAvailableLanguages extends LanguageManagementEvent {
  const LoadAvailableLanguages();
}

/// Event to load downloaded languages
class LoadDownloadedLanguages extends LanguageManagementEvent {
  const LoadDownloadedLanguages();
}

/// Event to download a language
class DownloadLanguageEvent extends LanguageManagementEvent {
  final String languageCode;

  const DownloadLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Event to delete a language
class DeleteLanguageEvent extends LanguageManagementEvent {
  final String languageCode;

  const DeleteLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Event to check download status of a language
class CheckLanguageDownloadStatus extends LanguageManagementEvent {
  final String languageCode;

  const CheckLanguageDownloadStatus(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Event to refresh the language list
class RefreshLanguages extends LanguageManagementEvent {
  const RefreshLanguages();
}

/// Event to filter languages by search query
class FilterLanguages extends LanguageManagementEvent {
  final String query;

  const FilterLanguages(this.query);

  @override
  List<Object?> get props => [query];
}
