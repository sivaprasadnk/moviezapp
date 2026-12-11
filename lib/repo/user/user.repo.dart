import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/utils/string.constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

var userColllection = FirebaseFirestore.instance.collection(kUsersCollection);

enum MediaListType {
  favourites,
  watchlist,
  watched,
}

extension MediaListTypeExt on MediaListType {
  String get label {
    switch (this) {
      case MediaListType.favourites:
        return 'Favourites';
      case MediaListType.watchlist:
        return 'Watchlist';
      case MediaListType.watched:
        return 'Watched';
    }
  }

  String get movieCollectionName {
    switch (this) {
      case MediaListType.favourites:
        return kMoviesCollection;
      case MediaListType.watchlist:
        return 'watchlistMovies';
      case MediaListType.watched:
        return 'watchedMovies';
    }
  }

  String get showCollectionName {
    switch (this) {
      case MediaListType.favourites:
        return kTvShowsCollection;
      case MediaListType.watchlist:
        return 'watchlistTvShows';
      case MediaListType.watched:
        return 'watchedTvShows';
    }
  }

  String get movieIdField {
    switch (this) {
      case MediaListType.favourites:
        return kBookMarkedMovieIdList;
      case MediaListType.watchlist:
        return 'watchlistMovieIdList';
      case MediaListType.watched:
        return 'watchedMovieIdList';
    }
  }

  String get showIdField {
    switch (this) {
      case MediaListType.favourites:
        return kBookMarkedShowIdList;
      case MediaListType.watchlist:
        return 'watchlistShowIdList';
      case MediaListType.watched:
        return 'watchedShowIdList';
    }
  }

  String get localMoviesKey => 'guest_saved_movies_$name';
  String get localShowsKey => 'guest_saved_shows_$name';
}

enum AccountType {
  emailPassword,
  googleSignIn,
}

extension AccountTypeExt on AccountType {
  String get value {
    switch (this) {
      case AccountType.emailPassword:
        return "email-Password";
      case AccountType.googleSignIn:
        return "google-signIn";
    }
  }
}

class UserRepo {
  static bool _shouldUseLocal(bool isGuest) {
    return isGuest || FirebaseAuth.instance.currentUser == null;
  }

  static Future addUserDetails() async {
    var user = FirebaseAuth.instance.currentUser!;

    await userColllection.doc(user.uid).set({
      kEmail: user.email,
      kRating: 0,
      kDisplayName: user.displayName,
      kBookMarkedMovieIdList: [],
      kBookMarkedShowIdList: [],
      'watchlistMovieIdList': [],
      'watchlistShowIdList': [],
      'watchedMovieIdList': [],
      'watchedShowIdList': [],
      kAccountType: AccountType.emailPassword.value,
      kCreatedDateTime: DateTime.now(),
    }, SetOptions(merge: true));
  }

  // ---------------- Local (Guest) Storage Helpers ----------------

