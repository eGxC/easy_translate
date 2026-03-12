import 'models/onboarding_item.dart';

/// Central data source for onboarding content
/// Follows clean architecture pattern by separating data from presentation
class OnboardingData {
  OnboardingData._(); // Private constructor to prevent instantiation

  /// List of onboarding slides with their content
  /// Each slide demonstrates a different feature of EasyTranslate AI
  static const List<Map<String, String>> slides = [
    {
      'title': 'Dịch Văn Bản\n& Giọng Nói',
      'description': 'Chuyển đổi ngôn ngữ ngay lập tức chỉ với một cú chạm hoặc giọng nói của bạn.',
      'imagePath': 'assets/images/onboarding/slide_1_voice.png',
      'badgeIcon': 'mic',
      'badgeText': 'AI Voice Detect',
    },
    {
      'title': 'AR Camera\nTranslator',
      'description': 'Quét và dịch văn bản trong thời gian thực với camera AR.',
      'imagePath': 'assets/images/onboarding/slide_2_camera.png',
      'badgeIcon': 'photo_camera',
      'badgeText': 'Real-time OCR',
    },
    {
      'title': 'Hỗ trợ 100+\nNgôn ngữ',
      'description': 'Kết nối với thế giới. Dịch thuật đa ngôn ngữ dễ dàng.',
      'imagePath': 'assets/images/onboarding/slide_3_languages.png',
      'badgeIcon': 'language',
      'badgeText': '100+ Languages',
    },
    {
      'title': 'Conversation Mode',
      'description': 'Dịch trò chuyện theo thời gian thực giữa hai người.',
      'imagePath': 'assets/images/onboarding/slide_4_conversation.png',
      'badgeIcon': 'forum',
      'badgeText': 'Live Chat',
    },
  ];

  /// Get all onboarding slides as OnboardingItem models
  /// This method converts the static slide data into proper model objects
  static List<OnboardingItem> getSlides() {
    return slides.map((slideData) => OnboardingItem.fromMap(slideData)).toList();
  }

  /// Get a specific slide by index
  /// Throws [RangeError] if index is out of bounds
  static OnboardingItem getSlide(int index) {
    if (index < 0 || index >= slides.length) {
      throw RangeError('Slide index $index is out of range (0-${slides.length - 1})');
    }
    return OnboardingItem.fromMap(slides[index]);
  }

  /// Total number of slides
  static int get slideCount => slides.length;
}
