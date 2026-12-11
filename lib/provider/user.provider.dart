import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';

class UserProvider extends ChangeNotifier {
  final int _userRating = 0;
  int get userRating => _userRating;

  Future<int> getRating() async {
    return await UserRepo.getRating();
  }

  Future<void> updateRating(int value) async {
    await UserRepo.updateRating(value);
  }

  MediaListType _selectedListType = MediaListType.favourites;
  MediaListType get selectedListType => _selectedListType;

  void updateSelectedListType(MediaListType type) {
    _selectedListType = type;
    notifyListeners();
  }

  final Map<MediaListType, List<MovieDetails>> _moviesByList = {
    for (final t in MediaListType.values) t: <MovieDetails>[],
  };

  final Map<MediaListType, List<TvShowDetails>> _showsByList = {
    for (final t in MediaListType.values) t: <TvShowDetails>[],
  };

  List<MovieDetails> moviesForList(MediaListType type) =>
      _moviesByList[type] ?? const [];

  List<TvShowDetails> showsForList(MediaListType type) =>
      _showsByList[type] ?? const [];

  List<MovieDetails> get bookMarkMoviesList =>
      _moviesByList[MediaListType.favourites]!;

  List<TvShowDetails> get bookMarkShowsList =>
      _showsByList[MediaListType.favourites]!;

  bool _bookmarkListLoading = false;
  bool get bookmarkListLoading => _bookmarkListLoading;

  bool _bookmarkShowsListLoading = false;
  bool get bookmarkShowsListLoading => _bookmarkShowsListLoading;

  bool isMovieInCachedList(int id, MediaListType type) {
    return (_moviesByList[type] ?? const []).any((m) => m.id == id);
  }

  bool isShowInCachedList(int id, MediaListType type) {
    return (_showsByList[type] ?? const []).any((s) => s.id == id);
  }

  Future<int> getBookmarksCount({bool isGuest = false}) async {
    int total = 0;
    for (final type in MediaListType.values) {
      final mIds =
          await UserRepo.getSavedMovieIds(listType: type, isGuest: isGuest);
      final sIds =
          await UserRepo.getSavedShowIds(listType: type, isGuest: isGuest);
      total += mIds.length + sIds.length;
    }
    return total;
  }

  Future<void> loadAllSavedLists({required bool isGuest}) async {
    _bookmarkListLoading = true;
    _bookmarkShowsListLoading = true;
    notifyListeners();
    try {
      for (final type in MediaListType.values) {
        final results = await Future.wait([
          UserRepo.getMoviesInList(listType: type, isGuest: isGuest),
          UserRepo.getShowsInList(listType: type, isGuest: isGuest),
        ]);
        _moviesByList[type] = results[0] as List<MovieDetails>;
        _showsByList[type] = results[1] as List<TvShowDetails>;
      }
    } catch (err) {
      debugPrint('loadAllSavedLists failed: $err');
    } finally {
      _bookmarkListLoading = false;
      _bookmarkShowsListLoading = false;
      notifyListeners();
    }
  }

  Future<Map<MediaListType, bool>> getMovieListMembership(
    int id, {
    required bool isGuest,
  }) async {
    final map = <MediaListType, bool>{};
    for (final type in MediaListType.values) {
      final ids =
          await UserRepo.getSavedMovieIds(listType: type, isGuest: isGuest);
      map[type] = ids.contains(id);
    }
    return map;
  }