  static Future<List<MovieDetails>> _getLocalMovies(
      MediaListType listType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(listType.localMoviesKey) ?? [];
      return rawList
          .map((item) =>
              MovieDetails.fromMap(json.decode(item) as Map<String, dynamic>))
          .toList();
    } catch (err) {
      debugPrint('_getLocalMovies failed: $err');
      return [];
    }
  }

  static Future<void> _saveLocalMovies(
      MediaListType listType, List<MovieDetails> movies) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = movies.map((m) => json.encode(m.toMap())).toList();
    await prefs.setStringList(listType.localMoviesKey, encoded);
  }

  static Future<List<TvShowDetails>> _getLocalShows(
      MediaListType listType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(listType.localShowsKey) ?? [];
      return rawList
          .map((item) =>
              TvShowDetails.fromMap(json.decode(item) as Map<String, dynamic>))
          .toList();
    } catch (err) {
      debugPrint('_getLocalShows failed: $err');
      return [];
    }
  }

  static Future<void> _saveLocalShows(
      MediaListType listType, List<TvShowDetails> shows) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = shows.map((s) => json.encode(s.toMap())).toList();
    await prefs.setStringList(listType.localShowsKey, encoded);
  }

  // ---------------- Unified List Operations ----------------

  static Future<List<int>> getSavedMovieIds({
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final local = await _getLocalMovies(listType);
      return local.map((m) => m.id).toList();
    }
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final docSnapshot = await userColllection.doc(userId).get();
      final data = docSnapshot.data();
      if (data == null || !data.containsKey(listType.movieIdField)) {
        return [];
      }
      final list = data[listType.movieIdField];
      if (list is List) {
        return list.whereType<num>().map((e) => e.toInt()).toList();
      }
    } catch (err) {
      debugPrint('getSavedMovieIds failed: $err');
    }
    return [];
  }

  static Future<List<int>> getSavedShowIds({
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final local = await _getLocalShows(listType);
      return local.map((s) => s.id).toList();
    }
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final docSnapshot = await userColllection.doc(userId).get();
      final data = docSnapshot.data();
      if (data == null || !data.containsKey(listType.showIdField)) {
        return [];
      }
      final list = data[listType.showIdField];
      if (list is List) {
        return list.whereType<num>().map((e) => e.toInt()).toList();
      }
    } catch (err) {
      debugPrint('getSavedShowIds failed: $err');
    }
    return [];
  }

  static Future<void> addMovieToList(
    MovieDetails movie, {
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final current = await _getLocalMovies(listType);
      if (!current.any((m) => m.id == movie.id)) {
        current.insert(0, movie);
        await _saveLocalMovies(listType, current);
      }
      return;
    }

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final ids = await getSavedMovieIds(listType: listType, isGuest: false);
    if (!ids.contains(movie.id)) {
      await userColllection
          .doc(userId)
          .collection(listType.movieCollectionName)
          .add(movie.toMap());
      ids.add(movie.id);
      await userColllection.doc(userId).set({
        listType.movieIdField: ids,
      }, SetOptions(merge: true));
    }
  }

  static Future<void> removeMovieFromList(
    int movieId, {
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final current = await _getLocalMovies(listType);
      current.removeWhere((m) => m.id == movieId);
      await _saveLocalMovies(listType, current);
      return;
    }

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await userColllection
        .doc(userId)
        .collection(listType.movieCollectionName)
        .where('id', isEqualTo: movieId)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }

    final ids = await getSavedMovieIds(listType: listType, isGuest: false);
    ids.remove(movieId);
    await userColllection.doc(userId).set({
      listType.movieIdField: ids,
    }, SetOptions(merge: true));
  }

  static Future<void> addShowToList(
    TvShowDetails show, {
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final current = await _getLocalShows(listType);
      if (!current.any((s) => s.id == show.id)) {
        current.insert(0, show);
        await _saveLocalShows(listType, current);
      }
      return;
    }

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final ids = await getSavedShowIds(listType: listType, isGuest: false);
    if (!ids.contains(show.id)) {
      await userColllection
          .doc(userId)
          .collection(listType.showCollectionName)
          .add(show.toMap());
      ids.add(show.id);
      await userColllection.doc(userId).set({
        listType.showIdField: ids,
      }, SetOptions(merge: true));
    }
  }

  static Future<void> removeShowFromList(
    int showId, {
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      final current = await _getLocalShows(listType);
      current.removeWhere((s) => s.id == showId);
      await _saveLocalShows(listType, current);
      return;
    }

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await userColllection
        .doc(userId)
        .collection(listType.showCollectionName)
        .where('id', isEqualTo: showId)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }

    final ids = await getSavedShowIds(listType: listType, isGuest: false);
    ids.remove(showId);
    await userColllection.doc(userId).set({
      listType.showIdField: ids,
    }, SetOptions(merge: true));
  }

  static Future<List<MovieDetails>> getMoviesInList({
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      return _getLocalMovies(listType);
    }
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final docs = (await userColllection
              .doc(userId)
              .collection(listType.movieCollectionName)
              .get())
          .docs;
      final seen = <int>{};
      final list = <MovieDetails>[];
      for (final d in docs) {
        final item = MovieDetails.fromBookmarkDoc(d);
        if (seen.add(item.id)) {
          list.add(item);
        }
      }
      return list;
    } catch (err) {
      debugPrint('getMoviesInList failed: $err');
      return [];
    }
  }

  static Future<List<TvShowDetails>> getShowsInList({
    MediaListType listType = MediaListType.favourites,
    bool isGuest = false,
  }) async {
    if (_shouldUseLocal(isGuest)) {
      return _getLocalShows(listType);
    }
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final docs = (await userColllection
              .doc(userId)
              .collection(listType.showCollectionName)
              .get())
          .docs;
      final seen = <int>{};
      final list = <TvShowDetails>[];
      for (final d in docs) {
        final item = TvShowDetails.fromDoc(d);
        if (seen.add(item.id)) {
          list.add(item);
        }
      }
      return list;
    } catch (err) {
      debugPrint('getShowsInList failed: $err');
      return [];
    }
  }

  /// Syncs any locally saved Guest lists up to Firestore when the user signs in.
  static Future<void> syncGuestListsToFirestore() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final listType in MediaListType.values) {
        final localMovies = await _getLocalMovies(listType);
        for (final movie in localMovies) {
          await addMovieToList(movie, listType: listType, isGuest: false);
        }
        if (localMovies.isNotEmpty) {
          await prefs.remove(listType.localMoviesKey);
        }

        final localShows = await _getLocalShows(listType);
        for (final show in localShows) {
          await addShowToList(show, listType: listType, isGuest: false);
        }
        if (localShows.isNotEmpty) {
          await prefs.remove(listType.localShowsKey);
        }
      }
    } catch (err) {
      debugPrint('syncGuestListsToFirestore failed: $err');
    }
  }

  // ---------------- Backwards-Compatible Legacy Methods ----------------

  static Future addMovieToBookmarks(MovieDetails movie) =>
      addMovieToList(movie, listType: MediaListType.favourites);

  static Future removeMovieFromBookmarks(MovieDetails movie) =>
      removeMovieFromList(movie.id, listType: MediaListType.favourites);

  static Future addShowToBookmarks(TvShowDetails show) =>
      addShowToList(show, listType: MediaListType.favourites);

  static Future removeTvShowFromBookmarks(TvShowDetails show) =>
      removeShowFromList(show.id, listType: MediaListType.favourites);

  static Future<List<int>> getBookmarkMovieIds({bool isGuest = false}) =>
      getSavedMovieIds(listType: MediaListType.favourites, isGuest: isGuest);

  static Future<List<int>> getBookmarkShowIds({bool isGuest = false}) =>
      getSavedShowIds(listType: MediaListType.favourites, isGuest: isGuest);

  static Future<List<MovieDetails>> getBookmarkedMovies(
          {bool isGuest = false}) =>
      getMoviesInList(listType: MediaListType.favourites, isGuest: isGuest);

  static Future<List<TvShowDetails>> getBookmarkedShows(
          {bool isGuest = false}) =>
      getShowsInList(listType: MediaListType.favourites, isGuest: isGuest);

  static Future<int> getRating() async {
    var userId = FirebaseAuth.instance.currentUser!.uid;

    DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userColllection.doc(userId).get();

    return snapshot.data()?[kRating] ?? 0;
  }

  static Future<void> updateRating(int rating) async {
    var userId = FirebaseAuth.instance.currentUser!.uid;

    await userColllection.doc(userId).update({
      kRating: rating,
    });
  }
}
