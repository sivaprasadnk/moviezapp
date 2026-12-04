import 'package:moviezapp/model/watch.provider.dart';

class WatchProviderCategory {
  final String label;
  final List<WatchProvider> providers;

  const WatchProviderCategory({
    required this.label,
    required this.providers,
  });
}

class MovieWatchProvider {
  String? link;
  List<WatchProvider> flatRate;
  List<WatchProvider> free;
  List<WatchProvider> ads;
  List<WatchProvider> rent;
  List<WatchProvider> buy;

  MovieWatchProvider({
    this.flatRate = const [],
    this.free = const [],
    this.ads = const [],
    this.rent = const [],
    this.buy = const [],
    this.link = '',
  });

  static List<WatchProvider> _parseList(dynamic raw) {
    if (raw is! List) return const [];
    final seenIds = <int>{};
    final items = <WatchProvider>[];
    for (final entry in raw) {
      if (entry is Map) {
        final parsed = WatchProvider.fromJson(Map<String, dynamic>.from(entry));
        final id = parsed.providerId ?? 0;
        if ((parsed.providerName ?? '').isNotEmpty && seenIds.add(id)) {
          items.add(parsed);
        }
      }
    }
    items.sort(
      (a, b) => (a.displayPriority ?? 999).compareTo(b.displayPriority ?? 999),
    );
    return items;
  }

  static List<WatchProvider> _mergeUnique(
    List<WatchProvider> first,
    List<WatchProvider> second,
  ) {
    final seenIds = <int>{};
    final merged = <WatchProvider>[];
    for (final p in [...first, ...second]) {
      final id = p.providerId ?? 0;
      if (seenIds.add(id)) {
        merged.add(p);
      }
    }
    merged.sort(
      (a, b) => (a.displayPriority ?? 999).compareTo(b.displayPriority ?? 999),
    );
    return merged;
  }

  factory MovieWatchProvider.fromJson(Map<String, dynamic> json) {
    return MovieWatchProvider(
      link: json['link'] ?? "",
      flatRate: _parseList(json['flatrate']),
      free: _parseList(json['free']),
      ads: _parseList(json['ads']),
      rent: _parseList(json['rent']),
      buy: _parseList(json['buy']),
    );
  }

  bool get hasAnyProviders =>
      flatRate.isNotEmpty ||
      free.isNotEmpty ||
      ads.isNotEmpty ||
      rent.isNotEmpty ||
      buy.isNotEmpty;

  List<WatchProviderCategory> get categories {
    final result = <WatchProviderCategory>[];
    if (flatRate.isNotEmpty) {
      result.add(WatchProviderCategory(label: 'Stream', providers: flatRate));
    }
    final freeCombined = _mergeUnique(free, ads);
    if (freeCombined.isNotEmpty) {
      result.add(
        WatchProviderCategory(label: 'Free', providers: freeCombined),
      );
    }
    if (rent.isNotEmpty) {
      result.add(WatchProviderCategory(label: 'Rent', providers: rent));
    }
    if (buy.isNotEmpty) {
      result.add(WatchProviderCategory(label: 'Buy', providers: buy));
    }
    return result;
  }

  @override
  String toString() {
    final namelist = flatRate.map((e) => e.providerName).toList();
    final logolist = flatRate.map((e) => e.logoPath).toList();
    return "link :$link \n name: $namelist \n logo: $logolist";
  }
}
