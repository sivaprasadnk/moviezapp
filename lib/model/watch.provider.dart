import 'package:moviezapp/repo/movie/end.points.dart';

class WatchProvider {
  String? logoPath;
  int? providerId;
  String? providerName;
  int? displayPriority;

  WatchProvider({
    this.logoPath,
    this.providerId,
    this.providerName,
    this.displayPriority,
  });

  factory WatchProvider.fromJson(Map<String, dynamic> json) {
    String url = json['logo_path'] ?? "";
    if (url.isNotEmpty && !url.startsWith('http')) {
      url = kImageBaseUrl + url;
    }
    return WatchProvider(
      logoPath: url,
      providerId: json['provider_id'] ?? 0,
      providerName: json['provider_name'] ?? "",
      displayPriority: json['display_priority'] ?? 999,
    );
  }
}
