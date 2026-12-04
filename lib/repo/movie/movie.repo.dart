import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:moviezapp/model/actor.details.model.dart';
import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/credits.model.dart';
import 'package:moviezapp/model/crew.model.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/related.video.model.dart';
import 'package:moviezapp/model/social.media.model.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/model/tv.shows.dart';
import 'package:moviezapp/repo/movie/api.key.dart';
import 'package:moviezapp/repo/movie/end.points.dart';
import 'package:moviezapp/utils/extensions/movie.type.extension.dart';

class MovieRepo {
  static final logger = Logger();
  static const Duration _timeout = Duration(seconds: 15);
  static const Duration _configTimeout = Duration(seconds: 6);

  static const Map<String, String> _jsonHeaders = {
    HttpHeaders.contentTypeHeader: "application/json",
  };

  /// Performs a TMDB GET request trying `api.tmdb.org` and `api.themoviedb.org` for ISP resilience.
  static Future<http.Response?> _tmdbGet(String url) async {
    final candidates = <String>[url];
    if (url.startsWith(kBaseUrl)) {
      candidates.add(url.replaceFirst(kBaseUrl, kFallbackTmdbBaseUrl));
    } else if (url.startsWith(kFallbackTmdbBaseUrl)) {
      candidates.add(url.replaceFirst(kFallbackTmdbBaseUrl, kBaseUrl));
    }

    for (final candidate in candidates) {
      try {
        final response = await http
            .get(Uri.parse(candidate), headers: _jsonHeaders)
            .timeout(_timeout);
        if (response.statusCode == 200) {
          return response;
        }
      } catch (err) {
        debugPrint('TMDB GET failed ($candidate): $err');
      }
    }
    return null;
  }

  /// Fetches movie or TV genres via Cloud Function HTTP GET (for movies) with direct TMDB fallback.
  static Future<List<Genre>> getGenreList(String show) async {
    final List<Genre> list = [];
    if (show == 'movie') {
      try {
        final response = await http
            .get(Uri.parse(kDefaultGenresUrl), headers: _jsonHeaders)
            .timeout(_configTimeout);

        if (response.statusCode == 200) {
          final body = json.decode(response.body) as Map<String, dynamic>;
          final rawGenres = body['data']?['genres'];
          if (rawGenres is List && rawGenres.isNotEmpty) {
            for (var i in rawGenres) {
              if (i is Map) {
                list.add(Genre.fromJson(Map<String, dynamic>.from(i)));
              }
            }
          }
        }
      } catch (err) {
        debugPrint('getGenreList HTTP GET failed, falling back to TMDB: $err');
      }
    }

    if (list.isNotEmpty) {
      return list;
    }

    return await getGenreListFromTmdb(show);
  }

