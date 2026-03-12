import 'package:flutter/material.dart';

import '../../../../core/constants/app_design_tokens.dart';

/// AR-specific Language Switcher Pill Widget
/// Matches design from ar_camera_translator_&_subtitle_1/2 HTML specs
/// Features:
/// - Custom background color (#233648) to match AR design
/// - Arrow icon between source and target languages
/// - Dropdown indicator for language selection
/// - Separate tap handlers for source and target language selection
/// - Pill shape with subtle border
class ARLanguageSwitcherPill extends StatelessWidget {
  final String sourceLanguage;
  final String targetLanguage;
  final VoidCallback? onSourceTap;
  final VoidCallback? onTargetTap;

  const ARLanguageSwitcherPill({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.onSourceTap,
    this.onTargetTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        // Design spec color: bg-[#233648] (dark blue-gray)
        color: const Color(0xFF233648),
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusFull),
        border: Border.all(
          // Design spec: border-white/10
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Source Language Selector (blue-200 color)
          Expanded(
            child: GestureDetector(
              onTap: onSourceTap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: Text(
                  sourceLanguage,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF93C5FD), // text-blue-200
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Arrow Icon
          Icon(
            Icons.arrow_forward,
            size: 16,
            color: Colors.white.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 12),

          // Target Language Selector (white bold)
          Expanded(
            child: GestureDetector(
              onTap: onTargetTap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: Text(
                  targetLanguage,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Divider
          Container(
            width: 1,
            height: 16,
            color: Colors.white.withValues(alpha: 0.2),
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),

          // Dropdown Icon
          Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
