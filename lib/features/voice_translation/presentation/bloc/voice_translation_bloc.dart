import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/voice_message_entity.dart';
import '../../domain/entities/voice_translation_entity.dart';
import '../../domain/usecases/clear_voice_history.dart';
import '../../domain/usecases/get_voice_history.dart';
import '../../domain/usecases/save_voice_translation.dart';
import '../../domain/usecases/speak_text.dart';
import '../../domain/usecases/start_listening.dart';
import '../../domain/usecases/stop_listening.dart';
import '../../domain/usecases/translate_voice.dart';
import '../../domain/repositories/voice_translation_repository.dart';
import 'voice_translation_event.dart';
import 'voice_translation_state.dart';

@injectable
class VoiceTranslationBloc extends Bloc<VoiceTranslationEvent, VoiceTranslationState> {
  final StartListening startListeningUseCase;
  final StopListening stopListeningUseCase;
  final TranslateVoice translateVoiceUseCase;
  final SpeakText speakTextUseCase;
  final GetVoiceHistory getVoiceHistoryUseCase;
  final SaveVoiceTranslation saveVoiceTranslationUseCase;
  final ClearVoiceHistory clearVoiceHistoryUseCase;
  final VoiceTranslationRepository repository;

  final Uuid _uuid = const Uuid();
  StreamSubscription<String>? _transcriptionSubscription;
  String _currentConversationId = '';

  VoiceTranslationBloc({
    required this.startListeningUseCase,
    required this.stopListeningUseCase,
    required this.translateVoiceUseCase,
    required this.speakTextUseCase,
    required this.getVoiceHistoryUseCase,
    required this.saveVoiceTranslationUseCase,
    required this.clearVoiceHistoryUseCase,
    required this.repository,
  }) : super(const VoiceTranslationInitial()) {
    _currentConversationId = _uuid.v4();

    on<StartListeningRequested>(_onStartListeningRequested);
    on<StopListeningRequested>(_onStopListeningRequested);
    on<PartialTranscriptionReceived>(_onPartialTranscriptionReceived);
    on<TranscriptionCompleted>(_onTranscriptionCompleted);
    on<TranslateVoiceRequested>(_onTranslateVoiceRequested);
    on<SpeakTextRequested>(_onSpeakTextRequested);
    on<StopSpeakingRequested>(_onStopSpeakingRequested);
    on<DetectLanguageRequested>(_onDetectLanguageRequested);
    on<AddMessageRequested>(_onAddMessageRequested);
    on<UpdateMessageTranslation>(_onUpdateMessageTranslation);
    on<SwapLanguagesRequested>(_onSwapLanguagesRequested);
    on<SourceLanguageChanged>(_onSourceLanguageChanged);
    on<TargetLanguageChanged>(_onTargetLanguageChanged);
    on<ToggleAutoDetectMode>(_onToggleAutoDetectMode);
    on<ClearConversationRequested>(_onClearConversationRequested);
    on<LoadHistoryRequested>(_onLoadHistoryRequested);
    on<SaveConversationRequested>(_onSaveConversationRequested);
    on<ClearHistoryRequested>(_onClearHistoryRequested);
  }

