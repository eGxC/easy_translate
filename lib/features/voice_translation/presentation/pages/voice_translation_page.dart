import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/language.dart';
import '../../../../core/di/injection.dart';
import '../../../text_translation/presentation/widgets/language_picker_modal.dart';
import '../bloc/voice_translation_bloc.dart';
import '../bloc/voice_translation_event.dart';
import '../bloc/voice_translation_state.dart';

/// Pixel-perfect implementation of Voice Translation screen
/// Design: dịch_giọng_nói_&_hội_thoại
/// Matches 100% with HTML design from code.html
/// Now using Clean Architecture with BLoC pattern
class VoiceTranslationPage extends StatelessWidget {
  const VoiceTranslationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<VoiceTranslationBloc>(),
      child: const _VoiceTranslationView(),
    );
  }
}

class _VoiceTranslationView extends StatefulWidget {
  const _VoiceTranslationView();

  @override
  State<_VoiceTranslationView> createState() => _VoiceTranslationViewState();
}

class _VoiceTranslationViewState extends State<_VoiceTranslationView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép vào clipboard'),
          duration: Duration(milliseconds: 1500),
        ),
      );
    }
  }

  void _showLanguagePicker({required bool isSource}) {
    final bloc = context.read<VoiceTranslationBloc>();
    final state = bloc.state;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        currentLanguage: LanguageData.getLanguageByCode(
          isSource ? state.sourceLanguage : state.targetLanguage,
        ),
        showAutoDetect: false,
        onLanguageSelected: (language) {
          if (isSource) {
            bloc.add(SourceLanguageChanged(language.code));
          } else {
            bloc.add(TargetLanguageChanged(language.code));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<VoiceTranslationBloc, VoiceTranslationState>(
        listener: (context, state) {
          // Show errors
          if (state is VoiceTranslationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }

          // Scroll to bottom when new messages arrive
          if (state.messages.isNotEmpty) {
            _scrollToBottom();
          }
        },
        child: Column(
          children: [
            // Top App Bar
            _buildTopBar(),

            // Language Selector
            _buildLanguageSelector(),

            // Conversation Area
            Expanded(
              child: _buildConversationArea(),
            ),

            // Bottom Controls
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  /// Top App Bar
  Widget _buildTopBar() {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.background,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
              ),
            ),

            // Title
            const Expanded(
              child: Text(
                'Voice Translate',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),

            // Empty space for right alignment
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  /// Language Selector
  Widget _buildLanguageSelector() {
    return BlocBuilder<VoiceTranslationBloc, VoiceTranslationState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(
            color: AppColors.background,
          ),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF1F2933),
              border: Border.all(
                color: const Color(0xFF334155),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(9999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 2,
                ),
              ],
            ),
            child: Row(
              children: [
                // Language 1 Button
                Expanded(
                  child: InkWell(
                    onTap: () => _showLanguagePicker(isSource: true),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(9999),
                      bottomLeft: Radius.circular(9999),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        LanguageData.getLanguageByCode(state.sourceLanguage).nativeName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ),
                ),

                // Swap Button
                Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF233648),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () {
                      context.read<VoiceTranslationBloc>().add(
                            const SwapLanguagesRequested(),
                          );
                    },
                    child: const Icon(
                      Icons.sync_alt,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                ),

                // Language 2 Button
                Expanded(
                  child: InkWell(
                    onTap: () => _showLanguagePicker(isSource: false),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(9999),
                      bottomRight: Radius.circular(9999),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        LanguageData.getLanguageByCode(state.targetLanguage).nativeName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Conversation Area with message bubbles
  Widget _buildConversationArea() {
    return BlocBuilder<VoiceTranslationBloc, VoiceTranslationState>(
      builder: (context, state) {
        return Container(
          color: AppColors.background,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: state.messages.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                // Date Divider
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF233648).withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF92ADC9),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final message = state.messages[index - 1];
              return _buildMessageBubble(message, state);
            },
          ),
        );
      },
    );
  }

  /// Message Bubble Widget
  Widget _buildMessageBubble(dynamic message, VoiceTranslationState state) {
    if (message.isUser) {
      // User Message (Right)
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          message.sourceText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFBFDBFE),
                            height: 1.4,
                          ),
                        ),
                        if (message.translatedText.isNotEmpty) ...[
                          Container(
                            height: 1,
                            width: double.infinity,
                            color: Colors.white.withValues(alpha: 0.2),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          Text(
                            message.translatedText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () {
                          _copyToClipboard(message.translatedText);
                        },
                        child: const Icon(
                          Icons.content_copy,
                          color: Color(0xFF92ADC9),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: () {
                          context.read<VoiceTranslationBloc>().add(
                                SpeakTextRequested(
                                  text: message.translatedText,
                                  languageCode: state.targetLanguage,
                                ),
                              );
                        },
                        child: const Icon(
                          Icons.volume_up,
                          color: Color(0xFF92ADC9),
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      // Partner Message (Left) - Not used in current implementation
      return const SizedBox.shrink();
    }
  }

  /// Bottom Controls
  Widget _buildBottomControls() {
    return BlocBuilder<VoiceTranslationBloc, VoiceTranslationState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0D141C),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
            border: const Border(
              top: BorderSide(
                color: Color(0xFF334155),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Real-time transcription display
                  if (state.isListening && state.partialTranscription != null && state.partialTranscription!.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F2933),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.graphic_eq,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.partialTranscription!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Microphone Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Source Language Microphone
                      _buildMicrophoneButton(
                        label: LanguageData.getLanguageByCode(state.sourceLanguage).nativeName,
                        languageCode: state.sourceLanguage,
                        isActive: state.isListening && state.activeListeningLanguage == state.sourceLanguage,
                        isSource: true,
                        state: state,
                      ),

                      // Auto Detect Mode Toggle (Center)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: state.autoDetectMode ? AppColors.primary : const Color(0xFF334155),
                              boxShadow: [
                                BoxShadow(
                                  color: state.autoDetectMode
                                      ? AppColors.primary.withValues(alpha: 0.3)
                                      : Colors.transparent,
                                  blurRadius: 16,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: InkWell(
                              onTap: () {
                                context.read<VoiceTranslationBloc>().add(
                                      const ToggleAutoDetectMode(),
                                    );
                              },
                              child: Icon(
                                state.autoDetectMode ? Icons.language : Icons.language_outlined,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.autoDetectMode ? 'AUTO' : 'MANUAL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: state.autoDetectMode ? AppColors.primary : const Color(0xFF92ADC9),
                            ),
                          ),
                        ],
                      ),

                      // Target Language Microphone
                      _buildMicrophoneButton(
                        label: LanguageData.getLanguageByCode(state.targetLanguage).nativeName,
                        languageCode: state.targetLanguage,
                        isActive: state.isListening && state.activeListeningLanguage == state.targetLanguage,
                        isSource: false,
                        state: state,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build Microphone Button
  Widget _buildMicrophoneButton({
    required String label,
    required String languageCode,
    required bool isActive,
    required bool isSource,
    required VoiceTranslationState state,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            final bloc = context.read<VoiceTranslationBloc>();
            if (state.isListening) {
              bloc.add(const StopListeningRequested());
            } else {
              // Start listening with the appropriate language
              bloc.add(StartListeningRequested(languageCode: languageCode));
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? AppColors.primary.withValues(alpha: 0.2) : const Color(0xFF1F2933),
              border: Border.all(
                color: isActive ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.4)
                      : Colors.black.withValues(alpha: 0.2),
                  blurRadius: isActive ? 16 : 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulse animation when listening
                if (isActive)
                  _PulseAnimation(color: AppColors.primary),
                Icon(
                  isActive ? Icons.mic : Icons.mic_none,
                  color: isActive ? AppColors.primary : AppColors.textPrimary,
                  size: 32,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.primary : const Color(0xFF94A3B8),
          ),
        ),
        if (isActive)
          const Text(
            'Đang nghe...',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
      ],
    );
  }
}

/// Pulse Animation for Microphone
class _PulseAnimation extends StatefulWidget {
  final Color color;

  const _PulseAnimation({required this.color});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 60 * _animation.value,
          height: 60 * _animation.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.3 * (1.2 - _animation.value)),
          ),
        );
      },
    );
  }
}
