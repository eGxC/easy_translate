import 'package:equatable/equatable.dart';
import '../../domain/entities/offline_language_entity.dart';
import '../../domain/entities/download_progress_entity.dart';

abstract class LanguageManagementState extends Equatable {
  const LanguageManagementState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class LanguageManagementInitial extends LanguageManagementState {
  const LanguageManagementInitial();
}

/// Loading state
class LanguageManagementLoading extends LanguageManagementState {
  const LanguageManagementLoading();
}

/// Loaded state with languages
class LanguageManagementLoaded extends LanguageManagementState {
  final List<OfflineLanguageEntity> languages;
  final String searchQuery;
  final Map<String, DownloadProgressEntity> downloadProgress;

  const LanguageManagementLoaded({
    required this.languages,
    this.searchQuery = '',
    this.downloadProgress = const {},
  });

  /// Get filtered languages based on search query
  List<OfflineLanguageEntity> get filteredLanguages {
    if (searchQuery.isEmpty) return languages;

    final query = searchQuery.toLowerCase();
    return languages.where((lang) {
      return lang.name.toLowerCase().contains(query) ||
          lang.nativeName.toLowerCase().contains(query) ||
          lang.code.toLowerCase().contains(query);
    }).toList();
  }

  /// Get downloaded languages
  List<OfflineLanguageEntity> get downloadedLanguages {
    return filteredLanguages.where((lang) => lang.isDownloaded).toList();
  }

  /// Get available (not downloaded) languages
  List<OfflineLanguageEntity> get availableLanguages {
    return filteredLanguages.where((lang) => !lang.isDownloaded).toList();
  }

  /// Get total number of downloaded languages
  int get downloadedCount {
    return languages.where((lang) => lang.isDownloaded).length;
  }

  /// Get total storage used in MB
  int get totalStorageUsedMB {
    return languages
        .where((lang) => lang.isDownloaded)
        .fold(0, (sum, lang) => sum + lang.sizeInMB);
  }

  /// Get total number of languages
  int get totalLanguages {
    return languages.length;
  }

  LanguageManagementLoaded copyWith({
    List<OfflineLanguageEntity>? languages,
    String? searchQuery,
    Map<String, DownloadProgressEntity>? downloadProgress,
  }) {
    return LanguageManagementLoaded(
      languages: languages ?? this.languages,
      searchQuery: searchQuery ?? this.searchQuery,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }

  @override
  List<Object?> get props => [languages, searchQuery, downloadProgress];
}

/// Downloading state with progress
class LanguageDownloading extends LanguageManagementState {
  final String languageCode;
  final double progress;

  const LanguageDownloading({
    required this.languageCode,
    required this.progress,
  });

  @override
  List<Object?> get props => [languageCode, progress];
}

/// Download completed state
class LanguageDownloadCompleted extends LanguageManagementState {
  final String languageCode;

  const LanguageDownloadCompleted(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Download failed state
class LanguageDownloadFailed extends LanguageManagementState {
  final String languageCode;
  final String message;

  const LanguageDownloadFailed({
    required this.languageCode,
    required this.message,
  });

  @override
  List<Object?> get props => [languageCode, message];
}

/// Delete completed state
class LanguageDeleteCompleted extends LanguageManagementState {
  final String languageCode;

  const LanguageDeleteCompleted(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

/// Error state
class LanguageManagementError extends LanguageManagementState {
  final String message;

  const LanguageManagementError(this.message);

  @override
  List<Object?> get props => [message];
}
