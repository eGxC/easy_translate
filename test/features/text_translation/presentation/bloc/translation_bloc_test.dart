import 'package:bloc_test/bloc_test.dart';
import 'package:easy_translate/core/services/offline_translation_service.dart';
import 'package:easy_translate/core/services/translation_service_provider.dart';
import 'package:easy_translate/features/auth/domain/usecases/get_current_user.dart';
import 'package:easy_translate/features/text_translation/domain/entities/translation.dart';
import 'package:easy_translate/features/text_translation/domain/usecases/translate_text.dart';
import 'package:easy_translate/features/text_translation/presentation/bloc/translation_bloc.dart';
import 'package:easy_translate/features/text_translation/presentation/bloc/translation_event.dart';
import 'package:easy_translate/features/text_translation/presentation/bloc/translation_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTranslateText extends Mock implements TranslateText {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockOfflineTranslationService extends Mock
    implements OfflineTranslationService {}

class MockTranslationServiceProvider extends Mock
    implements TranslationServiceProvider {}

class FakeTranslateTextParams extends Fake implements TranslateTextParams {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TranslationBloc translationBloc;
  late MockTranslateText mockTranslateText;
  late MockGetCurrentUser mockGetCurrentUser;
  late MockOfflineTranslationService mockOfflineService;
  late MockTranslationServiceProvider mockServiceProvider;

  final tTranslation = Translation(
    id: '1',
    sourceText: 'Hello',
    translatedText: 'Xin chào',
    sourceLanguage: 'en',
    targetLanguage: 'vi',
    timestamp: DateTime.now(),
    pronunciation: 'sin chao',
  );

  setUpAll(() {
    registerFallbackValue(FakeTranslateTextParams());

    // Mock the connectivity platform channel
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'check') {
          return ['wifi'];
        }
        return null;
      },
    );

    // Mock the event channel for connectivity changes
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (MethodCall methodCall) async {
        return null;
      },
    );
  });

  setUp(() {
    mockTranslateText = MockTranslateText();
    mockGetCurrentUser = MockGetCurrentUser();
    mockOfflineService = MockOfflineTranslationService();
    mockServiceProvider = MockTranslationServiceProvider();

    // Default stubs
    when(() => mockOfflineService.isModelAvailable(any(), any()))
        .thenAnswer((_) async => false);

    translationBloc = TranslationBloc(
      mockTranslateText,
      mockGetCurrentUser,
      mockOfflineService,
      mockServiceProvider,
    );
  });

  tearDown(() async {
    await translationBloc.close();
  });

  group('TranslationBloc', () {
    test('initial state is TranslationInitial', () {
      expect(translationBloc.state, isA<TranslationInitial>());
      expect(translationBloc.state.sourceLanguage, 'vi');
      expect(translationBloc.state.targetLanguage, 'en');
    });

    group('SwapLanguagesRequested', () {
      blocTest<TranslationBloc, TranslationState>(
        'swaps source and target languages',
        build: () => translationBloc,
        seed: () => TranslationSuccess(
          translation: tTranslation,
          sourceLanguage: 'en',
          targetLanguage: 'vi',
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: false,
        ),
        act: (bloc) => bloc.add(SwapLanguagesRequested()),
        expect: () => [
          isA<TranslationSuccess>()
              .having((state) => state.sourceLanguage, 'sourceLanguage', 'vi')
              .having((state) => state.targetLanguage, 'targetLanguage', 'en'),
        ],
      );

      blocTest<TranslationBloc, TranslationState>(
        'does not swap when source is auto',
        build: () => translationBloc,
        seed: () => const TranslationInitial(
          sourceLanguage: 'auto',
          targetLanguage: 'vi',
          connectivity: ConnectivityStatus.online,
          hasOfflineModel: false,
        ),
        act: (bloc) => bloc.add(SwapLanguagesRequested()),
        expect: () => [], // No state change expected
      );
    });

    group('ClearTranslationRequested', () {
      blocTest<TranslationBloc, TranslationState>(
        'clears translation and returns to initial state',
        build: () => translationBloc,
        seed: () => TranslationSuccess(
          translation: tTranslation,
          sourceLanguage: 'en',
          targetLanguage: 'vi',
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: false,
        ),
        act: (bloc) => bloc.add(ClearTranslationRequested()),
        expect: () => [
          isA<TranslationInitial>()
              .having((state) => state.sourceLanguage, 'sourceLanguage', 'en')
              .having((state) => state.targetLanguage, 'targetLanguage', 'vi'),
        ],
      );
    });

    group('SourceLanguageChanged', () {
      blocTest<TranslationBloc, TranslationState>(
        'changes source language while maintaining state',
        build: () => translationBloc,
        seed: () => TranslationSuccess(
          translation: tTranslation,
          sourceLanguage: 'en',
          targetLanguage: 'vi',
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: false,
        ),
        act: (bloc) => bloc.add(const SourceLanguageChanged('fr')),
        expect: () => [
          isA<TranslationSuccess>()
              .having((state) => state.sourceLanguage, 'sourceLanguage', 'fr')
              .having((state) => state.targetLanguage, 'targetLanguage', 'vi'),
        ],
      );
    });

    group('TargetLanguageChanged', () {
      blocTest<TranslationBloc, TranslationState>(
        'changes target language while maintaining state',
        build: () => translationBloc,
        seed: () => TranslationSuccess(
          translation: tTranslation,
          sourceLanguage: 'en',
          targetLanguage: 'vi',
          connectivity: ConnectivityStatus.online,
          translationMode: TranslationMode.online,
          hasOfflineModel: false,
        ),
        act: (bloc) => bloc.add(const TargetLanguageChanged('ja')),
        expect: () => [
          isA<TranslationSuccess>()
              .having((state) => state.sourceLanguage, 'sourceLanguage', 'en')
              .having((state) => state.targetLanguage, 'targetLanguage', 'ja'),
        ],
      );
    });

    group('ConnectivityStatusChanged', () {
      blocTest<TranslationBloc, TranslationState>(
        'updates connectivity status to online',
        build: () => translationBloc,
        act: (bloc) =>
            bloc.add(const ConnectivityStatusChanged(ConnectivityStatus.online)),
        expect: () => [
          isA<TranslationInitial>().having((state) => state.connectivity,
              'connectivity', ConnectivityStatus.online),
        ],
      );

      blocTest<TranslationBloc, TranslationState>(
        'updates connectivity status to offline',
        build: () => translationBloc,
        act: (bloc) => bloc
            .add(const ConnectivityStatusChanged(ConnectivityStatus.offline)),
        expect: () => [
          isA<TranslationInitial>().having((state) => state.connectivity,
              'connectivity', ConnectivityStatus.offline),
        ],
      );
    });

    group('OfflineModelStatusChanged', () {
      blocTest<TranslationBloc, TranslationState>(
        'updates offline model availability',
        build: () => translationBloc,
        act: (bloc) => bloc.add(const OfflineModelStatusChanged(
          languageCode: 'vi',
          isAvailable: true,
        )),
        expect: () => [
          isA<TranslationInitial>()
              .having((state) => state.hasOfflineModel, 'hasOfflineModel', true),
        ],
      );
    });
  });
}
