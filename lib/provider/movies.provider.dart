import 'package:flutter/material.dart';
import 'package:moviezapp/model/actor.details.model.dart';
import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/model/credits.model.dart';
import 'package:moviezapp/model/crew.model.dart';
import 'package:moviezapp/model/discover.filter.model.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/related.video.model.dart';
import 'package:moviezapp/model/season.episode.model.dart';
import 'package:moviezapp/model/social.media.model.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/model/tv.shows.dart';
import 'package:moviezapp/model/tvshow.complete.details.model.dart';
import 'package:moviezapp/repo/movie/end.points.dart';
import 'package:moviezapp/repo/movie/movie.repo.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Content { movie, tvShow }

enum SearchFilterType { all, movies, tvShows, people }

enum SortBy {
  titleAscending,
  titleDescending,
  dateAscending,
  dateDescending,
  ratingAscending,
  ratingDescending,
}

extension SortExt on SortBy {
  String get displayTitle {
    switch (this) {
      case SortBy.titleAscending:
        return 'Title - Ascending';
      case SortBy.titleDescending:
        return 'Title - Descending';
      case SortBy.dateAscending:
        return 'Date - Ascending';
      case SortBy.dateDescending:
        return 'Date - Descending';
      case SortBy.ratingAscending:
        return "Rating - Ascending";
      case SortBy.ratingDescending:
        return "Rating - Descending";
    }
  }
}

class MoviesProvider extends ChangeNotifier {
  static const String _recentSearchKey = 'recent_search_queries_v1';

  String _moviesUrl = kDefaultMoviesUrl;
  String get moviesUrl => _moviesUrl;
  Future<void> updateMoviesUrl() async {
    _moviesUrl = await MovieRepo.getMoviesUrl();
    notifyListeners();
  }

  MovieCompleteDetailsModel? _movieCompleteDetails;
  MovieCompleteDetailsModel get movieCompleteDetails => _movieCompleteDetails!;

  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  SearchFilterType _searchFilter = SearchFilterType.all;
  SearchFilterType get searchFilter => _searchFilter;

  void updateSearchFilter(SearchFilterType filter) {
    _searchFilter = filter;
    notifyListeners();
  }

  List<String> _recentSearches = [];
  List<String> get recentSearches => _recentSearches;

