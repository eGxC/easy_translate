import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors (from HTML design)
  static const Color primary = Color(0xFF137FEC); // #137fec
  static const Color primaryDark = Color(0xFF0F6AC7);
  static const Color primaryLight = Color(0xFF4499F0);

  // Secondary Colors
  static const Color secondary = Color(0xFF7C4DFF);
  static const Color secondaryDark = Color(0xFF651FFF);
  static const Color secondaryLight = Color(0xFF9575FF);

  // Background Colors (from HTML design - EXACT MATCH)
  static const Color backgroundLight = Color(0xFFF6F7F8); // #f6f7f8 for light mode
  static const Color backgroundDark = Color(0xFF101922); // #101922 dark mode background
  static const Color background = Color(0xFF101922); // #101922 dark mode background (alias)

  // Surface Colors (from HTML design - EXACT MATCH)
  static const Color surfaceDark = Color(0xFF1C2936); // #1c2936 from onboarding HTML
  static const Color surfaceDark2 = Color(0xFF1E2933); // #1e2933 from voice HTML
  static const Color surfaceDark3 = Color(0xFF1F2933); // #1f2933 variant
  static const Color surfaceDark4 = Color(0xFF1E293B); // #1e293b from main screen
  static const Color surface = Color(0xFF192633); // #192633 from login
  static const Color surfaceLight = Color(0xFF324D67); // #324d67 border color
  static const Color surfaceCard = Color(0xFF16202C); // #16202c from main screen
  static const Color surfaceInput = Color(0xFF233648); // #233648 input dark
  static const Color bubblePartner = Color(0xFF233648); // #233648 conversation bubble

  // Text Colors (from HTML design)
  static const Color textPrimary = Color(0xFFFFFFFF); // white
  static const Color textPrimaryDark = Color(0xFF0F172A); // slate-900 for light mode
  static const Color textSecondary = Color(0xFF92ADC9); // dark:text-[#92adc9]
  static const Color textTertiary = Color(0xFF5E768D); // dark:text-[#5e768d]
  static const Color textHint = Color(0xFF64748B); // slate-500
  static const Color textDisabled = Color(0xFF475569);

  // Accent Colors
  static const Color accent1 = Color(0xFF4CAF50); // Green
  static const Color accent2 = Color(0xFFFF5722); // Red-Orange
  static const Color accent3 = Color(0xFF9C27B0); // Purple
  static const Color accent4 = Color(0xFFFF9800); // Orange

  // Translation Mode Colors
  static const Color voiceMode = Color(0xFF1976D2); // Blue
  static const Color cameraMode = Color(0xFF7B1FA2); // Purple
  static const Color conversationMode = Color(0xFF388E3C); // Green
  static const Color subtitleMode = Color(0xFFD84315); // Red-Orange

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFE0E0E0);
  static const Color greyDark = Color(0xFF616161);

  // Overlay Colors
  static const Color overlayLight = Color(0x1AFFFFFF);
  static const Color overlayDark = Color(0x8A000000);
  static const Color overlayBlack = Color(0xCC000000);

  // Border Colors (from HTML Tailwind design)
  static const Color borderSlate700 = Color(0xFF334155); // border-slate-700/50, border-slate-800

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Translation Mode Gradients (from HTML design - matching Tailwind colors)
  // Voice Mode: blue-500 to blue-700
  static const LinearGradient voiceModeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
  );

  // Camera Mode: indigo-500 to purple-600
  static const LinearGradient cameraModeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), Color(0xFF9333EA)],
  );

  // Conversation Mode: emerald-500 to teal-700
  static const LinearGradient conversationModeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF047857)],
  );

  // Subtitle Mode: orange-500 to red-600
  static const LinearGradient subtitleModeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF97316), Color(0xFFDC2626)],
  );

  // AR Subtitle & Camera Page Colors
  static const Color arInputBackground = Color(0xFF233648); // bg-[#233648]
  static const Color arLanguageText = Color(0xFF93BBDB); // blue-200
  static const Color arControlBackground = Color(0xFF404854); // grey-800 variant
  static const Color arBorderLight = Color(0xFF101922); // background-dark for borders

  // Legacy gradients (deprecated - use voiceModeGradient, etc. instead)
  @Deprecated('Use voiceModeGradient instead')
  static const LinearGradient voiceGradient = LinearGradient(
    colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @Deprecated('Use cameraModeGradient instead')
  static const LinearGradient cameraGradient = LinearGradient(
    colors: [Color(0xFF7B1FA2), Color(0xFF6A1B9A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @Deprecated('Use conversationModeGradient instead')
  static const LinearGradient conversationGradient = LinearGradient(
    colors: [Color(0xFF388E3C), Color(0xFF2E7D32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @Deprecated('Use subtitleModeGradient instead')
  static const LinearGradient subtitleGradient = LinearGradient(
    colors: [Color(0xFFD84315), Color(0xFFBF360C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
