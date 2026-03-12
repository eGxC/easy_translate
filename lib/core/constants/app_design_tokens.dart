import 'package:flutter/material.dart';

/// Design tokens extracted from HTML/Tailwind CSS designs
/// These values ensure pixel-perfect accuracy
class AppDesignTokens {
  AppDesignTokens._();

  // Border Radius (from Tailwind config in HTML)
  static const double radiusDefault = 4.0; // 0.25rem
  static const double radiusLg = 8.0; // 0.5rem
  static const double radiusXl = 12.0; // 0.75rem
  static const double radius2Xl = 16.0; // 1rem
  static const double radius3Xl = 24.0; // 1.5rem
  static const double radiusFull = 9999.0; // rounded-full

  // Spacing (Tailwind spacing scale)
  static const double spacing1 = 4.0; // 0.25rem
  static const double spacing2 = 8.0; // 0.5rem
  static const double spacing3 = 12.0; // 0.75rem
  static const double spacing4 = 16.0; // 1rem
  static const double spacing5 = 20.0; // 1.25rem
  static const double spacing6 = 24.0; // 1.5rem
  static const double spacing8 = 32.0; // 2rem
  static const double spacing10 = 40.0; // 2.5rem
  static const double spacing12 = 48.0; // 3rem
  static const double spacing14 = 56.0; // 3.5rem
  static const double spacing16 = 64.0; // 4rem
  static const double spacing20 = 80.0; // 5rem

  // Icon Sizes (from HTML Material Symbols)
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 20.0;
  static const double iconSizeDefault = 24.0;
  static const double iconSizeLarge = 28.0;
  static const double iconSizeXLarge = 32.0;
  static const double iconSize2XLarge = 40.0;

  // Font Sizes (from HTML Inter font)
  static const double fontSizeXs = 10.0; // text-[10px]
  static const double fontSizeXs2 = 11.0; // text-[11px]
  static const double fontSizeSm = 12.0; // text-xs
  static const double fontSizeSm2 = 13.0; // text-[13px]
  static const double fontSizeBase = 14.0; // text-sm
  static const double fontSizeBase2 = 15.0; // text-[15px]
  static const double fontSizeMd = 16.0; // text-base
  static const double fontSizeLg = 18.0; // text-lg
  static const double fontSizeLg2 = 19.0; // text-[19px]
  static const double fontSizeXl = 20.0; // text-xl
  static const double fontSize2Xl = 22.0; // text-[22px]
  static const double fontSize2Xl2 = 24.0; // text-2xl
  static const double fontSize3Xl = 28.0; // text-[28px]
  static const double fontSize3Xl2 = 32.0; // text-[32px]

  // Font Weights (Inter font)
  static const FontWeight fontWeightLight = FontWeight.w300;
  static const FontWeight fontWeightNormal = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;
  static const FontWeight fontWeightExtraBold = FontWeight.w800;

  // Elevation/Shadow
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;
  static const double elevationXl = 12.0;

  // Opacity
  static const double opacityDisabled = 0.38;
  static const double opacityMedium = 0.60;
  static const double opacityHigh = 0.87;

  // Animation Duration (from HTML transition-all duration-*)
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationVerySlow = Duration(milliseconds: 700);

  // Button Heights (from HTML h-* classes)
  static const double buttonHeightSmall = 32.0; // h-8
  static const double buttonHeightMedium = 40.0; // h-10
  static const double buttonHeightDefault = 48.0; // h-12
  static const double buttonHeightLarge = 56.0; // h-14

  // Input Heights
  static const double inputHeightDefault = 56.0; // h-14
  static const double inputHeightSmall = 44.0; // h-11
  static const double inputHeightMedium = 48.0; // h-12

  // Bottom Nav Height
  static const double bottomNavHeight = 84.0; // h-[84px] from history HTML
  static const double bottomNavHeightWithSafe = 100.0; // with safe area

  // Common Component Sizes
  static const double avatarSizeSmall = 40.0; // size-10
  static const double avatarSizeMedium = 48.0; // size-12
  static const double avatarSizeLarge = 64.0; // size-16

  // Card/Container Min Heights
  static const double cardMinHeight = 200.0;
  static const double cardMinHeightSmall = 140.0;

  // Language Switcher Pill Height
  static const double languageSwitcherHeight = 48.0; // h-12

  // Safe Area Padding
  static const double safeAreaTop = 48.0; // pt-12 (for status bar)
  static const double safeAreaBottom = 32.0; // pb-8

  // Letter Spacing (from tracking-* classes)
  static const double letterSpacingTight = -0.015;
  static const double letterSpacingNormal = 0.0;
  static const double letterSpacingWide = 0.025;
  static const double letterSpacingWider = 0.05;
  static const double letterSpacingWidest = 0.1;

  // Line Height
  static const double lineHeightNone = 1.0;
  static const double lineHeightTight = 1.2;
  static const double lineHeightSnug = 1.375;
  static const double lineHeightNormal = 1.5;
  static const double lineHeightRelaxed = 1.625;
  static const double lineHeightLoose = 2.0;

  // Border Width
  static const double borderWidthThin = 1.0;
  static const double borderWidthDefault = 1.0;
  static const double borderWidthThick = 2.0;
  static const double borderWidthExtra = 4.0;
}
