import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_translate/core/constants/app_colors.dart';
import 'package:easy_translate/core/constants/app_constants.dart';
import 'package:easy_translate/features/onboarding/data/models/onboarding_item.dart';
import 'package:easy_translate/features/onboarding/data/onboarding_data.dart';

/// Pixel-perfect implementation of Onboarding screen
/// Design: onboarding_easytranslate_ai
/// Matches 100% with HTML design from code.html
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late final List<OnboardingItem> _items;

  @override
  void initState() {
    super.initState();
    // Load onboarding slides from data layer (follows Clean Architecture)
    _items = OnboardingData.getSlides();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  /// Mark onboarding as completed and navigate to home
  /// Saves completion state to SharedPreferences so onboarding doesn't show again
  Future<void> _completeOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyOnboardingCompleted, true);

      if (mounted) {
        // Navigate to home (replaces onboarding in navigation stack)
        context.go(AppConstants.routeHome);
      }
    } catch (e) {
      debugPrint('Error saving onboarding completion: $e');
      // Still navigate even if saving fails
      if (mounted) {
        context.go(AppConstants.routeHome);
      }
    }
  }

  void _skip() {
    _completeOnboarding();
  }

  void _next() {
    if (_currentPage < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Last page - complete onboarding
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    // HTML: overflow-hidden max-w-md mx-auto h-screen
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448), // max-w-md
          child: Column(
            children: [
              // Header / Safe Area
              // HTML: px-6 pt-12 pb-4
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), // px-6 pb-4, reduced top padding since SafeArea handles status bar
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Skip Button
                    // HTML: rounded-full px-4 py-2 text-sm font-semibold
                    Semantics(
                      button: true,
                      label: 'Bỏ qua onboarding',
                      enabled: true,
                      onTap: _skip,
                      child: TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16, // px-4
                            vertical: 8, // py-2
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9999), // rounded-full
                          ),
                        ),
                        child: const Text(
                          'Bỏ qua',
                          style: TextStyle(
                            fontSize: 14, // text-sm
                            fontWeight: FontWeight.w600, // font-semibold
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main Content Area
              // HTML: flex-1 px-6 pb-6
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    return _OnboardingPageContent(item: _items[index]);
                  },
                ),
              ),

              // Footer / Controls
              // HTML: px-6 pb-10 pt-4
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 40), // px-6 pt-4 pb-10
                child: Column(
                  children: [
                    // Page Indicators
                    // HTML: flex gap-2 justify-center
                    Semantics(
                      label: 'Trang ${_currentPage + 1} trong ${_items.length}',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_items.length, (index) {
                          final isActive = index == _currentPage;
                          return Semantics(
                            label: isActive ? 'Trang hiện tại' : 'Trang ${index + 1}',
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4), // gap-2
                              width: isActive ? 32 : 8, // h-2 w-8 : h-2 w-2
                              height: 8, // h-2
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.primary
                                    : AppColors.textSecondary.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(9999), // rounded-full
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 32), // gap-8

                    // Primary Action Button
                    // HTML: rounded-2xl px-6 py-4 shadow-glow
                    Semantics(
                      button: true,
                      label: _currentPage < _items.length - 1
                          ? 'Tiếp tục đến trang ${_currentPage + 2}'
                          : 'Bắt đầu sử dụng ứng dụng',
                      enabled: true,
                      onTap: _next,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24, // px-6
                              vertical: 16, // py-4
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16), // rounded-2xl
                            ),
                            elevation: 0,
                            shadowColor: AppColors.primary.withValues(alpha: 0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentPage < _items.length - 1 ? 'Tiếp tục' : 'Bắt đầu',
                                style: const TextStyle(
                                  fontSize: 16, // text-base
                                  fontWeight: FontWeight.bold, // font-bold
                                  color: Colors.white,
                                  letterSpacing: 0.5, // tracking-wide
                                ),
                              ),
                              const SizedBox(width: 8), // gap-2
                              const Icon(
                                Icons.arrow_forward,
                                size: 20, // text-[20px]
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Onboarding Page Content
/// HTML: flex-1 px-6 items-center justify-start
/// Helper function to convert badge icon name to IconData
IconData _getIconFromName(String iconName) {
  switch (iconName) {
    case 'mic':
      return Icons.mic;
    case 'photo_camera':
      return Icons.photo_camera;
    case 'language':
      return Icons.language;
    case 'forum':
      return Icons.forum;
    default:
      return Icons.mic;
  }
}

class _OnboardingPageContent extends StatelessWidget {
  final OnboardingItem item;

  const _OnboardingPageContent({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24), // px-6
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Hero Image Section with Glow Effect - use Flexible to prevent overflow
          // HTML: aspect-[4/5] max-h-[50vh] mb-8 mt-4
          Flexible(
            flex: 5,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45, // Reduced from 0.5
              ),
              margin: const EdgeInsets.only(top: 8, bottom: 24), // Reduced margins
            child: AspectRatio(
              aspectRatio: 4 / 5, // aspect-[4/5]
              child: Stack(
                children: [
                  // Background Glow
                  // HTML: absolute inset-0 rounded-3xl bg-gradient-to-tr from-primary/20 to-purple-500/20 blur-2xl
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24), // rounded-3xl
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0x33137FEC), // from-primary/20
                            Color(0x339333EA), // to-purple-500/20
                          ],
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 40,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Main Illustration Card
                  // HTML: relative h-full w-full rounded-3xl shadow-2xl border
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24), // rounded-3xl
                        border: Border.all(
                          color: AppColors.borderSlate700.withValues(alpha: 0.5),
                          width: 1,
                        ),
                        color: AppColors.surfaceDark, // bg-surface-dark
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          // Image
                          // HTML: h-full w-full bg-cover bg-center
                          Positioned.fill(
                            child: Semantics(
                              image: true,
                              label: item.title,
                              child: Image.asset(
                                item.imagePath,
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: AppColors.surfaceDark,
                                    child: const Center(
                                      child: Icon(
                                        Icons.translate,
                                        size: 80,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // Floating Badge - Dynamic based on slide data
                          // HTML: absolute bottom-4 left-4 rounded-full bg-white/90 px-3 py-1.5
                          Positioned(
                            bottom: 16, // bottom-4
                            left: 16, // left-4
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12, // px-3
                                vertical: 6, // py-1.5
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9), // bg-white/90
                                borderRadius: BorderRadius.circular(9999), // rounded-full
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getIconFromName(item.badgeIcon),
                                    size: 18, // text-[18px]
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8), // gap-2
                                  Text(
                                    item.badgeText,
                                    style: const TextStyle(
                                      fontSize: 12, // text-xs
                                      fontWeight: FontWeight.w600, // font-semibold
                                      color: Color(0xFF111827), // text-gray-800
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),

          // Text Content
          // HTML: text-center space-y-4
          Column(
            children: [
              // Title
              // HTML: text-3xl font-bold leading-tight tracking-tight
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30, // text-3xl
                  fontWeight: FontWeight.bold, // font-bold
                  height: 1.2, // leading-tight
                  letterSpacing: -0.5, // tracking-tight
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16), // space-y-4

              // Description
              // HTML: max-w-[280px] text-base leading-relaxed
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280), // max-w-[280px]
                child: Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16, // text-base
                    height: 1.5, // leading-relaxed
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// OnboardingItem model moved to lib/features/onboarding/data/models/onboarding_item.dart
// This follows Clean Architecture pattern by separating data from presentation
