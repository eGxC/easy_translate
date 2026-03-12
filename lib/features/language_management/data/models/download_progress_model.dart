import '../../domain/entities/download_progress_entity.dart';

/// Data model for download progress that extends the domain entity
class DownloadProgressModel extends DownloadProgressEntity {
  const DownloadProgressModel({
    required super.languageCode,
    required super.progress,
    required super.status,
    super.errorMessage,
  });

  /// Create from domain entity
  factory DownloadProgressModel.fromEntity(DownloadProgressEntity entity) {
    return DownloadProgressModel(
      languageCode: entity.languageCode,
      progress: entity.progress,
      status: entity.status,
      errorMessage: entity.errorMessage,
    );
  }

  /// Convert to domain entity
  DownloadProgressEntity toEntity() {
    return DownloadProgressEntity(
      languageCode: languageCode,
      progress: progress,
      status: status,
      errorMessage: errorMessage,
    );
  }

  /// Create from JSON (if needed)
  factory DownloadProgressModel.fromJson(Map<String, dynamic> json) {
    return DownloadProgressModel(
      languageCode: json['languageCode'] as String,
      progress: (json['progress'] as num).toDouble(),
      status: DownloadStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => DownloadStatus.idle,
      ),
      errorMessage: json['errorMessage'] as String?,
    );
  }

  /// Convert to JSON (if needed)
  Map<String, dynamic> toJson() {
    return {
      'languageCode': languageCode,
      'progress': progress,
      'status': status.toString(),
      'errorMessage': errorMessage,
    };
  }

  @override
  DownloadProgressModel copyWith({
    String? languageCode,
    double? progress,
    DownloadStatus? status,
    String? errorMessage,
  }) {
    return DownloadProgressModel(
      languageCode: languageCode ?? this.languageCode,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
