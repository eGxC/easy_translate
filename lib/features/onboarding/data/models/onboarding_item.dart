import 'package:equatable/equatable.dart';

/// Onboarding slide data model
/// Represents a single slide in the onboarding flow
class OnboardingItem extends Equatable {
  final String title;
  final String description;
  final String imagePath;
  final String badgeIcon;
  final String badgeText;

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.badgeIcon,
    required this.badgeText,
  });

  /// Create from map (useful for data deserialization)
  factory OnboardingItem.fromMap(Map<String, String> map) {
    return OnboardingItem(
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imagePath: map['imagePath'] ?? '',
      badgeIcon: map['badgeIcon'] ?? 'mic',
      badgeText: map['badgeText'] ?? '',
    );
  }

  /// Convert to map (useful for data serialization)
  Map<String, String> toMap() {
    return {
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'badgeIcon': badgeIcon,
      'badgeText': badgeText,
    };
  }

  @override
  List<Object?> get props => [title, description, imagePath, badgeIcon, badgeText];
}
