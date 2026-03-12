import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_design_tokens.dart';

/// Bottom Navigation Bar Widget
/// Pixel-perfect implementation from HTML design
/// 4 main tabs: Translate, Voice, Camera, Conversation
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: AppDesignTokens.bottomNavHeight,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF101922).withValues(alpha: 0.95) // bg-[#101922]/95
            : Colors.white.withValues(alpha: 0.95), // bg-white/95
        border: Border(
          top: BorderSide(
            color: isDark
                ? const Color(0xFF374151) // border-gray-800
                : const Color(0xFFE5E7EB), // border-gray-200
            width: 1,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: Container(
            padding: const EdgeInsets.only(
              left: 8,
              right: 8,
              top: 12,
              bottom: 32, // pb-8 for safe area
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  icon: Icons.translate,
                  label: 'Dịch',
                  index: 0,
                  isDark: isDark,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.mic,
                  label: 'Giọng nói',
                  index: 1,
                  isDark: isDark,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.photo_camera,
                  label: 'Camera',
                  index: 2,
                  isDark: isDark,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.forum,
                  label: 'Hội thoại',
                  index: 3,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: isSelected
                  ? AppColors.primary
                  : (isDark
                      ? const Color(0xFF6B7280) // text-gray-500
                      : const Color(0xFF9CA3AF)), // text-gray-400
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: AppDesignTokens.fontSizeXs,
                fontWeight: isSelected
                    ? AppDesignTokens.fontWeightSemiBold
                    : AppDesignTokens.fontWeightMedium,
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                        ? const Color(0xFF6B7280)
                        : const Color(0xFF9CA3AF)),
              ),
              maxLines: 1,
              overflow: TextOverflow.fade,
            ),
          ],
        ),
      ),
    );
  }
}
