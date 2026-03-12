import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/translation_navigation_data.dart';
import '../widgets/language_picker_modal.dart';

/// Pixel-perfect implementation of Home screen
/// Design: màn_hình_chính_easytranslate_ai
/// Matches 100% with HTML design from code.html
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _textController = TextEditingController();
  String _sourceLanguage = 'English';
  String _targetLanguage = 'Vietnamese';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData('text/plain');
      if (data != null && data.text != null && data.text!.isNotEmpty) {
        setState(() {
          _textController.text = data.text!;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pasted from clipboard'),
              duration: Duration(milliseconds: 800),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to paste: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
    });
  }

  void _showLanguagePicker(bool isSourceLanguage) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      builder: (context) => LanguagePickerModal(
        selectedLanguage: isSourceLanguage ? _sourceLanguage : _targetLanguage,
        isSourceLanguage: isSourceLanguage,
        onLanguageSelected: (language) {
          setState(() {
            if (isSourceLanguage) {
              _sourceLanguage = language;
            } else {
              _targetLanguage = language;
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header - matches HTML header section
          _buildHeader(),

          // Main Content - Expanded to fill space before bottom nav
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20), // px-5
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24), // gap-6

                  // Translation Card (Input Area)
                  _buildTranslationCard(),

                  const SizedBox(height: 24), // gap-6

                  // Features Grid
                  _buildFeaturesSection(),

                  const SizedBox(height: 24), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
      // Bottom Navigation - fixed at bottom
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  /// Header
  /// HTML: header with px-5 py-4
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16), // px-5 py-4
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // App Title
            // HTML: text-xl font-bold tracking-tight
            const Text(
              'EasyTranslate AI',
              style: TextStyle(
                fontSize: 20, // text-xl
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5, // tracking-tight
                color: AppColors.textPrimary,
              ),
            ),

            // History Button
            // HTML: w-10 h-10 rounded-full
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

  /// Translation Card (Input Area)
  /// HTML: shadow-lg rounded-2xl bg-surface-light dark:bg-[#1e293b]
  Widget _buildTranslationCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // dark:bg-[#1e293b] - exact from HTML
        borderRadius: BorderRadius.circular(16), // rounded-2xl
        border: Border.all(
          color: const Color(0xFF334155), // border-slate-800
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Language Selector Bar
          _buildLanguageSelector(),

          // Text Input Area
          _buildTextInput(),
        ],
      ),
    );
  }

  /// Language Selector Bar
  /// HTML: border-b bg-slate-50 dark:bg-[#16202c]
  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.all(8), // p-2
      decoration: BoxDecoration(
        color: const Color(0xFF16202C), // dark:bg-[#16202c] - exact from HTML
        border: const Border(
          bottom: BorderSide(
            color: Color(0xFF334155), // border-slate-800 dark mode
            width: 1,
          ),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          // Source Language Button
          Expanded(
            child: InkWell(
              onTap: () => _showLanguagePicker(true),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10), // py-2.5
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8), // rounded-lg
                ),
                child: Text(
                  _sourceLanguage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600, // font-semibold
                  ),
                ),
              ),
            ),
          ),

          // Swap Button
          // HTML: w-10 h-10 rounded-full
          IconButton(
            onPressed: _swapLanguages,
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(
              Icons.swap_horiz,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),

          // Target Language Button
          Expanded(
            child: InkWell(
              onTap: () => _showLanguagePicker(false),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10), // py-2.5
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8), // rounded-lg
                ),
                child: Text(
                  _targetLanguage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600, // font-semibold
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Text Input Area
  /// HTML: textarea with min-h-[50px] and quick actions
  Widget _buildTextInput() {
    return Column(
      children: [
        // Textarea
        TextField(
          controller: _textController,
          maxLines: 2,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18, // text-lg
            height: 1.6, // leading-relaxed
          ),
          decoration: InputDecoration(
            hintText: 'Enter text to translate...',
            hintStyle: const TextStyle(
              color: Color(0xFF64748B), // placeholder:text-slate-500
              fontSize: 18,
            ),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: true,
            fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.all(20), // p-5
          ),
        ),

        // Quick Actions
        // HTML: flex items-center justify-between px-4 pb-4
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // px-4 pb-4
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Paste Button
              IconButton(
                onPressed: _pasteFromClipboard,
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(8), // p-2
                ),
                icon: const Icon(
                  Icons.content_paste,
                  size: 24,
                  color: AppColors.textSecondary,
                ),
              ),

              // Translate Button
              // HTML: bg-primary px-6 py-2 rounded-full shadow-md
              ElevatedButton(
                onPressed: () {
                  final navigationData = TranslationNavigationData(
                    sourceText: _textController.text,
                    sourceLanguage: _sourceLanguage,
                    targetLanguage: _targetLanguage,
                  );
                  context.push(
                    AppConstants.routeTextTranslation,
                    extra: navigationData.toMap(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24, // px-6
                    vertical: 8, // py-2
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999), // rounded-full
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.2),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Translate',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500, // font-medium
                      ),
                    ),
                    SizedBox(width: 8), // gap-2
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Features Section (Translation Modes)
  /// HTML: grid grid-cols-2 gap-3
  Widget _buildFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        // HTML: text-sm font-semibold uppercase tracking-wider mb-3
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4), // px-1
          child: Text(
            'TRANSLATION MODES',
            style: TextStyle(
              fontSize: 12, // text-sm
              fontWeight: FontWeight.w600, // font-semibold
              color: AppColors.textSecondary,
              letterSpacing: 1.5, // tracking-wider
            ),
          ),
        ),

        const SizedBox(height: 12), // mb-3

        // Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12, // gap-3
          crossAxisSpacing: 12, // gap-3
          childAspectRatio: 1.4, // h-36 with width
          children: [
            _TranslationModeCard(
              title: 'Voice',
              icon: Icons.mic,
              backgroundImage: 'assets/images/modes/voice_bg.jpg',
              gradient: AppColors.voiceModeGradient,
              onTap: () => context.push(AppConstants.routeVoiceTranslation),
            ),
            _TranslationModeCard(
              title: 'Camera',
              icon: Icons.photo_camera,
              backgroundImage: 'assets/images/modes/camera_bg.jpg',
              gradient: AppColors.cameraModeGradient,
              onTap: () => context.push(
                AppConstants.routeCameraTranslation,
                extra: 'Text',
              ),
            ),
            _TranslationModeCard(
              title: 'Conversation',
              icon: Icons.forum,
              backgroundImage: 'assets/images/modes/conversation_bg.jpg',
              gradient: AppColors.conversationModeGradient,
              onTap: () => context.push(AppConstants.routeVoiceTranslation),
            ),
            _TranslationModeCard(
              title: 'Subtitle',
              icon: Icons.subtitles,
              backgroundImage: 'assets/images/modes/subtitle_bg.jpg',
              gradient: AppColors.subtitleModeGradient,
              onTap: () => context.push(
                AppConstants.routeARSubtitle,
                extra: 'Live Subtitle',
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Bottom Navigation
  /// HTML: fixed bottom-0 bg-surface-light dark:bg-[#16202c] border-t
  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF16202C), // dark:bg-[#16202c] - exact from HTML
        border: Border(
          top: BorderSide(
            color: Color(0xFF334155), // border-slate-800
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), // px-6 pt-2 pb-4
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(
                icon: Icons.home,
                label: 'Home',
                isSelected: true, // Always selected on home page
                filled: true, // HTML uses FILL variation
                onTap: () {}, // No-op - already on home
              ),
              _buildNavItem(
                icon: Icons.star,
                label: 'Saved',
                isSelected: false,
                onTap: () => context.push(AppConstants.routePhrasebook),
              ),
              _buildNavItem(
                icon: Icons.schedule,
                label: 'History',
                isSelected: false,
                onTap: () => context.push(AppConstants.routeHistory),
              ),
              _buildNavItem(
                icon: Icons.settings,
                label: 'Settings',
                isSelected: false,
                onTap: () => context.push(AppConstants.routeSettings),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build single navigation item
  /// HTML: flex flex-col items-center gap-1 min-w-[64px]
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
        constraints: const BoxConstraints(minWidth: 64), // min-w-[64px]
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : const Color(0xFF64748B), // slate-500
              fill: filled && isSelected ? 1.0 : 0.0,
            ),
            const SizedBox(height: 4), // gap-1
            Text(
              label,
              style: TextStyle(
                fontSize: 10, // text-[10px]
                fontWeight: FontWeight.w500, // font-medium
                color: isSelected ? AppColors.primary : const Color(0xFF64748B), // slate-500
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Translation Mode Card Widget
/// HTML: h-36 rounded-2xl with background image and gradient overlay
class _TranslationModeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String backgroundImage;
  final Gradient gradient;
  final VoidCallback onTap;

  const _TranslationModeCard({
    required this.title,
    required this.icon,
    required this.backgroundImage,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16), // rounded-2xl
      child: Container(
        height: 144, // h-36 (36 * 4 = 144px)
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16), // rounded-2xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Gradient Background
            // HTML: absolute inset-0 bg-gradient-to-br opacity-90
            Container(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
              ),
            ),

            // Background Image with mix-blend-overlay opacity-40
            // HTML: bg-cover bg-center mix-blend-overlay opacity-40
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: AssetImage(backgroundImage),
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  opacity: 0.4, // opacity-40
                  onError: (exception, stackTrace) {
                    debugPrint('Failed to load mode background: $exception');
                  },
                ),
              ),
            ),

            // Content (icon and title)
            // HTML: relative z-10 flex flex-col gap-2 items-start justify-end p-5
            Padding(
              padding: const EdgeInsets.all(20), // p-5
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon with backdrop
                  // HTML: bg-white/20 w-10 h-10 rounded-full backdrop-blur-sm
                  Container(
                    width: 40, // w-10
                    height: 40, // h-10
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2), // bg-white/20
                      shape: BoxShape.circle, // rounded-full
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 8), // gap-2

                  // Title
                  // HTML: text-white font-bold text-lg leading-tight
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18, // text-lg
                      fontWeight: FontWeight.bold,
                      height: 1.2, // leading-tight
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
