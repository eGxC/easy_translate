import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/premium_service.dart';
import '../../../../core/services/offline_translation_service.dart';
import '../../../../core/services/translation_service_provider.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import '../../data/models/translation_model.dart';
import '../../domain/usecases/translate_text.dart';
import 'translation_event.dart';
import 'translation_state.dart';

@injectable
class TranslationBloc extends Bloc<TranslationEvent, TranslationState> {
  final TranslateText translateText;
  final GetCurrentUser getCurrentUser;
  final OfflineTranslationService offlineTranslationService;
  final TranslationServiceProvider translationServiceProvider;

  late final Connectivity _connectivity;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  StreamSubscription<double>? _downloadSubscription;

  TranslationBloc(
    this.translateText,
    this.getCurrentUser,
    this.offlineTranslationService,
    this.translationServiceProvider,
  ) : super(const TranslationInitial()) {
    _connectivity = Connectivity();
    _initializeConnectivityListener();

    on<TranslateTextRequested>(_onTranslateTextRequested);
    on<SwapLanguagesRequested>(_onSwapLanguagesRequested);
    on<ClearTranslationRequested>(_onClearTranslationRequested);
    on<SourceLanguageChanged>(_onSourceLanguageChanged);
    on<TargetLanguageChanged>(_onTargetLanguageChanged);
    on<ConnectivityStatusChanged>(_onConnectivityStatusChanged);
    on<CheckConnectivityRequested>(_onCheckConnectivityRequested);
    on<DownloadLanguageModelRequested>(_onDownloadLanguageModelRequested);
    on<OfflineModelStatusChanged>(_onOfflineModelStatusChanged);
  }

