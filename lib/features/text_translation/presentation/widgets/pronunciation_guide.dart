import 'package:flutter/material.dart';

/// Reusable widget for displaying IPA pronunciation guide
/// Shows IPA notation below text (e.g., /həˈloʊ, haʊ ɑːr juː təˈdeɪ?/)
class PronunciationGuide extends StatelessWidget {
  /// IPA pronunciation text to display
  final String? pronunciation;

  /// Top padding before pronunciation text (default: 8 for mt-2)
  final double topPadding;

  /// Font size for pronunciation (default: 14 for text-sm)
  final double fontSize;

  const PronunciationGuide({
    super.key,
    this.pronunciation,
    this.topPadding = 8,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    // Only render if pronunciation is provided and not empty
    if (pronunciation == null || pronunciation!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Text(
        pronunciation!,
        style: TextStyle(
          fontSize: fontSize, // text-sm
          fontFamily: 'monospace', // font-mono
          color: const Color(0xFF9CA3AF), // text-gray-400 dark:text-gray-500
          height: 1.5,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