  Future<void> loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _recentSearches = prefs.getStringList(_recentSearchKey) ?? [];
      notifyListeners();
    } catch (err) {
      debugPrint('loadRecentSearches failed: $err');
    }
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = List<String>.from(
        prefs.getStringList(_recentSearchKey) ?? _recentSearches,
      );
      current.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
      current.insert(0, trimmed);
      if (current.length > 10) {
        current.removeRange(10, current.length);
      }
      _recentSearches = current;
      await prefs.setStringList(_recentSearchKey, current);
      notifyListeners();
    } catch (err) {
      debugPrint('addRecentSearch failed: $err');
    }
  }

  Future<void> removeRecentSearch(String query) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _recentSearches.remove(query);
      await prefs.setStringList(_recentSearchKey, _recentSearches);
      notifyListeners();
    } catch (err) {
      debugPrint('removeRecentSearch failed: $err');
    }
  }

  Future<void> clearRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _recentSearches = [];
      await prefs.remove(_recentSearchKey);
      notifyListeners();
    } catch (err) {
      debugPrint('clearRecentSearches failed: $err');
    }
  }

  void updateQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  String _selectedSort = SortBy.titleAscending.displayTitle;
  String get selectedSort => _selectedSort;

  void updateSort(String value) {
    _selectedSort = value;
    notifyListeners();
  }

  int _selectedPage = 1;
  int get selectedPage => _selectedPage;

  void incrementPage() {
    _selectedPage = selectedPage + 1;
    notifyListeners();
  }

  void decrementPage() {
    _selectedPage = selectedPage - 1;
    notifyListeners();
  }

  bool _updateData = true;
  bool get updateData => _updateData;

  void updateDataStatus(bool value) {
    _updateData = value;
    notifyListeners();
  }

  ///
  ///  movies
  ///

  List<Genre> _movieGenreList = [];
  List<Genre> get movieGenreList => _movieGenreList;

  bool _moviesListLoading = true;
  bool get moviesListLoading => _moviesListLoading;

  List<Movie> _moviesList = [];
  List<Movie> get moviesList => _moviesList;

  Future getMoviesList() async {
    if (updateData) {
      _moviesListLoading = true;
      _moviesList = [];
      notifyListeners();
      try {
        if (moviesUrl.isEmpty) {
          await updateMoviesUrl();
        }
        _moviesList = await MovieRepo.getMoviesList(
            selectedRegion.regionCode, selectedPage, moviesUrl);
      } catch (err) {
        debugPrint('getMoviesList failed: $err');
      } finally {
        _moviesListLoading = false;
        notifyListeners();
      }
    }
  }

  bool _isSearchEnabled = false;
  bool get isSearchEnabled => _isSearchEnabled;

  void updateSearchEnabled(bool value) {
    _isSearchEnabled = value;
    notifyListeners();
  }

  List<Movie> _searchMoviesList = [];
  List<Movie> get searchMoviesList => _searchMoviesList;

  List<Movie> _filteredSearchMoviesList = [];
  List<Movie> get filteredSearchMoviesList => _filteredSearchMoviesList;

  List<Actor> _searchActorsList = [];
  List<Actor> get searchActorsList => _searchActorsList;

  void clearSearchList() {
    _searchMoviesList = [];
    _filteredSearchMoviesList = [];
    _searchTvShowList = [];
    _filteredSearchTvShowList = [];
    _searchActorsList = [];
    notifyListeners();
  }

  Future searchMovie(String query) async {
    _searchMoviesList = await MovieRepo.getMovieResultsList(
      moviesUrl,
      MovieType.search,
      query: query,
    );
    _filteredSearchMoviesList = _searchMoviesList;
    notifyListeners();
  }

  /// Unified search across Movies, TV Shows, and Actors/People.
  Future<void> searchAll(String query, {bool saveToHistory = true}) async {
    final trimmed = query.trim();
    _searchQuery = trimmed;
    if (trimmed.isEmpty) {
      _isSearching = false;
      clearSearchList();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        MovieRepo.getMovieResultsList(
          moviesUrl,
          MovieType.search,
          query: trimmed,
        ),
        MovieRepo.searchTvShow(trimmed),
        MovieRepo.searchActors(trimmed),
      ]);

      // Only apply if query hasn't changed mid-flight
      if (_searchQuery == trimmed) {
        _searchMoviesList = results[0] as List<Movie>;
        _filteredSearchMoviesList = _searchMoviesList;
        _searchTvShowList = results[1] as List<TvShow>;
        _filteredSearchTvShowList = _searchTvShowList;
        _searchActorsList = results[2] as List<Actor>;
        if (saveToHistory) {
          await addRecentSearch(trimmed);
        }
      }
    } catch (err) {
      debugPrint('searchAll failed: $err');
    } finally {
      if (_searchQuery == trimmed) {
        _isSearching = false;
        notifyListeners();
      }
    }
  }

  List<Movie> _similarMoviesList = [];
  List<Movie> get similarMoviesList => _similarMoviesList;

  void updateSimilarMoviesList(List<Movie> list) {
    _similarMoviesList = list;
    notifyListeners();
  }

  Movie? _selectedMovie;
  Movie? get selectedMovieSafe => _selectedMovie;
  Movie get selectedMovie =>
      _selectedMovie ??
      Movie(
        title: '',
        id: 0,
        backdropPath: '',
        posterPath: '',
        genreIdList: const [],
        voteAverage: 0,
        movieType: MovieType.trending,
        releaseDate: '',
      );

  void updateMovie(Movie movie) {
    _selectedMovie = movie;
    notifyListeners();
  }

  MovieDetails? _selectedMovieDetails;
  MovieDetails? get selectedMovieDetails => _selectedMovieDetails;

  void updateSelectedMovie(MovieDetails movie) {
    _selectedMovieDetails = movie;
    notifyListeners();
  }

  List<Movie> _similarMovieList = [];
  List<Movie> get similarMovieList => _similarMovieList;

  Future<List<Movie>> getSimilarMoviesList(int id, bool isWeb) async {
    _similarMovieList = await MovieRepo.getMovieResultsList(
      moviesUrl,
      MovieType.similar,
      id: id.toString(),
    );
    return _similarMovieList;
  }

  Future<MovieCompleteDetailsModel> getCompleteMovieDetails(int id, bool isWeb,
      {bool isGuest = false}) async {
    final regionCode = selectedRegion.regionCode;
    final detailsFuture = MovieRepo.getMovieDetails(id, regionCode: regionCode);
    final creditsFuture = getActorsList(id, 'movie');
    final videosFuture = getVideoList(id, "movie");
    final similarFuture = getSimilarMoviesList(id, isWeb);
    final providerFuture = MovieRepo.getWatchProviders(
      id,
      regionCode,
      show: 'movie',
    );
    final imagesFuture = MovieRepo.getMediaImages(id, 'movie');
    final reviewsFuture = MovieRepo.getReviews(id, 'movie');
    final socialFuture = getSocialMediaLinks(id, 'movie');
    final favFuture = checkIfMovieBookmarked(id, isGuest: isGuest);

    _selectedMovieDetails = await detailsFuture;
    final credits = await creditsFuture;
    final videos = await videosFuture;
    final similar = await similarFuture;
    final provider = await providerFuture;
    final images = await imagesFuture;
    final reviews = await reviewsFuture;
    await socialFuture;
    final isFav = await favFuture;

    MovieCollectionDetails? collectionDetails;
    if (_selectedMovieDetails?.belongsToCollection != null) {
      collectionDetails = await MovieRepo.getCollectionDetails(
        _selectedMovieDetails!.belongsToCollection!.id,
      );
    }

    _movieWatchProvider = provider;
    final model = MovieCompleteDetailsModel(
      movie: _selectedMovieDetails!,
      actorsList: credits.actors,
      crewList: credits.crew,
      isFavourite: isFav,
      overview: _selectedMovieDetails!.overview,
      similarMoviesList: similar,
      videoList: videos,
      provider: provider,
      images: images,
      reviews: reviews,
      collectionDetails: collectionDetails,
      socialMedia: _socialMediaModel,
    );
    _movieCompleteDetails = model;
    return model;
  }

  bool _similarMovieListLoading = true;
  bool get similarMovieListLoading => _similarMovieListLoading;

  List<Movie> _filteredMoviesList = [];
  List<Movie> get filteredMoviesList => _filteredMoviesList;

  List<Movie> _filmographyMoviesList = [];
  List<Movie> get filmographyMoviesList => _filmographyMoviesList;

  List<TvShow> _filmographyTvShowsList = [];
  List<TvShow> get filmographyTvShowsList => _filmographyTvShowsList;

  void updateFilteredMoviesList(List<Movie> list) {
    _filteredMoviesList = list;
    notifyListeners();
  }

  void updateFilmographyMoviesList(List<Movie> list) {
    _filmographyMoviesList = list;
    notifyListeners();
  }

  void updateFilmographyTvShowsList(List<TvShow> list) {
    _filmographyTvShowsList = list;
    notifyListeners();
  }

  Genre? _selectedMovieGenre;
  Genre get selectedMovieGenre =>
      _selectedMovieGenre ?? Genre(id: 0, name: 'All');

  void updateMovieGenre(Genre genre, MovieType type, {List<Movie>? movies}) {
    _selectedMovieGenre = genre;
    _filteredMoviesList = [];
    _selectedSort = SortBy.titleAscending.displayTitle;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 250)).then((value) {
      if (genre.id == 0) {
        if (type == MovieType.nowPlaying) {
          _filteredMoviesList = _moviesList.nowPlayingMovies(20);
        } else if (type == MovieType.topRated) {
          _filteredMoviesList = _moviesList.popularMovies(20);
        } else if (type == MovieType.upcoming) {
          _filteredMoviesList = _moviesList.upcomingMovies(20);
        } else if (type == MovieType.filmography) {
          _filteredMoviesList = List<Movie>.from(_filmographyMoviesList);
        } else {
          _filteredSearchMoviesList = List<Movie>.from(_searchMoviesList);
        }
      } else {
        if (type == MovieType.nowPlaying) {
          _filteredMoviesList =
              genre.getFilteredList(_moviesList.nowPlayingMovies(20));
        } else if (type == MovieType.topRated) {
          _filteredMoviesList =
              genre.getFilteredList(_moviesList.popularMovies(20));
        } else if (type == MovieType.upcoming) {
          _filteredMoviesList =
              genre.getFilteredList(_moviesList.upcomingMovies(20));
        } else if (type == MovieType.filmography) {
          _filteredMoviesList = genre.getFilteredList(_filmographyMoviesList);
        } else {
          _filteredSearchMoviesList = genre.getFilteredList(_searchMoviesList);
        }
      }
      _filteredMoviesList.sort((a, b) => a.title.compareTo(b.title));
      _filteredSearchMoviesList.sort((a, b) => a.title.compareTo(b.title));

      notifyListeners();
    });
  }

  Future getMovieGenres() async {
    _movieGenreList = await MovieRepo.getGenreList('movie');
    if (_movieGenreList.isNotEmpty) {
      _selectedMovieGenre = _movieGenreList[0];
    }
    notifyListeners();
  }

  ///
  ///  tvshows
  ///

  TvShow? _selectedTvShow;
  TvShow? get selectedTvShowSafe => _selectedTvShow;
  TvShow get selectedTvShow =>
      _selectedTvShow ??
      TvShow(
        name: '',
        id: 0,
        backdropPath: '',
        posterPath: '',
        genreIdList: const [],
        voteAverage: 0,
        tvShowType: TvShowType.trending,
      );

  void updateSelectedTvShow(TvShow show) {
    _selectedTvShow = show;
    notifyListeners();
  }

  Future getTVGenres() async {
    _tvGenreList = await MovieRepo.getGenreList('tv');
    if (_tvGenreList.isNotEmpty) {
      _selectedTvGenre = _tvGenreList[0];
    }
    notifyListeners();
  }

  List<TvShow> _searchTvShowList = [];
  List<TvShow> get searchTvShowList => _searchTvShowList;

  List<TvShow> _filteredSearchTvShowList = [];
  List<TvShow> get filteredSearchTvShowList => _filteredSearchTvShowList;

  Future searchTvShow(String query) async {
    _searchTvShowList = await MovieRepo.searchTvShow(query);
    _filteredSearchTvShowList = _searchTvShowList;
    notifyListeners();
  }

  List<Genre> _tvGenreList = [];
  List<Genre> get tvGenreList => _tvGenreList;

  Genre? _selectedTvGenre;
  Genre get selectedTvGenre => _selectedTvGenre ?? Genre(id: 0, name: 'All');

  bool _tvShowListLoading = true;
  bool get tvShowListLoading => _tvShowListLoading;

  Future getTvShowsList({bool force = false}) async {
    if (updateData || force || _tvShowsList.isEmpty) {
      _tvShowListLoading = true;
      _tvShowsList = [];
      notifyListeners();
      try {
        _tvShowsList =
            await MovieRepo.getTvShowsList(selectedRegion.regionCode);
      } catch (err) {
        debugPrint('getTvShowsList failed: $err');
      } finally {
        _tvShowListLoading = false;
        notifyListeners();
      }
    }
  }

  Future<TvShowCompleteDetailsModel> getCompleteTvShowDetails(int id,
      {bool isGuest = false}) async {
    final regionCode = selectedRegion.regionCode;
    final showFuture = MovieRepo.getTvShowDetails(id, regionCode: regionCode);
    final creditsFuture = getActorsList(id, 'tv');
    final videosFuture = getVideoList(id, "tv");
    final similarFuture = MovieRepo.getSimilarTvShowList(id);
    final providerFuture = MovieRepo.getWatchProviders(
      id,
      regionCode,
      show: 'tv',
    );
    final imagesFuture = MovieRepo.getMediaImages(id, 'tv');
    final reviewsFuture = MovieRepo.getReviews(id, 'tv');
    final socialFuture = getSocialMediaLinks(id, 'tv');
    final favFuture = checkIfTvShowBookmarked(id, isGuest: isGuest);

    _selectedShowDetails = await showFuture;
    final credits = await creditsFuture;
    final videos = await videosFuture;
    final similar = await similarFuture;
    final provider = await providerFuture;
    final images = await imagesFuture;
    final reviews = await reviewsFuture;
    await socialFuture;
    final isFav = await favFuture;

    _actorsList
      ..clear()
      ..addAll(credits.actors);
    _crewList
      ..clear()
      ..addAll(credits.crew);
    _actorsListLoading = false;
    _similarTvShowList = similar;
    _similarTvShowsLoading = false;
    _tvWatchProvider = provider;
    notifyListeners();

    return TvShowCompleteDetailsModel(
      tvShow: _selectedShowDetails!,
      actorsList: credits.actors,
      crewList: credits.crew,
      isFavourite: isFav,
      overview: _selectedShowDetails!.overview,
      similarTvShowsList: similar,
      videoList: videos,
      provider: provider,
      images: images,
      reviews: reviews,
      socialMedia: _socialMediaModel,
    );
  }

  Future<TvSeasonDetails?> getTvSeasonDetails(int tvId, int seasonNumber) {
    return MovieRepo.getTvSeasonDetails(tvId, seasonNumber);
  }

  void updateFilteredTvShowsList(List<TvShow> list) {
    _filteredTvShowsList = list;
    notifyListeners();
  }

  TvShowDetails? _selectedShowDetails;
  TvShowDetails? get selectedShowDetails => _selectedShowDetails;

  List<TvShow> _similarTvShowList = [];
  List<TvShow> get similarTvShowList => _similarTvShowList;

  List<TvShow> _filteredTvShowsList = [];
  List<TvShow> get filteredTvShowsList => _filteredTvShowsList;

  List<TvShow> _tvShowsList = [];
  List<TvShow> get tvShowsList => _tvShowsList;

  void updateTvShowGenre(Genre genre, TvShowType type) {
    _selectedTvGenre = genre;
    _filteredTvShowsList = [];
    if (genre.id == 0) {
      if (type == TvShowType.airingToday) {
        _filteredTvShowsList = _tvShowsList.airingTodayShows(20);
      } else if (type == TvShowType.topRated) {
        _filteredTvShowsList = _tvShowsList.topRatedShows(20);
      } else if (type == TvShowType.popular) {
        _filteredTvShowsList = _tvShowsList.popularShows(20);
      } else if (type == TvShowType.filmography) {
        _filteredTvShowsList = List<TvShow>.from(_filmographyTvShowsList);
      } else {
        _filteredSearchTvShowList = List<TvShow>.from(_searchTvShowList);
      }
    } else {
      if (type == TvShowType.airingToday) {
        _filteredTvShowsList =
            genre.getFilteredTvShowsList(_tvShowsList.airingTodayShows(20));
      } else if (type == TvShowType.popular) {
        _filteredTvShowsList =
            genre.getFilteredTvShowsList(_tvShowsList.popularShows(20));
      } else if (type == TvShowType.topRated) {
        _filteredTvShowsList =
            genre.getFilteredTvShowsList(_tvShowsList.topRatedShows(20));
      } else if (type == TvShowType.filmography) {
        _filteredTvShowsList =
            genre.getFilteredTvShowsList(_filmographyTvShowsList);
      } else {
        _filteredSearchTvShowList =
            genre.getFilteredTvShowsList(_searchTvShowList);
      }
    }
    notifyListeners();
  }

  bool _similarTvShowsLoading = true;
  bool get similarTvShowsLoading => _similarTvShowsLoading;

  Future getSimilarTvShowsList(int id) async {
    _similarTvShowsLoading = true;
    _similarTvShowList = [];
    notifyListeners();
    _similarTvShowList = await MovieRepo.getSimilarTvShowList(id);
    _similarTvShowsLoading = false;
    notifyListeners();
  }

  MovieWatchProvider? _movieWatchProvider;
  MovieWatchProvider? get movieWatchProvider => _movieWatchProvider;

  MovieWatchProvider? _tvWatchProvider;
  MovieWatchProvider? get tvWatchProvider => _tvWatchProvider;

  bool _tvWatchProviderLoading = false;
  bool get tvWatchProviderLoading => _tvWatchProviderLoading;

  Future<void> getTvWatchProviders(int id) async {
    _tvWatchProviderLoading = true;
    _tvWatchProvider = null;
    notifyListeners();
    _tvWatchProvider = await MovieRepo.getWatchProviders(
      id,
      selectedRegion.regionCode,
      show: 'tv',
    );
    _tvWatchProviderLoading = false;
    notifyListeners();
  }

  Future getTvShowDetails(int id) async {
    _tvWatchProvider = null;
    _selectedShowDetails = await MovieRepo.getTvShowDetails(
      id,
      regionCode: selectedRegion.regionCode,
    );
    getActorsList(id, 'tv').then((credits) {
      _actorsList
        ..clear()
        ..addAll(credits.actors);
      _crewList
        ..clear()
        ..addAll(credits.crew);
      _actorsListLoading = false;
      notifyListeners();
    });
    getVideoList(id, "tv");
    getSocialMediaLinks(id, "tv");
    getSimilarTvShowsList(id);
    getTvWatchProviders(id);
    notifyListeners();
  }

  ///
  ///  Discover & Advanced Filters
  ///

  DiscoverFilter _discoverFilter = const DiscoverFilter();
  DiscoverFilter get discoverFilter => _discoverFilter;

  List<Movie> _discoverMoviesList = [];
  List<Movie> get discoverMoviesList => _discoverMoviesList;

  List<TvShow> _discoverTvShowsList = [];
  List<TvShow> get discoverTvShowsList => _discoverTvShowsList;

  bool _discoverLoading = false;
  bool get discoverLoading => _discoverLoading;

  bool _discoverLoadingMore = false;
  bool get discoverLoadingMore => _discoverLoadingMore;

  int _discoverPage = 1;
  int get discoverPage => _discoverPage;

  bool _discoverHasMore = true;
  bool get discoverHasMore => _discoverHasMore;

  Future<void> ensureGenresLoaded() async {
    if (_movieGenreList.isEmpty) {
      await getMovieGenres();
    }
    if (_tvGenreList.isEmpty) {
      await getTVGenres();
    }
  }

  Future<void> updateDiscoverFilter(DiscoverFilter filter) async {
    _discoverFilter = filter;
    await fetchDiscoverResults(loadMore: false);
  }

  Future<void> resetDiscoverFilters() async {
    _discoverFilter = DiscoverFilter(isMovie: _discoverFilter.isMovie);
    await fetchDiscoverResults(loadMore: false);
  }

  Future<void> fetchDiscoverResults({bool loadMore = false}) async {
    if (loadMore) {
      if (_discoverLoadingMore || !_discoverHasMore) return;
      _discoverLoadingMore = true;
      _discoverPage += 1;
    } else {
      _discoverLoading = true;
      _discoverPage = 1;
      _discoverHasMore = true;
      _discoverMoviesList = [];
      _discoverTvShowsList = [];
    }
    notifyListeners();

    try {
      await ensureGenresLoaded();
      final regionCode = selectedRegion.regionCode;
      if (_discoverFilter.isMovie) {
        final fetched = await MovieRepo.discoverMovies(
          _discoverFilter,
          regionCode,
          page: _discoverPage,
        );
        if (fetched.isEmpty) {
          _discoverHasMore = false;
        } else if (loadMore) {
          final existingIds = _discoverMoviesList.map((m) => m.id).toSet();
          _discoverMoviesList.addAll(
            fetched.where((m) => !existingIds.contains(m.id)),
          );
        } else {
          _discoverMoviesList = fetched;
        }
      } else {
        final fetched = await MovieRepo.discoverTvShows(
          _discoverFilter,
          regionCode,
          page: _discoverPage,
        );
        if (fetched.isEmpty) {
          _discoverHasMore = false;
        } else if (loadMore) {
          final existingIds = _discoverTvShowsList.map((s) => s.id).toSet();
          _discoverTvShowsList.addAll(
            fetched.where((s) => !existingIds.contains(s.id)),
          );
        } else {
          _discoverTvShowsList = fetched;
        }
      }
    } catch (err) {
      debugPrint('fetchDiscoverResults failed: $err');
    } finally {
      _discoverLoading = false;
      _discoverLoadingMore = false;
      notifyListeners();
    }
  }

  ///
  ///  others
  ///

  String _selectedRegion = "India";
  String get selectedRegion => _selectedRegion;

  void updateRegion(String value) {
    _selectedRegion = value;
    notifyListeners();
  }

  SocialMediaModel _socialMediaModel = SocialMediaModel(
    fbId: "",
    imdbId: "",
    instaId: "",
    twitterId: "",
    wikipediaId: "",
    isLoading: true,
  );

  void updateSocialMedia(SocialMediaModel model) {
    _socialMediaModel = model;
    notifyListeners();
  }

  Future getSocialMediaLinks(int id, String show) async {
    _socialMediaModel = SocialMediaModel(
      fbId: "",
      imdbId: "",
      instaId: "",
      twitterId: "",
      wikipediaId: "",
      isLoading: true,
    );
    notifyListeners();
    _socialMediaModel = await MovieRepo.getSocialMedia(id, show);

    notifyListeners();
  }

  SocialMediaModel get socialMediaModel => _socialMediaModel;

  Content _selectedContentType = Content.movie;
  Content get selectedContentType => _selectedContentType;

  void updateContentType(Content type) {
    _selectedContentType = type;
    _carousalIndex = 0;
    notifyListeners();
    if (type == Content.tvShow) {
      if (_tvGenreList.isEmpty) {
        getTVGenres();
      }
      if (_tvShowsList.isEmpty) {
        getTvShowsList(force: true);
      }
    } else {
      if (_movieGenreList.isEmpty) {
        getMovieGenres();
      }
      if (_moviesList.isEmpty) {
        getMoviesList();
      }
    }
  }

  int _carousalIndex = 0;
  int get carousalIndex => _carousalIndex;

  void updateCarousalIndex(int index) {
    _carousalIndex = index;
    notifyListeners();
  }

  final List<Actor> _actorsList = [];
  List<Actor> get actorsList => _actorsList;

  final List<Crew> _crewList = [];
  List<Crew> get crewList => _crewList;

  List<RelatedVideoModel> _videoList = [];
  List<RelatedVideoModel> get videoList => _videoList;

  bool _actorsListLoading = true;
  bool get actorsListLoading => _actorsListLoading;

  bool _videosLoading = true;
  bool get videosLoading => _videosLoading;

  void updateActorsListLoading(bool value) {
    _actorsListLoading = value;
    notifyListeners();
  }

  void clearDetails() {
    _actorsList.clear();
    _crewList.clear();
    _videoList.clear();
    _similarMovieList.clear();
    _actorsListLoading = true;
    _videosLoading = true;
    _similarMovieListLoading = true;
  }

  Future<CreditsModel> getActorsList(int id, String show) async {
    var credits = await MovieRepo.getCreditsList(id, show);
    credits.crew.sort((a, b) => a.order.compareTo(b.order));
    return credits;
  }

  Future<List<RelatedVideoModel>> getVideoList(int id, String show) async {
    _videosLoading = true;
    _videoList = [];
    _videoList = await MovieRepo.getRelatedVideos(id, show);
    _videosLoading = false;
    notifyListeners();
    return _videoList;
  }

  Future<ActorDetailsModel?> getActorDetails(int id) async {
    return await MovieRepo.getActorDetails(id);
  }

  Future<List<Movie>> getActorFilms(int id) async {
    return await MovieRepo.getActorFilms(id);
  }

  Future<List<TvShow>> getActorTvShows(int id) async {
    return await MovieRepo.getActorTvShows(id);
  }

  Future<bool> checkIfMovieBookmarked(int id, {bool isGuest = false}) async {
    var savedIds = await UserRepo.getSavedMovieIds(
      listType: MediaListType.favourites,
      isGuest: isGuest,
    );
    return savedIds.contains(id);
  }

  Future<bool> checkIfTvShowBookmarked(int id, {bool isGuest = false}) async {
    var savedIds = await UserRepo.getSavedShowIds(
      listType: MediaListType.favourites,
      isGuest: isGuest,
    );
    return savedIds.contains(id);
  }
}
