import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/download_progress_entity.dart';
import '../../domain/entities/offline_language_entity.dart';
import '../../domain/usecases/check_download_status.dart';
import '../../domain/usecases/delete_language.dart';
import '../../domain/usecases/download_language.dart';
import '../../domain/usecases/get_available_languages.dart';
import '../../domain/usecases/get_downloaded_languages.dart';
import 'language_management_event.dart';
import 'language_management_state.dart';

class LanguageManagementBloc
    extends Bloc<LanguageManagementEvent, LanguageManagementState> {
  final GetAvailableLanguages getAvailableLanguages;
  final GetDownloadedLanguages getDownloadedLanguages;
  final DownloadLanguage downloadLanguage;
  final DeleteLanguage deleteLanguage;
  final CheckDownloadStatus checkDownloadStatus;

  // Track active download subscriptions
  final Map<String, StreamSubscription> _downloadSubscriptions = {};

  LanguageManagementBloc({
    required this.getAvailableLanguages,
    required this.getDownloadedLanguages,
    required this.downloadLanguage,
    required this.deleteLanguage,
    required this.checkDownloadStatus,
  }) : super(const LanguageManagementInitial()) {
    on<LoadAvailableLanguages>(_onLoadAvailableLanguages);
    on<LoadDownloadedLanguages>(_onLoadDownloadedLanguages);
    on<DownloadLanguageEvent>(_onDownloadLanguage);
    on<DeleteLanguageEvent>(_onDeleteLanguage);
    on<CheckLanguageDownloadStatus>(_onCheckLanguageDownloadStatus);
    on<RefreshLanguages>(_onRefreshLanguages);
    on<FilterLanguages>(_onFilterLanguages);
  }

  Future<void> _onLoadAvailableLanguages(
    LoadAvailableLanguages event,
    Emitter<LanguageManagementState> emit,
  ) async {
    emit(const LanguageManagementLoading());

    final result = await getAvailableLanguages(NoParams());

    result.fold(
      (failure) => emit(LanguageManagementError(failure.message)),
      (languages) => emit(LanguageManagementLoaded(languages: languages)),
    );
  }

  Future<void> _onLoadDownloadedLanguages(
    LoadDownloadedLanguages event,
    Emitter<LanguageManagementState> emit,
  ) async {
    emit(const LanguageManagementLoading());

    final result = await getDownloadedLanguages(NoParams());

    result.fold(
      (failure) => emit(LanguageManagementError(failure.message)),
      (languages) => emit(LanguageManagementLoaded(languages: languages)),
    );
  }

  Future<void> _onDownloadLanguage(
    DownloadLanguageEvent event,
    Emitter<LanguageManagementState> emit,
  ) async {
    // Cancel any existing download for this language
    _downloadSubscriptions[event.languageCode]?.cancel();

    final currentState = state;
    if (currentState is! LanguageManagementLoaded) {
      emit(LanguageManagementError('Cannot download: languages not loaded'));
      return;
    }

    // Update language state to show downloading
    final updatedLanguages = currentState.languages.map((lang) {
      if (lang.code == event.languageCode) {
        return lang.copyWith(isDownloading: true, downloadProgress: 0.0);
      }
      return lang;
    }).toList();

    emit(currentState.copyWith(languages: updatedLanguages));

    // Start download
    final params = DownloadLanguageParams(languageCode: event.languageCode);
    final downloadStream = downloadLanguage(params);

    _downloadSubscriptions[event.languageCode] =
        downloadStream.listen((result) {
      result.fold(
        (failure) {
          // Download failed
          final updatedLanguages = currentState.languages.map((lang) {
            if (lang.code == event.languageCode) {
              return lang.copyWith(
                isDownloading: false,
                downloadProgress: 0.0,
              );
            }
            return lang;
          }).toList();

          add(const RefreshLanguages());
        },
        (progress) {
          // Update progress
          final updatedLanguages = currentState.languages.map((lang) {
            if (lang.code == event.languageCode) {
              final isCompleted = progress.status == DownloadStatus.completed;
              return lang.copyWith(
                isDownloading: !isCompleted,
                downloadProgress: progress.progress,
                isDownloaded: isCompleted,
              );
            }
            return lang;
          }).toList();

          if (state is LanguageManagementLoaded) {
            final loadedState = state as LanguageManagementLoaded;
            emit(loadedState.copyWith(languages: updatedLanguages));
          }

          // If completed, refresh to get updated English status if it was auto-downloaded
          if (progress.status == DownloadStatus.completed) {
            _downloadSubscriptions[event.languageCode]?.cancel();
            _downloadSubscriptions.remove(event.languageCode);
            add(const RefreshLanguages());
          }
        },
      );
    }, onError: (error) {
      // Handle stream error
      final updatedLanguages = currentState.languages.map((lang) {
        if (lang.code == event.languageCode) {
          return lang.copyWith(
            isDownloading: false,
            downloadProgress: 0.0,
          );
        }
        return lang;
      }).toList();

      if (state is LanguageManagementLoaded) {
        final loadedState = state as LanguageManagementLoaded;
        emit(loadedState.copyWith(languages: updatedLanguages));
      }

      _downloadSubscriptions[event.languageCode]?.cancel();
      _downloadSubscriptions.remove(event.languageCode);
    });
  }

  Future<void> _onDeleteLanguage(
    DeleteLanguageEvent event,
    Emitter<LanguageManagementState> emit,
  ) async {
    final currentState = state;
    if (currentState is! LanguageManagementLoaded) {
      emit(LanguageManagementError('Cannot delete: languages not loaded'));
      return;
    }

    final params = DeleteLanguageParams(languageCode: event.languageCode);
    final result = await deleteLanguage(params);

    result.fold(
      (failure) => emit(LanguageManagementError(failure.message)),
      (success) {
        if (success) {
          // Update language state
          final updatedLanguages = currentState.languages.map((lang) {
            if (lang.code == event.languageCode) {
              return lang.copyWith(isDownloaded: false);
            }
            return lang;
          }).toList();

          // Re-sort: downloaded first, then alphabetically
          updatedLanguages.sort((a, b) {
            if (a.isDownloaded && !b.isDownloaded) return -1;
            if (!a.isDownloaded && b.isDownloaded) return 1;
            return a.name.compareTo(b.name);
          });

          emit(currentState.copyWith(languages: updatedLanguages));
        } else {
          emit(LanguageManagementError('Failed to delete language'));
        }
      },
    );
  }

  Future<void> _onCheckLanguageDownloadStatus(
    CheckLanguageDownloadStatus event,
    Emitter<LanguageManagementState> emit,
  ) async {
    final params = CheckDownloadStatusParams(languageCode: event.languageCode);
    final result = await checkDownloadStatus(params);

    result.fold(
      (failure) => emit(LanguageManagementError(failure.message)),
      (isDownloaded) {
        // Update state if needed
        if (state is LanguageManagementLoaded) {
          final currentState = state as LanguageManagementLoaded;
          final updatedLanguages = currentState.languages.map((lang) {
            if (lang.code == event.languageCode) {
              return lang.copyWith(isDownloaded: isDownloaded);
            }
            return lang;
          }).toList();

          emit(currentState.copyWith(languages: updatedLanguages));
        }
      },
    );
  }

  Future<void> _onRefreshLanguages(
    RefreshLanguages event,
    Emitter<LanguageManagementState> emit,
  ) async {
    // Reload languages from data source
    final result = await getAvailableLanguages(NoParams());

    result.fold(
      (failure) => emit(LanguageManagementError(failure.message)),
      (languages) {
        if (state is LanguageManagementLoaded) {
          final currentState = state as LanguageManagementLoaded;
          emit(currentState.copyWith(languages: languages));
        } else {
          emit(LanguageManagementLoaded(languages: languages));
        }
      },
    );
  }

  Future<void> _onFilterLanguages(
    FilterLanguages event,
    Emitter<LanguageManagementState> emit,
  ) async {
    if (state is LanguageManagementLoaded) {
      final currentState = state as LanguageManagementLoaded;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  @override
  Future<void> close() {
    // Cancel all download subscriptions
    for (final subscription in _downloadSubscriptions.values) {
      subscription.cancel();
    }
    _downloadSubscriptions.clear();
    return super.close();
  }
}
