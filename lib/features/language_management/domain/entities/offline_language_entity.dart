import 'package:equatable/equatable.dart';

/// Domain entity representing an offline language pack
class OfflineLanguageEntity extends Equatable {
  final String code;
  final String name;
  final String nativeName;
  final int sizeInMB;
  final bool isDownloaded;
  final bool isDownloading;
  final double downloadProgress;
  final bool isBundled;

  const OfflineLanguageEntity({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.sizeInMB,
    required this.isDownloaded,
    this.isDownloading = false,
    this.downloadProgress = 0.0,
    this.isBundled = false,
  });

  OfflineLanguageEntity copyWith({
    String? code,
    String? name,
    String? nativeName,
    int? sizeInMB,
    bool? isDownloaded,
    bool? isDownloading,
    double? downloadProgress,
    bool? isBundled,
  }) {
    return OfflineLanguageEntity(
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

  @override
  List<Object?> get props => [
        code,
        name,
        nativeName,
        sizeInMB,
        isDownloaded,
        isDownloading,
        downloadProgress,
        isBundled,
      ];
}