  /// Initialize connectivity listener
  void _initializeConnectivityListener() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        // Check if any connection type is available (other than none)
        final isOnline = results.any((result) => result != ConnectivityResult.none);
        final status = isOnline
            ? ConnectivityStatus.online
            : ConnectivityStatus.offline;
        add(ConnectivityStatusChanged(status));
      },
    );
  }

  /// Check current connectivity and update state
  Future<void> _onCheckConnectivityRequested(
    CheckConnectivityRequested event,
    Emitter<TranslationState> emit,
  ) async {
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any((result) => result != ConnectivityResult.none);
    final status = isOnline
        ? ConnectivityStatus.online
        : ConnectivityStatus.offline;
    add(ConnectivityStatusChanged(status));
  }

  /// Handle connectivity status change
  void _onConnectivityStatusChanged(
    ConnectivityStatusChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateStateWithConnectivity(state, event.status));
  }

  /// Download offline translation model using ML Kit
  /// Offline translation is FREE for all users
  Future<void> _onDownloadLanguageModelRequested(
    DownloadLanguageModelRequested event,
    Emitter<TranslationState> emit,
  ) async {
    // Get languages for current translation direction
    final sourceLang = state.sourceLanguage;
    final targetLang = state.targetLanguage;

    await _downloadLanguageModels(sourceLang, targetLang, emit);
  }

  /// Download language models for both source and target languages using ML Kit
  Future<void> _downloadLanguageModels(
    String sourceLang,
    String targetLang,
    Emitter<TranslationState> emit,
  ) async {
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any((result) => result != ConnectivityResult.none);

    if (!isOnline) {
      emit(TranslationError(
        message: 'Internet required for download. Please connect to WiFi or mobile data.',
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
        connectivity: ConnectivityStatus.offline,
        hasOfflineModel: state.hasOfflineModel,
      ));
      return;
    }

    // Cancel previous subscription if any
    await _downloadSubscription?.cancel();

    try {
      // Download both source and target language models
      final languagesToDownload = <String>[sourceLang, targetLang];
      int completed = 0;

      for (final lang in languagesToDownload) {
        if (!offlineTranslationService.isLanguageSupported(lang)) {
          continue;
        }

        final downloadStream = offlineTranslationService.downloadModel(lang);

        await for (final progress in downloadStream) {
          final overallProgress = (completed + progress) / languagesToDownload.length;

          emit(TranslationDownloading(
            modelId: lang,
            progress: overallProgress * 100,
            bytesDownloaded: (overallProgress * 30 * 1024 * 1024).toInt(), // Approximate
            totalBytes: 30 * 1024 * 1024 * languagesToDownload.length, // ~30MB per model
            sourceLanguage: sourceLang,
            targetLanguage: targetLang,
            connectivity: ConnectivityStatus.online,
          ));

          if (progress >= 1.0) {
            completed++;
            break;
          }
        }
      }

      // Download completed successfully
      add(OfflineModelStatusChanged(
        languageCode: '$sourceLang-$targetLang',
        isAvailable: true,
      ));
    } catch (error) {
      // Download failed
      emit(TranslationError(
        message: 'Download failed: $error',
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
        connectivity: state.connectivity,
        hasOfflineModel: state.hasOfflineModel,
      ));
    }
  }

  /// Handle offline model availability change
  void _onOfflineModelStatusChanged(
    OfflineModelStatusChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateStateWithOfflineModel(state, event.isAvailable));
  }

  Future<void> _onTranslateTextRequested(
    TranslateTextRequested event,
    Emitter<TranslationState> emit,
  ) async {
    // Emit loading state with current connectivity info
    emit(TranslationLoading(
      sourceLanguage: event.sourceLanguage,
      targetLanguage: event.targetLanguage,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    ));

    // Check premium status - extract user from result
    final userResult = await getCurrentUser.call(NoParams());
    final user = userResult.fold((failure) => null, (user) => user);

    // Check if user has premium requirements for this text
    if (user != null &&
        !PremiumService.canUseAdvancedAI(user) &&
        event.text.length > 1000) {
      emit(TranslationError(
        message: 'Văn bản vượt quá 1000 ký tự.\n'
            'Đây là tính năng Premium.\n'
            'Vui lòng nâng cấp để sử dụng.',
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
        connectivity: state.connectivity,
        hasOfflineModel: state.hasOfflineModel,
      ));
      return; // Properly exits the method
    }

    // Check current connectivity
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any((result) => result != ConnectivityResult.none);

    // Check if offline models are available for this language pair
    final hasOfflineModels = await offlineTranslationService.isModelAvailable(
      event.sourceLanguage,
      event.targetLanguage,
    );

    // Try online translation first if online
    if (isOnline) {
      try {
        await _performOnlineTranslation(
          event.text,
          event.sourceLanguage,
          event.targetLanguage,
          emit,
        );
      } catch (e) {
        // Online failed, try offline as fallback
        if (hasOfflineModels) {
          print('⚠️ Online translation failed, falling back to offline: $e');
          await _performOfflineTranslation(
            event.sourceLanguage,
            event.targetLanguage,
            event.text,
            emit,
          );
        } else {
          rethrow;
        }
      }
    } else {
      // Device is offline - use offline translation if available
      if (hasOfflineModels) {
        await _performOfflineTranslation(
          event.sourceLanguage,
          event.targetLanguage,
          event.text,
          emit,
        );
      } else {
        // No offline model available, prompt user to download
        emit(TranslationError(
          message: 'Không có kết nối mạng.\nVui lòng tải gói ngôn ngữ offline để dịch khi không có mạng.',
          sourceLanguage: event.sourceLanguage,
          targetLanguage: event.targetLanguage,
          connectivity: ConnectivityStatus.offline,
          translationMode: TranslationMode.offline,
          hasOfflineModel: false,
        ));
      }
    }
  }

  /// Perform online translation using selected service (Google or Cloudflare)
  Future<void> _performOnlineTranslation(
    String text,
    String sourceLang,
    String targetLang,
    Emitter<TranslationState> emit,
  ) async {
    // Check if we should use Cloudflare AI
    final useCloudflare =
        translationServiceProvider.activeServiceType == TranslationServiceType.cloudflare;

    if (useCloudflare) {
      // Use Cloudflare AI translation
      try {
        final dataSource = translationServiceProvider.getActiveDataSource();
        final translation = await dataSource.translateText(
          text: text,
          sourceLanguage: sourceLang,
          targetLanguage: targetLang,
        );

        emit(TranslationSuccess(
          translation: translation,
          sourceLanguage: sourceLang,
          targetLanguage: targetLang,
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: state.hasOfflineModel,
        ));
      } catch (e) {
        // Cloudflare failed, try fallback to Google
        await _fallbackToGoogleTranslation(
          text,
          sourceLang,
          targetLang,
          emit,
          fallbackReason: e.toString(),
        );
      }
    } else {
      // Use default Google translation via use case
      await _fallbackToGoogleTranslation(text, sourceLang, targetLang, emit);
    }
  }

  /// Fallback to Google translation (default service)
  Future<void> _fallbackToGoogleTranslation(
    String text,
    String sourceLang,
    String targetLang,
    Emitter<TranslationState> emit, {
    String? fallbackReason,
  }) async {
    final result = await translateText(
      TranslateTextParams(
        text: text,
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
      ),
    );

    result.fold(
      (failure) {
        // Online translation failed
        emit(TranslationError(
          message: failure.message,
          sourceLanguage: sourceLang,
          targetLanguage: targetLang,
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: state.hasOfflineModel,
        ));
      },
      (translation) {
        // Online translation successful
        emit(TranslationSuccess(
          translation: translation,
          sourceLanguage: sourceLang,
          targetLanguage: targetLang,
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: state.hasOfflineModel,
        ));
      },
    );
  }

  /// Perform offline translation using ML Kit on-device translator
  Future<void> _performOfflineTranslation(
    String sourceLang,
    String targetLang,
    String text,
    Emitter<TranslationState> emit,
  ) async {
    try {
      // Check if model is available
      final isModelAvailable =
          await offlineTranslationService.isModelAvailable(sourceLang, targetLang);

      if (!isModelAvailable) {
        emit(TranslationError(
          message: 'Offline model not available for this language pair.',
          sourceLanguage: sourceLang,
          targetLanguage: targetLang,
          connectivity: ConnectivityStatus.offline,
          translationMode: TranslationMode.offline,
          hasOfflineModel: false,
        ));
        return;
      }

      // Perform translation
      final translatedText = await offlineTranslationService.translateOffline(
        text: text,
        sourceLang: sourceLang,
        targetLang: targetLang,
      );

      // Create translation model for result
      final translation = TranslationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sourceText: text,
        translatedText: translatedText,
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
        timestamp: DateTime.now(),
      );

      emit(TranslationSuccess(
        translation: translation,
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
        connectivity: ConnectivityStatus.offline,
        translationMode: TranslationMode.offline,
        hasOfflineModel: true,
      ));
    } catch (e) {
      emit(TranslationError(
        message: 'Offline translation failed: ${e.toString()}',
        sourceLanguage: sourceLang,
        targetLanguage: targetLang,
        connectivity: ConnectivityStatus.offline,
        translationMode: TranslationMode.offline,
        hasOfflineModel: true,
      ));
    }
  }

  void _onSwapLanguagesRequested(
    SwapLanguagesRequested event,
    Emitter<TranslationState> emit,
  ) {
    if (state.sourceLanguage == 'auto') return;
    emit(_updateLanguages(
      sourceLanguage: state.targetLanguage,
      targetLanguage: state.sourceLanguage,
    ));
  }

  void _onClearTranslationRequested(
    ClearTranslationRequested event,
    Emitter<TranslationState> emit,
  ) {
    emit(TranslationInitial(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    ));
  }

  void _onSourceLanguageChanged(
    SourceLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateLanguages(sourceLanguage: event.languageCode));
  }

  void _onTargetLanguageChanged(
    TargetLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateLanguages(targetLanguage: event.languageCode));
  }

  /// Helper to update languages while preserving other state
  TranslationState _updateLanguages({
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final newSource = sourceLanguage ?? state.sourceLanguage;
    final newTarget = targetLanguage ?? state.targetLanguage;

    if (state is TranslationSuccess) {
      final currentState = state as TranslationSuccess;
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: newSource,
        targetLanguage: newTarget,
        connectivity: state.connectivity,
        translationMode: state.translationMode,
        hasOfflineModel: state.hasOfflineModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: newSource,
      targetLanguage: newTarget,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    );
  }

  /// Helper method to update state with connectivity info
  TranslationState _updateStateWithConnectivity(
    TranslationState currentState,
    ConnectivityStatus status,
  ) {
    if (currentState is TranslationSuccess) {
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    } else if (currentState is TranslationLoading) {
      return TranslationLoading(
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    } else if (currentState is TranslationError) {
      return TranslationError(
        message: currentState.message,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: currentState.sourceLanguage,
      targetLanguage: currentState.targetLanguage,
      connectivity: status,
      hasOfflineModel: currentState.hasOfflineModel,
    );
  }

  /// Helper method to update state with offline model availability
  TranslationState _updateStateWithOfflineModel(
    TranslationState currentState,
    bool hasModel,
  ) {
    if (currentState is TranslationSuccess) {
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    } else if (currentState is TranslationLoading) {
      return TranslationLoading(
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    } else if (currentState is TranslationError) {
      return TranslationError(
        message: currentState.message,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: currentState.sourceLanguage,
      targetLanguage: currentState.targetLanguage,
      connectivity: currentState.connectivity,
      hasOfflineModel: hasModel,
    );
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription.cancel();
    await _downloadSubscription?.cancel();
    return super.close();
  }
}
