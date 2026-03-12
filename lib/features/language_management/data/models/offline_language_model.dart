import '../../domain/entities/offline_language_entity.dart';

/// Data model for offline language that extends the domain entity
class OfflineLanguageModel extends OfflineLanguageEntity {
  const OfflineLanguageModel({
    required super.code,
    required super.name,
    required super.nativeName,
    required super.sizeInMB,
    required super.isDownloaded,
    super.isDownloading,
    super.downloadProgress,
    super.isBundled,
  });

  /// Create from domain entity
  factory OfflineLanguageModel.fromEntity(OfflineLanguageEntity entity) {
    return OfflineLanguageModel(
      code: entity.code,
      name: entity.name,
      nativeName: entity.nativeName,
      sizeInMB: entity.sizeInMB,
      isDownloaded: entity.isDownloaded,
      isDownloading: entity.isDownloading,
      downloadProgress: entity.downloadProgress,
      isBundled: entity.isBundled,
    );
  }

  /// Convert to domain entity
  OfflineLanguageEntity toEntity() {
    return OfflineLanguageEntity(
      code: code,
      name: name,
      nativeName: nativeName,
      sizeInMB: sizeInMB,
      isDownloaded: isDownloaded,
      isDownloading: isDownloading,
      downloadProgress: downloadProgress,
      isBundled: isBundled,
    );
  }

  /// Create from JSON (if needed for caching)
  factory OfflineLanguageModel.fromJson(Map<String, dynamic> json) {
    return OfflineLanguageModel(
      code: json['code'] as String,
      name: json['name'] as String,
      nativeName: json['nativeName'] as String,
      sizeInMB: json['sizeInMB'] as int,
      isDownloaded: json['isDownloaded'] as bool,
      isDownloading: json['isDownloading'] as bool? ?? false,
      downloadProgress: (json['downloadProgress'] as num?)?.toDouble() ?? 0.0,
      isBundled: json['isBundled'] as bool? ?? false,
    );
  }

  /// Convert to JSON (if needed for caching)
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'nativeName': nativeName,
      'sizeInMB': sizeInMB,
      'isDownloaded': isDownloaded,
      'isDownloading': isDownloading,
      'downloadProgress': downloadProgress,
      'isBundled': isBundled,
    };
  }

  @override
  OfflineLanguageModel copyWith({
    String? code,
    String? name,
    String? nativeName,
    int? sizeInMB,
    bool? isDownloaded,
    bool? isDownloading,
    double? downloadProgress,
    bool? isBundled,
  }) {
    return OfflineLanguageModel(
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      sizeInMB: sizeInMB ?? this.sizeInMB,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isBundled: isBundled ?? this.isBundled,
    );
  }
}
