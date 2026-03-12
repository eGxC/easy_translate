/// Model to safely pass translation data between navigation routes
class TranslationNavigationData {
  final String sourceText;
  final String? sourceLanguage;
  final String? targetLanguage;

  TranslationNavigationData({
    required this.sourceText,
    this.sourceLanguage,
    this.targetLanguage,
  });

  /// Convert to Map for GoRouter extra parameter
  Map<String, dynamic> toMap() {
    return {
      'sourceText': sourceText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
    };
  }

  /// Create from Map (used when receiving from GoRouter)
  factory TranslationNavigationData.fromMap(Map<String, dynamic>? map) {
    if (map == null) return TranslationNavigationData(sourceText: '');

    return TranslationNavigationData(
      sourceText: map['sourceText'] as String? ?? '',
      sourceLanguage: map['sourceLanguage'] as String?,
      targetLanguage: map['targetLanguage'] as String?,
    );
  }

  /// Check if data is valid (has source text)
  bool get isValid => sourceText.isNotEmpty;
}
