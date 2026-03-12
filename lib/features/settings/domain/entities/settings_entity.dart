import 'package:equatable/equatable.dart';

class SettingsEntity extends Equatable {
  final String appLanguage;
  final String themeMode;
  final String translationService;
  final bool autoDeleteHistory;
  final int autoDeleteAfterDays;
  final bool offlineMode;
  final double speechRate;
  final double fontSize;

  const SettingsEntity({
    this.appLanguage = 'vi',
    this.themeMode = 'dark',
    this.translationService = 'google',
    this.autoDeleteHistory = false,
    this.autoDeleteAfterDays = 30,
    this.offlineMode = false,
    this.speechRate = 1.0,
    this.fontSize = 16.0,
  });

  SettingsEntity copyWith({
    String? appLanguage,
    String? themeMode,
    String? translationService,
    bool? autoDeleteHistory,
    int? autoDeleteAfterDays,
    bool? offlineMode,
    double? speechRate,
    double? fontSize,
  }) {
    return SettingsEntity(
      appLanguage: appLanguage ?? this.appLanguage,
      themeMode: themeMode ?? this.themeMode,
      translationService: translationService ?? this.translationService,
      autoDeleteHistory: autoDeleteHistory ?? this.autoDeleteHistory,
      autoDeleteAfterDays: autoDeleteAfterDays ?? this.autoDeleteAfterDays,
      offlineMode: offlineMode ?? this.offlineMode,
      speechRate: speechRate ?? this.speechRate,
      fontSize: fontSize ?? this.fontSize,
    );
  }

  @override
  List<Object?> get props => [
        appLanguage,
        themeMode,
        translationService,
        autoDeleteHistory,
        autoDeleteAfterDays,
        offlineMode,
        speechRate,
        fontSize,
      ];
}
