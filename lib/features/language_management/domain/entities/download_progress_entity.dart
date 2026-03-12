import 'package:equatable/equatable.dart';

/// Domain entity representing download progress for a language pack
class DownloadProgressEntity extends Equatable {
  final String languageCode;
  final double progress;
  final DownloadStatus status;
  final String? errorMessage;

  const DownloadProgressEntity({
    required this.languageCode,
    required this.progress,
    required this.status,
    this.errorMessage,
  });

  DownloadProgressEntity copyWith({
    String? languageCode,
    double? progress,
    DownloadStatus? status,
    String? errorMessage,
  }) {
    return DownloadProgressEntity(
      languageCode: languageCode ?? this.languageCode,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [languageCode, progress, status, errorMessage];
}

enum DownloadStatus {
  idle,
  downloading,
  completed,
  failed,
}