  Future<void> _onStartListeningRequested(
    StartListeningRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    final result = await startListeningUseCase(
      StartListeningParams(languageCode: event.languageCode),
    );

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (stream) {
        // Listen to transcription stream
        _transcriptionSubscription = stream.listen(
          (text) {
            add(PartialTranscriptionReceived(text));
          },
          onError: (error) {
            add(const StopListeningRequested());
          },
        );

        emit(VoiceTranslationListening(
          sourceLanguage: state.sourceLanguage,
          targetLanguage: state.targetLanguage,
          autoDetectMode: state.autoDetectMode,
          messages: state.messages,
          activeListeningLanguage: event.languageCode,
        ));
      },
    );
  }

  Future<void> _onStopListeningRequested(
    StopListeningRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    await _transcriptionSubscription?.cancel();
    _transcriptionSubscription = null;

    final result = await stopListeningUseCase(NoParams());

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (finalText) {
        if (finalText.isNotEmpty) {
          add(TranscriptionCompleted(finalText));
        } else {
          emit(VoiceTranslationIdle(
            sourceLanguage: state.sourceLanguage,
            targetLanguage: state.targetLanguage,
            autoDetectMode: state.autoDetectMode,
            messages: state.messages,
          ));
        }
      },
    );
  }

  Future<void> _onPartialTranscriptionReceived(
    PartialTranscriptionReceived event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    if (state is VoiceTranslationListening) {
      emit(VoiceTranslationListening(
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
        partialTranscription: event.text,
        activeListeningLanguage: state.activeListeningLanguage,
      ));
    }
  }

  Future<void> _onTranscriptionCompleted(
    TranscriptionCompleted event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    // Auto-detect language if enabled
    if (state.autoDetectMode) {
      add(DetectLanguageRequested(event.text));
    }

    // Create user message
    final message = VoiceMessage(
      id: _uuid.v4(),
      isUser: true,
      sourceText: event.text,
      translatedText: '',
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      timestamp: DateTime.now(),
    );

    add(AddMessageRequested(message));

    // Translate the text
    add(TranslateVoiceRequested(
      text: event.text,
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
    ));
  }

  Future<void> _onTranslateVoiceRequested(
    TranslateVoiceRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationTranslating(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));

    final result = await translateVoiceUseCase(
      TranslateVoiceParams(
        text: event.text,
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
      ),
    );

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (translatedText) {
        add(UpdateMessageTranslation(translatedText));

        emit(VoiceTranslationIdle(
          sourceLanguage: state.sourceLanguage,
          targetLanguage: state.targetLanguage,
          autoDetectMode: state.autoDetectMode,
          messages: state.messages,
        ));
      },
    );
  }

  Future<void> _onSpeakTextRequested(
    SpeakTextRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationSpeaking(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));

    final result = await speakTextUseCase(
      SpeakTextParams(
        text: event.text,
        languageCode: event.languageCode,
      ),
    );

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (_) {
        emit(VoiceTranslationIdle(
          sourceLanguage: state.sourceLanguage,
          targetLanguage: state.targetLanguage,
          autoDetectMode: state.autoDetectMode,
          messages: state.messages,
        ));
      },
    );
  }

  Future<void> _onStopSpeakingRequested(
    StopSpeakingRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    await repository.stopSpeaking();

    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));
  }

  Future<void> _onDetectLanguageRequested(
    DetectLanguageRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    final result = await repository.detectLanguage(event.text);

    result.fold(
      (failure) {
        // Language detection failed, continue with current language
      },
      (detectedLanguage) {
        if (detectedLanguage != state.sourceLanguage) {
          emit(VoiceTranslationLanguageDetected(
            detectedLanguage: detectedLanguage,
            sourceLanguage: detectedLanguage,
            targetLanguage: state.targetLanguage,
            autoDetectMode: state.autoDetectMode,
            messages: state.messages,
          ));
        }
      },
    );
  }

  Future<void> _onAddMessageRequested(
    AddMessageRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    final updatedMessages = [...state.messages, event.message];

    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: updatedMessages,
    ));
  }

  Future<void> _onUpdateMessageTranslation(
    UpdateMessageTranslation event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    if (state.messages.isEmpty) return;

    final updatedMessages = [...state.messages];
    final lastIndex = updatedMessages.length - 1;

    if (updatedMessages[lastIndex].isUser) {
      updatedMessages[lastIndex] = updatedMessages[lastIndex].copyWith(
        translatedText: event.translatedText,
      );
    }

    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: updatedMessages,
    ));
  }

  Future<void> _onSwapLanguagesRequested(
    SwapLanguagesRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationIdle(
      sourceLanguage: state.targetLanguage,
      targetLanguage: state.sourceLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));
  }

  Future<void> _onSourceLanguageChanged(
    SourceLanguageChanged event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationIdle(
      sourceLanguage: event.languageCode,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));
  }

  Future<void> _onTargetLanguageChanged(
    TargetLanguageChanged event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: event.languageCode,
      autoDetectMode: state.autoDetectMode,
      messages: state.messages,
    ));
  }

  Future<void> _onToggleAutoDetectMode(
    ToggleAutoDetectMode event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: !state.autoDetectMode,
      messages: state.messages,
    ));
  }

  Future<void> _onClearConversationRequested(
    ClearConversationRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    _currentConversationId = _uuid.v4();

    emit(VoiceTranslationIdle(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      autoDetectMode: state.autoDetectMode,
      messages: const [],
    ));
  }

  Future<void> _onLoadHistoryRequested(
    LoadHistoryRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    final result = await getVoiceHistoryUseCase(
      GetVoiceHistoryParams(
        limit: event.limit,
        offset: event.offset,
      ),
    );

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (conversations) {
        emit(VoiceTranslationHistoryLoaded(
          conversations: conversations,
          sourceLanguage: state.sourceLanguage,
          targetLanguage: state.targetLanguage,
          autoDetectMode: state.autoDetectMode,
          messages: state.messages,
        ));
      },
    );
  }

  Future<void> _onSaveConversationRequested(
    SaveConversationRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    if (state.messages.isEmpty) return;

    final conversation = VoiceTranslation(
      id: _currentConversationId,
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      messages: state.messages,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await saveVoiceTranslationUseCase(
      SaveVoiceTranslationParams(conversation: conversation),
    );
  }

  Future<void> _onClearHistoryRequested(
    ClearHistoryRequested event,
    Emitter<VoiceTranslationState> emit,
  ) async {
    final result = await clearVoiceHistoryUseCase(NoParams());

    result.fold(
      (failure) => emit(VoiceTranslationError(
        message: failure.message,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
        autoDetectMode: state.autoDetectMode,
        messages: state.messages,
      )),
      (_) {
        emit(VoiceTranslationIdle(
          sourceLanguage: state.sourceLanguage,
          targetLanguage: state.targetLanguage,
          autoDetectMode: state.autoDetectMode,
          messages: state.messages,
        ));
      },
    );
  }

  @override
  Future<void> close() {
    _transcriptionSubscription?.cancel();
    return super.close();
  }
}
