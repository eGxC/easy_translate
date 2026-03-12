import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_design_tokens.dart';

/// Language Switcher Pill Widget
/// Pixel-perfect implementation from HTML design
/// Used in text translation, voice translation, and camera screens
class LanguageSwitcherPill extends StatelessWidget {
  final String sourceLanguage;
  final String targetLanguage;
  final VoidCallback? onSourceTap;
  final VoidCallback? onTargetTap;
  final VoidCallback? onSwapTap;
  final bool isSourceSelected;

  const LanguageSwitcherPill({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.onSourceTap,
    this.onTargetTap,
    this.onSwapTap,
    this.isSourceSelected = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: AppDesignTokens.languageSwitcherHeight,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusFull),
        border: Border.all(
          color: isDark
              ? const Color(0xFF374151) // border-gray-800
              : const Color(0xFFE5E7EB), // border-gray-100
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          // Source Language Button
          Expanded(
            child: GestureDetector(
              onTap: onSourceTap,
              child: AnimatedContainer(
                duration: AppDesignTokens.durationMedium,
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: isSourceSelected
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDesignTokens.radiusFull),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesignTokens.spacing4,
                  vertical: AppDesignTokens.spacing2 + 2,
                ),
                alignment: Alignment.center,
                child: Text(
                  sourceLanguage,
                  style: TextStyle(
                    fontSize: AppDesignTokens.fontSizeBase2,
                    fontWeight: AppDesignTokens.fontWeightSemiBold,
                    color: isSourceSelected
                        ? AppColors.primary
                        : (isDark
                            ? const Color(0xFF9CA3AF) // text-gray-400
                            : const Color(0xFF4B5563)), // text-gray-600
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),

          // Swap Button
          GestureDetector(
            onTap: onSwapTap,
            child: Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF374151) // bg-gray-700
                    : const Color(0xFFF3F4F6), // bg-gray-100
                shape: BoxShape.circle,
              ),
              child: TweenAnimationBuilder<double>(
                duration: AppDesignTokens.durationMedium,
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.rotate(
                    angle: 0, // Can be animated on tap
                    child: Icon(
                      Icons.swap_horiz,
                      size: AppDesignTokens.fontSize2Xl,
                      color: isDark
                          ? const Color(0xFF6B7280) // text-gray-500
                          : const Color(0xFF9CA3AF), // text-gray-400
                    ),
                  );
                },
              ),
            ),
          ),

          // Target Language Button
          Expanded(
            child: GestureDetector(
              onTap: onTargetTap,
              child: AnimatedContainer(
                duration: AppDesignTokens.durationMedium,
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: !isSourceSelected
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDesignTokens.radiusFull),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesignTokens.spacing4,
                  vertical: AppDesignTokens.spacing2 + 2,
                ),
                alignment: Alignment.center,
                child: Text(
                  targetLanguage,
                  style: TextStyle(
                    fontSize: AppDesignTokens.fontSizeBase2,
                    fontWeight: AppDesignTokens.fontWeightSemiBold,
                    color: !isSourceSelected
                        ? AppColors.primary
                        : (isDark
                            ? const Color(0xFF9CA3AF) // text-gray-400
                            : const Color(0xFF4B5563)), // text-gray-600
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
