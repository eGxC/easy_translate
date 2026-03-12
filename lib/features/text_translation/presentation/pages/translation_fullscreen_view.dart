import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/utils/language_utils.dart';
import '../widgets/pronunciation_guide.dart';

/// Fullscreen Translation View
/// Shows translated text in large, readable format with minimal UI chrome
/// Provides copy, share, and TTS functionality
class TranslationFullscreenView extends StatefulWidget {
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final String? pronunciation;

  const TranslationFullscreenView({
    super.key,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.pronunciation,
  });

  @override
  State<TranslationFullscreenView> createState() =>
      _TranslationFullscreenViewState();
}

class _TranslationFullscreenViewState extends State<TranslationFullscreenView> {
  late TtsService _ttsService;
  bool _isSpeaking = false;
  bool _showSourceText = false; // Toggle between source and translated

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    _ttsService = GetIt.instance<TtsService>();
    _ttsService.onStartSpeaking = () {
      if (mounted) {
        setState(() => _isSpeaking = true);
      }
    };
    _ttsService.onStopSpeaking = () {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    };
    _ttsService.onError = (errorMsg) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $errorMsg')),
        );
      }
    };
  }

  @override
  void dispose() {
    // TtsService is a lazySingleton, managed by DI container
    super.dispose();
  }

  Future<void> _speak(String textToSpeak, String languageCode) async {
    try {
      await _ttsService.speak(textToSpeak, languageCode);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to speak: $e')),
        );
      }
    }
  }

  void _copyText() {
    final text = _showSourceText ? widget.sourceText : widget.translatedText;
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép'),
        duration: Duration(seconds: 1),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _toggleTextView() {
    setState(() => _showSourceText = !_showSourceText);
  }

  @override
  Widget build(BuildContext context) {
    final currentText = _showSourceText ? widget.sourceText : widget.translatedText;
    final currentLanguage = _showSourceText ? widget.sourceLanguage : widget.targetLanguage;
    final languageCode = LanguageUtils.getLanguageCode(currentLanguage);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_copy, color: AppColors.textPrimary),
            onPressed: _copyText,
            tooltip: 'Sao chép',
          ),
          IconButton(
            icon: Icon(
              _isSpeaking ? Icons.stop_circle : Icons.volume_up,
              color: AppColors.primary,
            ),
            onPressed: () => _speak(currentText, languageCode),
            tooltip: _isSpeaking ? 'Dừng' : 'Nghe',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Language Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.borderSlate700.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    currentLanguage,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: _toggleTextView,
                    child: Icon(
                      _showSourceText ? Icons.arrow_downward : Icons.arrow_upward,
                      color: _showSourceText ? AppColors.primary : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Main Translation Text - Large and Centered
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 42, // Large, highly readable
                          fontWeight: FontWeight.w500,
                          height: 1.6,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      // Show pronunciation only for translated text
                      if (!_showSourceText)
                        PronunciationGuide(
                          pronunciation: widget.pronunciation,
                          topPadding: 16,
                          fontSize: 16,
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer with Additional Text Display
            if (widget.sourceText != widget.translatedText)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderSlate700.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: GestureDetector(
                  onTap: _toggleTextView,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _showSourceText ? 'Bản dịch:' : 'Văn bản gốc:',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _showSourceText ? widget.translatedText : widget.sourceText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
