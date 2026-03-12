import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/models/language.dart';
import '../../../../core/models/translation_navigation_data.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/utils/language_utils.dart';
import '../bloc/translation_bloc.dart';
import '../bloc/translation_event.dart';
import '../bloc/translation_state.dart';
import '../widgets/language_picker_modal.dart';
import '../widgets/pronunciation_guide.dart';
import 'translation_fullscreen_view.dart';

/// Pixel-perfect implementation of Text Translation screen
/// Design: dịch_văn_bản_1
/// Matches 100% with HTML design from code.html
class TextTranslationPage extends StatefulWidget {
  final Map<String, dynamic>? navigationData;

  const TextTranslationPage({
    super.key,
    this.navigationData,
  });

  @override
  State<TextTranslationPage> createState() => _TextTranslationPageState();

  /// Factory constructor for type-safe navigation
  factory TextTranslationPage.fromNavigationData(
    TranslationNavigationData data,
  ) {
    return TextTranslationPage(navigationData: data.toMap());
  }
}

class _TextTranslationPageState extends State<TextTranslationPage> {
  final TextEditingController _inputController = TextEditingController();
  late TranslationBloc _bloc;
  late TtsService _ttsService;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<TranslationBloc>();
    _ttsService = getIt<TtsService>();
    _initTts();
    _initializeFromNavigation();
  }

  /// Initialize input text and languages from navigation data
  void _initializeFromNavigation() {
    final navigationData = TranslationNavigationData.fromMap(widget.navigationData);

    if (navigationData.isValid) {
      _inputController.text = navigationData.sourceText;

      // Update language settings if provided
      if (navigationData.sourceLanguage != null) {
        _bloc.add(SourceLanguageChanged(navigationData.sourceLanguage!));
      }
      if (navigationData.targetLanguage != null) {
        _bloc.add(TargetLanguageChanged(navigationData.targetLanguage!));
      }

      // Auto-translate when coming from HomePage with text
      // Use addPostFrameCallback to ensure build is complete and mounted check is safe
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _inputController.text.trim().isNotEmpty) {
          _translate();
        }
      });
    } else {
      // Set demo text if no valid navigation data
      _inputController.text = 'Xin chào, hôm nay bạn thế nào?';
    }
  }

  void _initTts() {
    _ttsService.onStartSpeaking = () {
      // UI updates handled by TtsService internally if needed
    };
    _ttsService.onStopSpeaking = () {
      // UI updates handled by TtsService internally if needed
    };
    _ttsService.onError = (errorMsg) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $errorMsg')),
        );
      }
    };
  }

  Future<void> _speak(String text, String languageCode) async {
    try {
      await _ttsService.speak(text, languageCode);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to speak: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _bloc.close(); // CRITICAL: Dispose BLoC to prevent memory leak
    // TtsService is a lazySingleton, managed by DI container
    super.dispose();
  }

  void _translate() {
    if (_inputController.text.trim().isEmpty) return;

    _bloc.add(TranslateTextRequested(
      text: _inputController.text,
      sourceLanguage: _bloc.state.sourceLanguage,
      targetLanguage: _bloc.state.targetLanguage,
    ));
  }

  void _swapLanguages() {
    _bloc.add(SwapLanguagesRequested());
  }

  void _clearInput() {
    _inputController.clear();
    setState(() {});
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    if (data != null && data.text != null) {
      _inputController.text = data.text!;
      setState(() {});
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép'),
        duration: Duration(seconds: 1),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _shareTranslation(String sourceText, String translatedText) async {
    try {
      final sourceLanguage = LanguageData.getLanguageByCode(_bloc.state.sourceLanguage);
      final targetLanguage = LanguageData.getLanguageByCode(_bloc.state.targetLanguage);

      final shareText = '''$sourceText

➡️ $translatedText

${sourceLanguage.name} → ${targetLanguage.name}

Dịch bởi EasyTranslate AI''';

      await Share.share(
        shareText,
        subject: 'Bản dịch từ EasyTranslate AI',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi chia sẻ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showLanguagePicker({required bool isSource}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        currentLanguage: LanguageData.getLanguageByCode(
          isSource ? _bloc.state.sourceLanguage : _bloc.state.targetLanguage,
        ),
        showAutoDetect: isSource,
        onLanguageSelected: (language) {
          if (isSource) {
            _bloc.add(SourceLanguageChanged(language.code));
          } else {
            _bloc.add(TargetLanguageChanged(language.code));
          }
        },
      ),
    );
  }

  /// Build connectivity status badge
  Widget _buildConnectivityStatusBadge(TranslationState state) {
    final isOnline = state.connectivity == ConnectivityStatus.online;
    final isOffline = state.connectivity == ConnectivityStatus.offline;
    final mode = state.translationMode;

    if (isOnline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: const Color(0xFF4ADE80).withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF4ADE80),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Cloud API',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFF4ADE80),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    } else if (isOffline && mode == TranslationMode.offline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB800).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: const Color(0xFFFFB800).withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB800),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Offline Model',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFFFB800),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  /// Show dialog to download offline translation model
  void _showDownloadModelDialog(TranslationState state) {
    final targetLanguage = LanguageData.getLanguageByCode(state.targetLanguage);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text(
          'Download Offline Model',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bạn đang offline. Để dịch văn bản, vui lòng tải xuống mô hình dịch cho ${targetLanguage.name}.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kích thước mô hình: ~50MB',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Thời gian tải: 2-5 phút (WiFi)',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ngôn ngữ: ${targetLanguage.name}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Hủy',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _bloc.add(DownloadLanguageModelRequested(state.targetLanguage));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đang tải mô hình... Vui lòng không tắt ứng dụng.'),
                  backgroundColor: AppColors.primary,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tải xuống'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        // HTML: overflow-hidden h-screen w-full
        body: Column(
          children: [
            // Header / Navigation
            // HTML: px-5 pt-14 pb-4
            _buildHeader(context),

            // Language Switcher Pill
            // HTML: px-5 pb-4 shrink-0
            _buildLanguageSwitcher(),

            // Scrollable Content Area
            // HTML: flex-1 overflow-y-auto px-5 pb-24 flex flex-col gap-5
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96), // px-5 pb-24
                child: BlocConsumer<TranslationBloc, TranslationState>(
                  listener: (context, state) {
                    // Show error feedback via SnackBar
                    if (state is TranslationError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(state.message)),
                            ],
                          ),
                          backgroundColor: AppColors.error,
                          action: SnackBarAction(
                            label: 'Thử lại',
                            textColor: Colors.white,
                            onPressed: _translate,
                          ),
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
                        // Source Input Card
                        _buildSourceInputCard(),

                        // Floating Action / Divider
                        // HTML: flex justify-center -my-3 relative z-10
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12), // -my-3
                          child: _buildTranslateButton(state),
                        ),

                        // Target Output Card (if translated) or Error Card
                        if (state is TranslationSuccess)
                          _buildTargetOutputCard(state)
                        else if (state is TranslationError)
                          _buildErrorCard(state),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),

        // Bottom Tab Bar
        // HTML: absolute bottom-0 bg-white/95 dark:bg-[#101922]/95 backdrop-blur-md
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  /// Header
  /// HTML: px-5 pt-14 pb-4
  Widget _buildHeader(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), // px-5 pb-4, reduced top padding since SafeArea handles status bar
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 40), // w-10 spacer for centering

            // Title
            // HTML: text-[19px] font-bold tracking-tight
            const Text(
              'Dịch Văn bản',
              style: TextStyle(
                fontSize: 19, // text-[19px]
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5, // tracking-tight
                color: AppColors.textPrimary,
              ),
            ),

            // History Button
            // HTML: size-9 rounded-full
            IconButton(
              onPressed: () => context.push(AppConstants.routeHistory),
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(
                Icons.history,
                size: 24,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Language Switcher Pill
  /// HTML: rounded-full p-1.5 shadow dark:shadow-none border
  Widget _buildLanguageSwitcher() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), // px-5 pb-4
      child: BlocBuilder<TranslationBloc, TranslationState>(
        builder: (context, state) {
          final sourceLanguage = LanguageData.getLanguageByCode(state.sourceLanguage);
          final targetLanguage = LanguageData.getLanguageByCode(state.targetLanguage);

          return Container(
            padding: const EdgeInsets.all(6), // p-1.5
            decoration: BoxDecoration(
              color: AppColors.surfaceDark, // dark:bg-surface-dark
              borderRadius: BorderRadius.circular(9999), // rounded-full
              border: Border.all(
                color: AppColors.borderSlate700, // dark:border-gray-800
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Source Language Button
                Expanded(
                  child: InkWell(
                    onTap: () => _showLanguagePicker(isSource: true),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10, // py-2.5
                        horizontal: 16, // px-4
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1), // bg-primary/10
                        borderRadius: BorderRadius.circular(9999), // rounded-full
                      ),
                      child: Text(
                        sourceLanguage.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15, // text-[15px]
                          fontWeight: FontWeight.w600, // font-semibold
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),

                // Swap Button
                // HTML: mx-1 size-10 rounded-full
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4), // mx-1
                  child: IconButton(
                    onPressed: _swapLanguages,
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(40, 40), // size-10
                    ),
                    icon: const Icon(
                      Icons.swap_horiz,
                      size: 22, // text-[22px]
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                // Target Language Button
                Expanded(
                  child: InkWell(
                    onTap: () => _showLanguagePicker(isSource: false),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10, // py-2.5
                        horizontal: 16, // px-4
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(9999), // rounded-full
                      ),
                      child: Text(
                        targetLanguage.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15, // text-[15px]
                          fontWeight: FontWeight.w500, // font-medium
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Source Input Card
  /// HTML: rounded-3xl p-5 shadow-sm min-h-[200px] border
  Widget _buildSourceInputCard() {
    return Container(
      padding: const EdgeInsets.all(20), // p-5
      decoration: BoxDecoration(
        color: AppColors.surfaceDark, // dark:bg-surface-dark
        borderRadius: BorderRadius.circular(24), // rounded-3xl
        border: Border.all(
          color: AppColors.borderSlate700, // dark:border-gray-800
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          // HTML: flex justify-between items-center mb-3
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label
              // HTML: text-[11px] font-bold uppercase tracking-widest
              const Text(
                'NGÔN NGỮ GỐC',
                style: TextStyle(
                  fontSize: 11, // text-[11px]
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5, // tracking-widest
                  color: AppColors.textSecondary,
                ),
              ),

              // Clear Button
              if (_inputController.text.isNotEmpty)
                IconButton(
                  onPressed: _clearInput,
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(4), // p-1
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(
                    Icons.close,
                    size: 20, // text-[20px]
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12), // mb-3

          // Textarea
          // HTML: text-[22px] leading-relaxed min-h-[120px]
          TextField(
            controller: _inputController,
            maxLines: null,
            minLines: 5,
            maxLength: 5000,
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null, // Hide default counter
            style: const TextStyle(
              fontSize: 22, // text-[22px]
              height: 1.5, // leading-relaxed
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Nhập văn bản tại đây...',
              hintStyle: const TextStyle(
                fontSize: 22,
                color: AppColors.textHint, // dark:placeholder:text-gray-600
              ),
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (value) => setState(() {}),
          ),

          const SizedBox(height: 16), // mt-4

          // Actions Row
          // HTML: flex justify-between items-center
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Paste Button
              // HTML: px-3 py-1.5 rounded-lg bg-gray-50 dark:bg-black/20
              TextButton.icon(
                onPressed: _pasteFromClipboard,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.2), // dark:bg-black/20
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-3
                    vertical: 6, // py-1.5
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                ),
                icon: const Icon(
                  Icons.content_paste,
                  size: 16, // text-[16px]
                  color: AppColors.textSecondary,
                ),
                label: const Text(
                  'Dán',
                  style: TextStyle(
                    fontSize: 12, // text-xs
                    fontWeight: FontWeight.w500, // font-medium
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              // Character Count
              // HTML: text-xs font-medium
              Text(
                '${_inputController.text.length} / 5000',
                style: const TextStyle(
                  fontSize: 12, // text-xs
                  fontWeight: FontWeight.w500, // font-medium
                  color: AppColors.textHint, // dark:text-gray-600
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Translate Button (Floating Action)
  /// HTML: size-14 rounded-full bg-primary shadow-lg shadow-primary/30
  Widget _buildTranslateButton(TranslationState state) {
    final isLoading = state is TranslationLoading;
    final isOffline = state.connectivity == ConnectivityStatus.offline;
    final hasOfflineModel = state.hasOfflineModel;

    // If offline and no model available, show download button instead
    if (isOffline && !hasOfflineModel && !isLoading) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.error,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.error.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showDownloadModelDialog(state),
            borderRadius: BorderRadius.circular(28),
            child: const Center(
              child: Icon(
                Icons.cloud_download,
                size: 26,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 56, // size-14
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle, // rounded-full
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3), // shadow-primary/30
            blurRadius: 20, // shadow-lg
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : _translate,
          borderRadius: BorderRadius.circular(28),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.translate,
                    size: 26, // text-[26px]
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }

  /// Target Output Card
  /// HTML: bg-[#f0f7ff] dark:bg-[#15202b] rounded-3xl p-5 min-h-[220px] border border-blue-50 dark:border-[#1e2d3d]
  Widget _buildTargetOutputCard(TranslationSuccess state) {
    return Container(
      padding: const EdgeInsets.all(20), // p-5
      decoration: BoxDecoration(
        color: const Color(0xFF15202B), // dark:bg-[#15202b]
        borderRadius: BorderRadius.circular(24), // rounded-3xl
        border: Border.all(
          color: const Color(0xFF1E2D3D), // dark:border-[#1e2d3d]
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          // HTML: flex justify-between items-center mb-4
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label
                  // HTML: text-[11px] font-bold text-primary uppercase tracking-widest
                  const Text(
                    'BẢN DỊCH',
                    style: TextStyle(
                      fontSize: 11, // text-[11px]
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5, // tracking-widest
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Connectivity status indicator
                  _buildConnectivityStatusBadge(state),
                ],
              ),

              // Status Indicator
              // HTML: size-2 rounded-full bg-green-400 animate-pulse
              Container(
                width: 8, // size-2
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF4ADE80), // bg-green-400
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16), // mb-4

          // Translated Text
          // HTML: text-[22px] leading-relaxed font-medium
          Text(
            state.translation.translatedText,
            style: const TextStyle(
              fontSize: 22, // text-[22px]
              height: 1.5, // leading-relaxed
              fontWeight: FontWeight.w500, // font-medium
              color: AppColors.textPrimary,
            ),
          ),

          // Pronunciation guide (IPA)
          PronunciationGuide(pronunciation: state.translation.pronunciation),

          const SizedBox(height: 24), // mt-6

          // Action Toolbar
          // HTML: grid grid-cols-4 gap-2 pt-4 border-t
          Container(
            padding: const EdgeInsets.only(top: 16), // pt-4
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFF1E2D3D), // dark:border-[#1e2d3d]
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: Icons.volume_up,
                  label: 'Nghe',
                  onPressed: () {
                    final languageCode = LanguageUtils.getLanguageCode(state.targetLanguage);
                    _speak(state.translation.translatedText, languageCode);
                  },
                ),
                _buildActionButton(
                  icon: Icons.content_copy,
                  label: 'Sao chép',
                  onPressed: () => _copyToClipboard(state.translation.translatedText),
                ),
                _buildActionButton(
                  icon: Icons.share,
                  label: 'Chia sẻ',
                  onPressed: () => _shareTranslation(
                    state.translation.sourceText,
                    state.translation.translatedText,
                  ),
                ),
                _buildActionButton(
                  icon: Icons.fullscreen,
                  label: 'Phóng to',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TranslationFullscreenView(
                          sourceText: state.translation.sourceText,
                          translatedText: state.translation.translatedText,
                          sourceLanguage: _bloc.state.sourceLanguage,
                          targetLanguage: _bloc.state.targetLanguage,
                          pronunciation: state.translation.pronunciation,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Error Card
  /// Shows when translation fails with retry option
  Widget _buildErrorCard(TranslationError state) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24), // rounded-3xl
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          const Text(
            'Không thể dịch văn bản',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _translate,
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Action Button
  /// HTML: flex flex-col items-center gap-1 group
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Icon Circle
            // HTML: size-10 rounded-full bg-white dark:bg-white/5 shadow-sm
            Container(
              width: 40, // size-10
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05), // dark:bg-white/5
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 22, // text-[22px]
                color: icon == Icons.volume_up
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 4), // gap-1

            // Label
            // HTML: text-[10px] font-medium
            Text(
              label,
              style: const TextStyle(
                fontSize: 10, // text-[10px]
                fontWeight: FontWeight.w500, // font-medium
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom Tab Bar
  /// HTML: bg-white/95 dark:bg-[#101922]/95 backdrop-blur-md border-t pb-8 pt-3 px-2
  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.95), // dark:bg-[#101922]/95
        border: const Border(
          top: BorderSide(
            color: AppColors.borderSlate700,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 32), // px-2 pt-3 pb-8
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.translate,
                label: 'Dịch',
                isSelected: true,
                filled: true,
                onTap: () {},
              ),
              _buildNavItem(
                icon: Icons.mic,
                label: 'Giọng nói',
                isSelected: false,
                onTap: () => context.push(AppConstants.routeVoiceTranslation),
              ),
              _buildNavItem(
                icon: Icons.photo_camera,
                label: 'Camera',
                isSelected: false,
                onTap: () => context.push(AppConstants.routeCameraTranslation),
              ),
              _buildNavItem(
                icon: Icons.forum,
                label: 'Hội thoại',
                isSelected: false,
                onTap: () => context.push(AppConstants.routeVoiceTranslation),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build single navigation item
  /// HTML: flex flex-col items-center gap-1 p-2 w-16
  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 64, // w-16
        padding: const EdgeInsets.all(8), // p-2
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26, // text-[26px]
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fill: filled && isSelected ? 1.0 : 0.0,
            ),
            const SizedBox(height: 4), // gap-1
            Text(
              label,
              style: TextStyle(
                fontSize: 10, // text-[10px]
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
