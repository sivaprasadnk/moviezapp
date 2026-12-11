class OttProviderOption {
  final String idQuery;
  final String name;

  const OttProviderOption({
    required this.idQuery,
    required this.name,
  });
}

class LanguageOption {
  final String code;
  final String name;

  const LanguageOption({
    required this.code,
    required this.name,
  });
}

class DiscoverSortOption {
  final String value;
  final String label;

  const DiscoverSortOption({
    required this.value,
    required this.label,
  });
}

class DiscoverFilter {
  final bool isMovie;
  final String? watchProviderIds;
  final String? originalLanguage;
  final int? releaseYear;
  final double minRating;
  final int? genreId;
  final String sortBy;

  const DiscoverFilter({
    this.isMovie = true,
    this.watchProviderIds,
    this.originalLanguage,
    this.releaseYear,
    this.minRating = 0.0,
    this.genreId,
    this.sortBy = 'popularity.desc',
  });

  bool get hasActiveFilters =>
      (watchProviderIds != null && watchProviderIds!.isNotEmpty) ||
      (originalLanguage != null && originalLanguage!.isNotEmpty) ||
      releaseYear != null ||
      minRating > 0 ||
      (genreId != null && genreId != 0) ||
      sortBy != 'popularity.desc';

  DiscoverFilter copyWith({
    bool? isMovie,
    String? watchProviderIds,
    bool clearWatchProvider = false,
    String? originalLanguage,
    bool clearLanguage = false,
    int? releaseYear,
    bool clearYear = false,
    double? minRating,
    int? genreId,
    bool clearGenre = false,
    String? sortBy,
  }) {
    return DiscoverFilter(
      isMovie: isMovie ?? this.isMovie,
      watchProviderIds: clearWatchProvider
          ? null
          : (watchProviderIds ?? this.watchProviderIds),
      originalLanguage:
          clearLanguage ? null : (originalLanguage ?? this.originalLanguage),
      releaseYear: clearYear ? null : (releaseYear ?? this.releaseYear),
      minRating: minRating ?? this.minRating,
      genreId: clearGenre ? null : (genreId ?? this.genreId),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  static const List<OttProviderOption> ottProviders = [
    OttProviderOption(idQuery: '8', name: 'Netflix'),
    OttProviderOption(idQuery: '119|9', name: 'Prime Video'),
    OttProviderOption(idQuery: '122|337|2336', name: 'Disney+ / Hotstar'),
    OttProviderOption(idQuery: '350', name: 'Apple TV+'),
    OttProviderOption(idQuery: '220', name: 'JioCinema'),
    OttProviderOption(idQuery: '237', name: 'SonyLIV'),
    OttProviderOption(idQuery: '232', name: 'ZEE5'),
    OttProviderOption(idQuery: '1899|384', name: 'Max'),
    OttProviderOption(idQuery: '15', name: 'Hulu'),
    OttProviderOption(idQuery: '283', name: 'Crunchyroll'),
  ];

  static const List<LanguageOption> languages = [
    LanguageOption(code: '', name: 'All Languages'),
    LanguageOption(code: 'en', name: 'English'),
    LanguageOption(code: 'ml', name: 'Malayalam'),
    LanguageOption(code: 'ta', name: 'Tamil'),
    LanguageOption(code: 'hi', name: 'Hindi'),
    LanguageOption(code: 'te', name: 'Telugu'),
    LanguageOption(code: 'kn', name: 'Kannada'),
    LanguageOption(code: 'ko', name: 'Korean'),
    LanguageOption(code: 'ja', name: 'Japanese'),
    LanguageOption(code: 'es', name: 'Spanish'),
    LanguageOption(code: 'fr', name: 'French'),
  ];

  static const List<DiscoverSortOption> sortOptions = [
    DiscoverSortOption(value: 'popularity.desc', label: 'Most Popular'),
    DiscoverSortOption(value: 'vote_average.desc', label: 'Highest Rated'),
    DiscoverSortOption(
        value: 'primary_release_date.desc', label: 'Newest First'),
    DiscoverSortOption(value: 'revenue.desc', label: 'Top Box Office'),
  ];
}