  Future<Map<MediaListType, bool>> getShowListMembership(
    int id, {
    required bool isGuest,
  }) async {
    final map = <MediaListType, bool>{};
    for (final type in MediaListType.values) {
      final ids =
          await UserRepo.getSavedShowIds(listType: type, isGuest: isGuest);
      map[type] = ids.contains(id);
    }
    return map;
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

  /// Toggles a movie in [listType] in-place without resetting navigation.
  Future<bool> toggleMovieInList(
    MovieDetails movie,
    MediaListType listType,
    BuildContext context,
  ) async {
    final isGuest = context.isGuestUser;
    final savedIds =
        await UserRepo.getSavedMovieIds(listType: listType, isGuest: isGuest);
    final exists = savedIds.contains(movie.id);

    if (exists) {
      await UserRepo.removeMovieFromList(
        movie.id,
        listType: listType,
        isGuest: isGuest,
      );
      _moviesByList[listType]?.removeWhere((m) => m.id == movie.id);
      notifyListeners();
      if (context.mounted) {
        context.showInfoToast(
          "${movie.title} removed from ${listType.label}!",
        );
      }
      return false;
    } else {
      await UserRepo.addMovieToList(
        movie,
        listType: listType,
        isGuest: isGuest,
      );
      final list = _moviesByList[listType]!;
      if (!list.any((m) => m.id == movie.id)) {
        list.insert(0, movie);
      }
      notifyListeners();
      if (context.mounted) {
        final suffix = isGuest ? ' (saved on device)' : '';
        context.showInfoToast(
          "${movie.title} added to ${listType.label}$suffix!",
        );
      }
      return true;
    }
  }

  /// Toggles a TV show in [listType] in-place without resetting navigation.
  Future<bool> toggleTvShowInList(
    TvShowDetails show,
    MediaListType listType,
    BuildContext context,
  ) async {
    final isGuest = context.isGuestUser;
    final savedIds =
        await UserRepo.getSavedShowIds(listType: listType, isGuest: isGuest);
    final exists = savedIds.contains(show.id);

    if (exists) {
      await UserRepo.removeShowFromList(
        show.id,
        listType: listType,
        isGuest: isGuest,
      );
      _showsByList[listType]?.removeWhere((s) => s.id == show.id);
      notifyListeners();
      if (context.mounted) {
        context.showInfoToast(
          "${show.name} removed from ${listType.label}!",
        );
      }
      return false;
    } else {
      await UserRepo.addShowToList(
        show,
        listType: listType,
        isGuest: isGuest,
      );
      final list = _showsByList[listType]!;
      if (!list.any((s) => s.id == show.id)) {
        list.insert(0, show);
      }
      notifyListeners();
      if (context.mounted) {
        final suffix = isGuest ? ' (saved on device)' : '';
        context.showInfoToast(
          "${show.name} added to ${listType.label}$suffix!",
        );
      }
      return true;
    }
  }

  // Legacy wrappers updated to toggle in-place
  Future addMovieToBookmarks(MovieDetails movie, BuildContext context) async {
    await toggleMovieInList(movie, MediaListType.favourites, context);
  }

  Future removeMovieFromBookmarks(
      MovieDetails movie, BuildContext context) async {
    await toggleMovieInList(movie, MediaListType.favourites, context);
  }

  Future addTvShowToBookmarks(TvShowDetails show, BuildContext context) async {
    await toggleTvShowInList(show, MediaListType.favourites, context);
  }

  Future removeTvShowFromBookmarks(
      TvShowDetails show, BuildContext context) async {
    await toggleTvShowInList(show, MediaListType.favourites, context);
  }

  void clearList() {
    for (final t in MediaListType.values) {
      _moviesByList[t]?.clear();
      _showsByList[t]?.clear();
    }
    notifyListeners();
  }

  Future getBookmarkedMovies(BuildContext context) async {
    await loadAllSavedLists(isGuest: context.isGuestUser);
  }

  Future getBookmarkedShows(BuildContext context) async {
    // Already loaded by loadAllSavedLists in getBookmarkedMovies, ensure fresh if called standalone.
    final isGuest = context.isGuestUser;
    _bookmarkShowsListLoading = true;
    notifyListeners();
    for (final type in MediaListType.values) {
      _showsByList[type] =
          await UserRepo.getShowsInList(listType: type, isGuest: isGuest);
    }
    _bookmarkShowsListLoading = false;
    notifyListeners();
  }
}
