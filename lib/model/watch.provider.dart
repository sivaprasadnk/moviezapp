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

  static String _normalizeCountryCode(
    String? regionCode,
    String? fallbackTmdbLink,
  ) {
    final trimmed = (regionCode ?? '').trim();
    if (trimmed.length == 2) {
      return trimmed.toLowerCase();
    }
    if (fallbackTmdbLink != null && fallbackTmdbLink.isNotEmpty) {
      final locale = Uri.tryParse(fallbackTmdbLink)?.queryParameters['locale'];
      if (locale != null && locale.trim().length == 2) {
        return locale.trim().toLowerCase();
      }
    }
    return 'in';
  }

  static String _extractQueryTitle(String title, String? fallbackTmdbLink) {
    final cleaned = title.trim();
    if (cleaned.isNotEmpty) return cleaned;
    if (fallbackTmdbLink != null && fallbackTmdbLink.isNotEmpty) {
      final segments = Uri.tryParse(fallbackTmdbLink)?.pathSegments ?? const [];
      if (segments.length >= 2) {
        final slug = segments[1].replaceFirst(RegExp(r'^\d+-?'), '');
        final words = slug.replaceAll('-', ' ').trim();
        if (words.isNotEmpty) return words;
      }
    }
    return '';
  }

  /// Builds an ISP-safe JustWatch regional search URL (avoids `themoviedb.org`, which is blocked by Indian ISPs).
  static String justWatchUrl({
    required String title,
    String? regionCode,
    String? fallbackTmdbLink,
  }) {
    final country = _normalizeCountryCode(regionCode, fallbackTmdbLink);
    final queryTitle = _extractQueryTitle(title, fallbackTmdbLink);
    if (queryTitle.isEmpty) {
      return 'https://www.justwatch.com/$country';
    }
    final encoded = Uri.encodeQueryComponent(queryTitle);
    return 'https://www.justwatch.com/$country/search?q=$encoded';
  }

  /// Resolves a direct OTT platform URL (triggering Android App Links where supported)
  /// or falls back to JustWatch instead of `www.themoviedb.org` (blocked in India).
  String resolveWatchUrl({
    required String title,
    String? regionCode,
    String? fallbackTmdbLink,
  }) {
    final country = _normalizeCountryCode(regionCode, fallbackTmdbLink);
    final queryTitle = _extractQueryTitle(title, fallbackTmdbLink);
    if (queryTitle.isEmpty) {
      return justWatchUrl(
        title: title,
        regionCode: regionCode,
        fallbackTmdbLink: fallbackTmdbLink,
      );
    }

    final encoded = Uri.encodeQueryComponent(queryTitle);
    final name = (providerName ?? '').toLowerCase();

    if (name.contains('amazon') || name.contains('prime video')) {
      return 'https://www.primevideo.com/search/ref=atv_nb_sug?phrase=$encoded';
    }
    if (name.contains('netflix')) {
      return 'https://www.netflix.com/search?q=$encoded';
    }
    if (name.contains('hotstar') ||
        name.contains('jiohotstar') ||
        name.contains('disney')) {
      return country == 'in'
          ? 'https://www.hotstar.com/in/explore?search_query=$encoded'
          : 'https://www.disneyplus.com/search?q=$encoded';
    }
    if (name.contains('apple tv') || name.contains('itunes')) {
      return 'https://tv.apple.com/search?term=$encoded';
    }
    if (name.contains('youtube')) {
      return 'https://www.youtube.com/results?search_query=$encoded';
    }
    if (name.contains('google play')) {
      return 'https://play.google.com/store/search?q=$encoded&c=movies';
    }
    if (name == 'aha' || name.startsWith('aha ')) {
      return 'https://www.aha.video/search?q=$encoded';
    }
    if (name.contains('mubi')) {
      return 'https://mubi.com/en/search?query=$encoded';
    }
    if (name.contains('plex')) {
      return 'https://watch.plex.tv/search?query=$encoded';
    }
    if (name.contains('hulu')) {
      return 'https://www.hulu.com/search?q=$encoded';
    }
    if (name.contains('hbo') || name == 'max') {
      return 'https://play.max.com/search?q=$encoded';
    }
    if (name.contains('paramount')) {
      return 'https://www.paramountplus.com/search/?q=$encoded';
    }
    if (name.contains('peacock')) {
      return 'https://www.peacocktv.com/watch/search?q=$encoded';
    }

    return 'https://www.justwatch.com/$country/search?q=$encoded';
  }
}