  /// Fetches genres directly from TMDB v3.
  static Future<List<Genre>> getGenreListFromTmdb(String show) async {
    final List<Genre> list = [];
    final mediaType = show == 'tv' ? 'tv' : 'movie';
    final url = "${kBaseUrl}genre/$mediaType/list?api_key=$apiKey";
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        final rawGenres = item['genres'];
        if (rawGenres is List) {
          for (var i in rawGenres) {
            if (i is Map<String, dynamic>) {
              list.add(Genre.fromJson(i));
            }
          }
        }
      }
    } catch (err) {
      debugPrint('getGenreListFromTmdb failed: $err');
    }
    return list;
  }

  static List<Movie> _parseMovieList(dynamic rawList, MovieType type) {
    final List<Movie> list = [];
    if (rawList is! List) return list;
    for (var i in rawList) {
      if (i is Map) {
        final data = Map<String, dynamic>.from(i);
        if (data['backdrop_path'] != null &&
            data['poster_path'] != null &&
            data['genre_ids'] != null) {
          list.add(Movie.fromJson(data, type));
        }
      }
    }
    return list.uniqueList(type);
  }

  static String? _buildTmdbMovieUrl(
    MovieType type, {
    String? id,
    String? region,
    String? query,
  }) {
    final regionSuffix =
        (region != null && region.isNotEmpty) ? '&region=$region' : '';
    switch (type) {
      case MovieType.trending:
        return '$kTrendingMoviesUrl$regionSuffix';
      case MovieType.nowPlaying:
        return '$kNowPlayingMoviesUrl$regionSuffix';
      case MovieType.topRated:
        return '$kTopRatedMoviesUrl$regionSuffix';
      case MovieType.upcoming:
        return '$kUpcomingMoviesUrl$regionSuffix';
      case MovieType.search:
        final encoded = Uri.encodeQueryComponent(query ?? '');
        if (encoded.isEmpty) return null;
        return '${kBaseUrl}search/movie?api_key=$apiKey&query=$encoded';
      case MovieType.similar:
        if (id == null || id.isEmpty) return null;
        return '${kBaseUrl}movie/$id/similar?api_key=$apiKey';
      case MovieType.bookmarks:
      case MovieType.filmography:
        return null;
    }
  }

  static Future<List<Movie>> _getMovieResultsFromTmdb(
    MovieType type, {
    String? id,
    String? region,
    String? query,
  }) async {
    final tmdbUrl = _buildTmdbMovieUrl(
      type,
      id: id,
      region: region,
      query: query,
    );
    if (tmdbUrl == null) return <Movie>[];

    try {
      final response = await _tmdbGet(tmdbUrl);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return _parseMovieList(item['results'], type);
      }
    } catch (err) {
      debugPrint('TMDB fallback ($type) failed: $err');
    }
    return <Movie>[];
  }

  /// Fetches movie results from the configured Cloud Function URL, falling back to TMDB v3.
  static Future<List<Movie>> getMovieResultsList(
    String url,
    MovieType type, {
    String? id,
    String? region,
    String? query,
    String? sortBy,
  }) async {
    final effectiveUrl = url.trim().isNotEmpty ? url.trim() : kDefaultMoviesUrl;
    List<Movie> list = [];
    try {
      final params1 = <String, String>{
        "type": type.typeValue,
        "id": id ?? "",
        "region": region ?? "",
        "query": query ?? "",
        "sortBy": sortBy ?? "",
      };

      final response1 = await http
          .post(Uri.parse(effectiveUrl), body: params1)
          .timeout(_timeout);

      if (response1.statusCode == 200) {
        final item = json.decode(response1.body) as Map<String, dynamic>;
        list = _parseMovieList(item['data'], type);
      }
    } catch (err) {
      debugPrint('getMovieResultsList ($type) Cloud Function failed: $err');
    }

    if (list.isEmpty && type != MovieType.search) {
      list = await _getMovieResultsFromTmdb(
        type,
        id: id,
        region: region,
        query: query,
      );
    } else if (list.isEmpty &&
        type == MovieType.search &&
        (query ?? '').trim().isNotEmpty) {
      list = await _getMovieResultsFromTmdb(
        type,
        id: id,
        region: region,
        query: query,
      );
    }

    return list;
  }

  /// movies

  static Future<MovieDetails?> getMovieDetails(int id) async {
    MovieDetails? movie;
    try {
      var url = "${kBaseUrl}movie/$id?api_key=$apiKey";
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        movie = MovieDetails.fromJson(item);
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return movie;
  }

  ///
  ///  tvshows
  ///

  static Future<List<TvShow>> getTvShowsResultsList(
      String url, TvShowType type) async {
    List<TvShow> list = [];
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        var movieList = item['results'] as List;
        if (movieList.isNotEmpty) {
          for (var i in movieList) {
            if (i['backdrop_path'] != null && i['poster_path'] != null) {
              list.add(TvShow.fromJson(i, type));
            }
          }
        }
      }
    } catch (err) {
      debugPrint(err.toString());
      return <TvShow>[];
    }
    list = list.toSet().toList();
    return list;
  }

  static Future<List<TvShow>> getTrendingTvShowList(String region) async {
    return await getTvShowsResultsList(
        "$kTrendingTvShowsUrl&region=$region", TvShowType.trending);
  }

  static Future<List<TvShow>> getPopularTvShowList(String region) async {
    return await getTvShowsResultsList(
        "$kPopularTvShowsUrl&region=$region", TvShowType.popular);
  }

  static Future<List<TvShow>> getTopRatedTvShowList(String region) async {
    return await getTvShowsResultsList(
        "$kTopRatedTvShowsUrl&region=$region", TvShowType.topRated);
  }

  static Future<List<TvShow>> getAiringTodayTvShowList(String region) async {
    return await getTvShowsResultsList(
        "$kAiringTodayTvShowsUrl&region=$region", TvShowType.airingToday);
  }

  static Future<List<TvShow>> getSimilarTvShowList(int id) async {
    var url = "${kBaseUrl}tv/$id/similar?api_key=$apiKey";
    return await getTvShowsResultsList(url, TvShowType.similar);
  }

  static Future<TvShowDetails?> getTvShowDetails(int id) async {
    TvShowDetails? show;
    try {
      var url = "${kBaseUrl}tv/$id?api_key=$apiKey";
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        show = TvShowDetails.fromJson(item);
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return show;
  }

  static Future<CreditsModel> getCreditsList(int id, String show) async {
    List<Actor> actorsList = [];
    List<Crew> crewList = [];

    try {
      var url = "$kBaseUrl$show/$id/credits?api_key=$apiKey";
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        var castList = item['cast'] as List;
        if (castList.isNotEmpty) {
          for (var i in castList) {
            actorsList.add(Actor.fromJson(i));
          }
        }
        var crewsList = item['crew'] as List;
        if (crewsList.isNotEmpty) {
          for (var i in crewsList) {
            crewList.add(Crew.fromJson(i));
          }
        }
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return CreditsModel(actors: actorsList, crew: crewList);
  }

  static Future<List<RelatedVideoModel>> getRelatedVideos(
      int movieId, String show) async {
    List<RelatedVideoModel> videoList = [];
    var url = "$kBaseUrl$show/$movieId/videos?api_key=$apiKey";
    try {
      final response = await _tmdbGet(url);

      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        var videos = item['results'] as List;
        if (videos.isNotEmpty) {
          for (var i in videos) {
            videoList.add(RelatedVideoModel.fromJson(i));
          }
        }
      }
    } catch (err) {
      debugPrint(err.toString());
      return videoList;
    }

    return videoList;
  }

  static Future<SocialMediaModel> getSocialMedia(int id, String show) async {
    var url = "$kBaseUrl$show/$id/external_ids?api_key=$apiKey";
    try {
      final response = await _tmdbGet(url);

      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return SocialMediaModel.fromJson(item);
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return SocialMediaModel(
      fbId: '',
      imdbId: "",
      instaId: "",
      twitterId: "",
      wikipediaId: "",
      isLoading: false,
    );
  }

  static Future<List<Movie>> getMoviesList(
      String region, int page, String url) async {
    final results = await Future.wait([
      getMovieResultsList(url, MovieType.trending, region: region),
      getMovieResultsList(url, MovieType.nowPlaying,
          region: region, sortBy: 'title'),
      getMovieResultsList(url, MovieType.topRated,
          region: region, sortBy: 'vote'),
      getMovieResultsList(url, MovieType.upcoming,
          region: region, sortBy: 'release_date'),
    ]);

    final List<Movie> finalList = [
      ...results[0],
      ...results[1],
      ...results[2],
    ];

    final now = DateTime.now();
    for (final movie in results[3]) {
      final releaseDate = DateTime.tryParse(movie.releaseDate);
      if (releaseDate == null || releaseDate.isAfter(now)) {
        finalList.add(movie);
      }
    }

    return finalList;
  }

  static Future<List<TvShow>> getTvShowsList(String region) async {
    final results = await Future.wait([
      getTrendingTvShowList(region),
      getAiringTodayTvShowList(region),
      getPopularTvShowList(region),
      getTopRatedTvShowList(region),
    ]);

    return [
      ...results[0],
      ...results[1],
      ...results[2],
      ...results[3],
    ];
  }

  static Future<List<TvShow>> searchTvShow(String query) async {
    var url =
        "${kBaseUrl}search/tv?api_key=$apiKey&query=${Uri.encodeQueryComponent(query)}";
    return await getTvShowsResultsList(url, TvShowType.search);
  }

  static Future<ActorDetailsModel?> getActorDetails(int id) async {
    var url = "${kBaseUrl}person/$id?api_key=$apiKey";
    ActorDetailsModel? actor;
    try {
      final response = await _tmdbGet(url);

      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        actor = ActorDetailsModel.fromJson(item);
        return actor;
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return actor;
  }

  static Future<List<Movie>> getActorFilms(int id) async {
    var url = '${kBaseUrl}person/$id/movie_credits?api_key=$apiKey';

    List<Movie> list = [];
    try {
      final response = await _tmdbGet(url);

      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body);
        var movieList = item['cast'] as List;
        if (movieList.isNotEmpty) {
          for (var i in movieList) {
            if (i['backdrop_path'] != null &&
                i['poster_path'] != null &&
                i['genre_ids'] != null) {
              list.add(Movie.fromJson(i, MovieType.filmography));
            }
          }
        }
        movieList = item['crew'] as List;
        if (movieList.isNotEmpty) {
          for (var i in movieList) {
            if (i['backdrop_path'] != null &&
                i['poster_path'] != null &&
                i['genre_ids'] != null) {
              list.add(Movie.fromJson(i, MovieType.filmography));
            }
          }
        }
      }
    } catch (err) {
      debugPrint(err.toString());
    }

    return list.uniqueList(MovieType.filmography);
  }

  static Future<MovieWatchProvider?> getWatchProviders(
    int id,
    String regionCode, {
    String show = 'movie',
  }) async {
    final mediaType = show == 'tv' ? 'tv' : 'movie';
    final effectiveRegion =
        regionCode.trim().isNotEmpty ? regionCode.trim() : 'IN';
    final url = "$kBaseUrl$mediaType/$id/watch/providers?api_key=$apiKey";
    try {
      final jsonResponse = await _tmdbGet(url);

      if (jsonResponse != null && jsonResponse.statusCode == 200) {
        final item = json.decode(jsonResponse.body) as Map<String, dynamic>;
        final results = item['results'];
        if (results is Map && results[effectiveRegion] is Map) {
          final response =
              Map<String, dynamic>.from(results[effectiveRegion] as Map);
          final provider = MovieWatchProvider.fromJson(response);
          return provider.hasAnyProviders ? provider : null;
        }
      }
    } catch (err) {
      logger.e(err);
    }

    return null;
  }

  static Future<String> getMoviesUrl() async {
    try {
      var docSnapshot = await FirebaseFirestore.instance
          .collection('config')
          .doc('7RMyLoxMx70bFi0SoBqo')
          .get()
          .timeout(_configTimeout);
      final url = docSnapshot.data()?['moviesUrl'];
      if (url is String && url.trim().isNotEmpty) {
        return url.trim();
      }
    } catch (err) {
      debugPrint('getMoviesUrl failed, using default: $err');
    }
    return kDefaultMoviesUrl;
  }
}
