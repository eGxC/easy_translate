import '../../../settings/domain/entities/settings_entity.dart';

class SettingsModel extends SettingsEntity {
  const SettingsModel({
    String appLanguage = 'vi',
    String themeMode = 'dark',
    String translationService = 'google',
    bool autoDeleteHistory = false,
    int autoDeleteAfterDays = 30,
    bool offlineMode = false,
    double speechRate = 1.0,
    double fontSize = 16.0,
  }) : super(
    appLanguage: appLanguage,
    themeMode: themeMode,
    translationService: translationService,
    autoDeleteHistory: autoDeleteHistory,
    autoDeleteAfterDays: autoDeleteAfterDays,
    offlineMode: offlineMode,
    speechRate: speechRate,
    fontSize: fontSize,
  );

  factory SettingsModel.fromEntity(SettingsEntity entity) {
    return SettingsModel(
      appLanguage: entity.appLanguage,
      themeMode: entity.themeMode,
      translationService: entity.translationService,
      autoDeleteHistory: entity.autoDeleteHistory,
      autoDeleteAfterDays: entity.autoDeleteAfterDays,
      offlineMode: entity.offlineMode,
      speechRate: entity.speechRate,
      fontSize: entity.fontSize,
    );
  }

  Map<String, dynamic> toJson() => {
    'appLanguage': appLanguage,
    'themeMode': themeMode,
    'translationService': translationService,
    'autoDeleteHistory': autoDeleteHistory,
    'autoDeleteAfterDays': autoDeleteAfterDays,
    'offlineMode': offlineMode,
    'speechRate': speechRate,
    'fontSize': fontSize,
  };
}
