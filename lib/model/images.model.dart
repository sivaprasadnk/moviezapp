import 'package:moviezapp/repo/movie/end.points.dart';

class ImageModel {
  final String filePath;
  final String previewUrl;
  final String originalUrl;
  final double aspectRatio;
  final int width;
  final int height;

  const ImageModel({
    required this.filePath,
    required this.previewUrl,
    required this.originalUrl,
    required this.aspectRatio,
    this.width = 0,
    this.height = 0,
  });

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    final rawPath = (json['file_path'] ?? '').toString();
    final ratio = json['aspect_ratio'];
    return ImageModel(
      filePath: rawPath,
      previewUrl: rawPath.isNotEmpty ? '$kImageBaseUrl$rawPath' : '',
      originalUrl: rawPath.isNotEmpty ? '$kOriginalImageBaseUrl$rawPath' : '',
      aspectRatio: ratio is num ? ratio.toDouble() : 1.77,
      width: (json['width'] is num) ? (json['width'] as num).toInt() : 0,
      height: (json['height'] is num) ? (json['height'] as num).toInt() : 0,
    );
  }
}

class MediaImagesModel {
  final List<ImageModel> backdrops;
  final List<ImageModel> posters;

  const MediaImagesModel({
    this.backdrops = const [],
    this.posters = const [],
  });

  bool get hasAny => backdrops.isNotEmpty || posters.isNotEmpty;

  factory MediaImagesModel.fromJson(Map<String, dynamic> json) {
    final backdropsRaw = json['backdrops'];
    final postersRaw = json['posters'];

    final backdrops = <ImageModel>[];
    if (backdropsRaw is List) {
      for (final item in backdropsRaw) {
        if (item is Map) {
          final img = ImageModel.fromJson(Map<String, dynamic>.from(item));
          if (img.filePath.isNotEmpty) {
            backdrops.add(img);
          }
        }
      }
    }

    final posters = <ImageModel>[];
    if (postersRaw is List) {
      for (final item in postersRaw) {
        if (item is Map) {
          final img = ImageModel.fromJson(Map<String, dynamic>.from(item));
          if (img.filePath.isNotEmpty) {
            posters.add(img);
          }
        }
      }
    }

    return MediaImagesModel(
      backdrops: backdrops,
      posters: posters,
    );
  }
}
