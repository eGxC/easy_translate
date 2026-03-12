import 'package:equatable/equatable.dart';

/// Model representing an offline language pack with download state
class OfflineLanguageModel extends Equatable {
  final String code;
  final String name;
  final String nativeName;
  final String size;
  final bool isDownloaded;
  final bool isDownloading;
  final double downloadProgress;
  final bool isBundled; // Pre-bundled with app, cannot be deleted

  const OfflineLanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.size,
    this.isDownloaded = false,
    this.isDownloading = false,
    this.downloadProgress = 0.0,
    this.isBundled = false,
  });

  OfflineLanguageModel copyWith({
    String? code,
    String? name,
    String? nativeName,
    String? size,
    bool? isDownloaded,
    bool? isDownloading,
    double? downloadProgress,
    bool? isBundled,
  }) {
    return OfflineLanguageModel(
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      size: size ?? this.size,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isBundled: isBundled ?? this.isBundled,
    );
  }

  @override
  List<Object?> get props => [
        code,
        name,
        nativeName,
        size,
        isDownloaded,
        isDownloading,
        downloadProgress,
        isBundled,
      ];
}
