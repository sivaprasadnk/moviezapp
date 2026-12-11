import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:moviezapp/model/actor.details.model.dart';
import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/model/credits.model.dart';
import 'package:moviezapp/model/crew.model.dart';
import 'package:moviezapp/model/discover.filter.model.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/images.model.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/related.video.model.dart';
import 'package:moviezapp/model/review.model.dart';
import 'package:moviezapp/model/season.episode.model.dart';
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
        if (data['poster_path'] != null) {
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
      case MovieType.discover:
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
    final effectiveUrl =
        url.trim().isNotEmpty ? url.trim() : kDefaultMoviesUrl;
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

  static Future<MovieDetails?> getMovieDetails(int id,
      {String regionCode = 'IN'}) async {
    MovieDetails? movie;
    try {
      var url =
          "${kBaseUrl}movie/$id?api_key=$apiKey&append_to_response=release_dates";
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        movie = MovieDetails.fromJson(item);
        movie.certification = _extractMovieCertification(
          item['release_dates'],
          regionCode,
        );
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return movie;
  }

  static String _extractMovieCertification(
      dynamic releaseDatesPayload, String regionCode) {
    if (releaseDatesPayload is! Map) return '';
    final results = releaseDatesPayload['results'];
    if (results is! List) return '';

    String findForRegion(String code) {
      for (final entry in results) {
        if (entry is Map &&
            (entry['iso_3166_1'] ?? '').toString().toUpperCase() ==
                code.toUpperCase()) {
          final dates = entry['release_dates'];
          if (dates is List) {
            for (final d in dates) {
              if (d is Map) {
                final cert = (d['certification'] ?? '').toString().trim();
                if (cert.isNotEmpty) return cert;
              }
            }
          }
        }
      }
      return '';
    }

    final regional = findForRegion(regionCode);
    if (regional.isNotEmpty) return regional;
    final us = findForRegion('US');
    if (us.isNotEmpty) return us;
    return findForRegion('IN');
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
            if (i is Map && i['poster_path'] != null) {
              list.add(TvShow.fromJson(Map<String, dynamic>.from(i), type));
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

  static Future<TvShowDetails?> getTvShowDetails(int id,
      {String regionCode = 'IN'}) async {
    TvShowDetails? show;
    try {
      var url =
          "${kBaseUrl}tv/$id?api_key=$apiKey&append_to_response=content_ratings";
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        show = TvShowDetails.fromJson(item);
        show.certification = _extractTvCertification(
          item['content_ratings'],
          regionCode,
        );
      }
    } catch (err) {
      debugPrint(err.toString());
    }
    return show;
  }

  static String _extractTvCertification(
      dynamic ratingsPayload, String regionCode) {
    if (ratingsPayload is! Map) return '';
    final results = ratingsPayload['results'];
    if (results is! List) return '';

    String findForRegion(String code) {
      for (final entry in results) {
        if (entry is Map &&
            (entry['iso_3166_1'] ?? '').toString().toUpperCase() ==
                code.toUpperCase()) {
          final rating = (entry['rating'] ?? '').toString().trim();
          if (rating.isNotEmpty) return rating;
        }
      }
      return '';
    }

    final regional = findForRegion(regionCode);
    if (regional.isNotEmpty) return regional;
    return findForRegion('US');
  }

  static Future<TvSeasonDetails?> getTvSeasonDetails(
      int tvId, int seasonNumber) async {
    final url = "${kBaseUrl}tv/$tvId/season/$seasonNumber?api_key=$apiKey";
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return TvSeasonDetails.fromJson(item);
      }
    } catch (err) {
      debugPrint('getTvSeasonDetails failed: $err');
    }
    return null;
  }

  static Future<MediaImagesModel> getMediaImages(int id, String show) async {
    final mediaType = show == 'tv' ? 'tv' : 'movie';
    final url =
        "$kBaseUrl$mediaType/$id/images?api_key=$apiKey&include_image_language=en,null";
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return MediaImagesModel.fromJson(item);
      }
    } catch (err) {
      debugPrint('getMediaImages failed: $err');
    }
    return const MediaImagesModel();
  }

  static Future<List<ReviewModel>> getReviews(int id, String show) async {
    final mediaType = show == 'tv' ? 'tv' : 'movie';
    final url = "$kBaseUrl$mediaType/$id/reviews?api_key=$apiKey";
    final reviews = <ReviewModel>[];
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        final rawList = item['results'];
        if (rawList is List) {
          for (final r in rawList) {
            if (r is Map) {
              final model =
                  ReviewModel.fromJson(Map<String, dynamic>.from(r));
              if (model.content.isNotEmpty) {
                reviews.add(model);
              }
            }
          }
        }
      }
    } catch (err) {
      debugPrint('getReviews failed: $err');
    }
    return reviews;
  }

  static Future<MovieCollectionDetails?> getCollectionDetails(
      int collectionId) async {
    final url = "${kBaseUrl}collection/$collectionId?api_key=$apiKey";
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return MovieCollectionDetails.fromJson(item);
      }
    } catch (err) {
      debugPrint('getCollectionDetails failed: $err');
    }
    return null;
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
    if (query.trim().isEmpty) return <TvShow>[];
    var url =
        "${kBaseUrl}search/tv?api_key=$apiKey&query=${Uri.encodeQueryComponent(query.trim())}";
    return await getTvShowsResultsList(url, TvShowType.search);
  }

  static Future<List<Actor>> searchActors(String query) async {
    if (query.trim().isEmpty) return <Actor>[];
    final url =
        "${kBaseUrl}search/person?api_key=$apiKey&query=${Uri.encodeQueryComponent(query.trim())}";
    final actors = <Actor>[];
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        final rawResults = item['results'];
        if (rawResults is List) {
          for (final entry in rawResults) {
            if (entry is Map) {
              final map = Map<String, dynamic>.from(entry);
              map['character'] = (map['known_for_department'] ?? '').toString();
              actors.add(Actor.fromJson(map));
            }
          }
        }
      }
    } catch (err) {
      debugPrint('searchActors failed: $err');
    }
    return actors;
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
            if (i['poster_path'] != null) {
              list.add(Movie.fromJson(i, MovieType.filmography));
            }
          }
        }
        movieList = item['crew'] as List;
        if (movieList.isNotEmpty) {
          for (var i in movieList) {
            if (i['poster_path'] != null) {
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

  static Future<List<TvShow>> getActorTvShows(int id) async {
    final url = '${kBaseUrl}person/$id/tv_credits?api_key=$apiKey';
    final List<TvShow> list = [];
    try {
      final response = await _tmdbGet(url);
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        for (final section in ['cast', 'crew']) {
          final raw = item[section];
          if (raw is List) {
            for (final entry in raw) {
              if (entry is Map && entry['poster_path'] != null) {
                list.add(
                  TvShow.fromJson(
                    Map<String, dynamic>.from(entry),
                    TvShowType.filmography,
                  ),
                );
              }
            }
          }
        }
      }
    } catch (err) {
      debugPrint('getActorTvShows failed: $err');
    }
    return list.toSet().toList();
  }

  static Future<List<Movie>> discoverMovies(
    DiscoverFilter filter,
    String regionCode, {
    int page = 1,
  }) async {
    final effectiveRegion =
        regionCode.trim().isNotEmpty ? regionCode.trim() : 'IN';
    final params = <String, String>{
      'api_key': apiKey,
      'include_adult': 'false',
      'include_video': 'false',
      'page': page.toString(),
      'sort_by': filter.sortBy,
      'watch_region': effectiveRegion,
    };

    if (filter.watchProviderIds != null &&
        filter.watchProviderIds!.isNotEmpty) {
      params['with_watch_providers'] = filter.watchProviderIds!;
      params['with_watch_monetization_types'] = 'flatrate|free|ads|rent|buy';
    }
    if (filter.originalLanguage != null &&
        filter.originalLanguage!.isNotEmpty) {
      params['with_original_language'] = filter.originalLanguage!;
    }
    if (filter.releaseYear != null) {
      params['primary_release_year'] = filter.releaseYear.toString();
    }
    if (filter.minRating > 0) {
      params['vote_average.gte'] = filter.minRating.toStringAsFixed(1);
      params['vote_count.gte'] = '30';
    } else if (filter.sortBy == 'vote_average.desc') {
      params['vote_count.gte'] = '150';
    }
    if (filter.genreId != null && filter.genreId != 0) {
      params['with_genres'] = filter.genreId.toString();
    }

    final uri = Uri.parse('${kBaseUrl}discover/movie')
        .replace(queryParameters: params);
    try {
      final response = await _tmdbGet(uri.toString());
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        return _parseMovieList(item['results'], MovieType.discover);
      }
    } catch (err) {
      debugPrint('discoverMovies failed: $err');
    }
    return <Movie>[];
  }

  static Future<List<TvShow>> discoverTvShows(
    DiscoverFilter filter,
    String regionCode, {
    int page = 1,
  }) async {
    final effectiveRegion =
        regionCode.trim().isNotEmpty ? regionCode.trim() : 'IN';
    String tvSort = filter.sortBy;
    if (tvSort == 'primary_release_date.desc') {
      tvSort = 'first_air_date.desc';
    } else if (tvSort == 'revenue.desc') {
      tvSort = 'popularity.desc';
    }

    final params = <String, String>{
      'api_key': apiKey,
      'include_adult': 'false',
      'page': page.toString(),
      'sort_by': tvSort,
      'watch_region': effectiveRegion,
    };

    if (filter.watchProviderIds != null &&
        filter.watchProviderIds!.isNotEmpty) {
      params['with_watch_providers'] = filter.watchProviderIds!;
      params['with_watch_monetization_types'] = 'flatrate|free|ads|rent|buy';
    }
    if (filter.originalLanguage != null &&
        filter.originalLanguage!.isNotEmpty) {
      params['with_original_language'] = filter.originalLanguage!;
    }
    if (filter.releaseYear != null) {
      params['first_air_date_year'] = filter.releaseYear.toString();
    }
    if (filter.minRating > 0) {
      params['vote_average.gte'] = filter.minRating.toStringAsFixed(1);
      params['vote_count.gte'] = '20';
    } else if (tvSort == 'vote_average.desc') {
      params['vote_count.gte'] = '100';
    }
    if (filter.genreId != null && filter.genreId != 0) {
      params['with_genres'] = filter.genreId.toString();
    }

    final uri =
        Uri.parse('${kBaseUrl}discover/tv').replace(queryParameters: params);
    try {
      final response = await _tmdbGet(uri.toString());
      if (response != null && response.statusCode == 200) {
        final item = json.decode(response.body) as Map<String, dynamic>;
        final raw = item['results'];
        final list = <TvShow>[];
        if (raw is List) {
          for (final entry in raw) {
            if (entry is Map && entry['poster_path'] != null) {
              list.add(
                TvShow.fromJson(
                  Map<String, dynamic>.from(entry),
                  TvShowType.discover,
                ),
              );
            }
          }
        }
        return list.toSet().toList();
      }
    } catch (err) {
      debugPrint('discoverTvShows failed: $err');
    }
    return <TvShow>[];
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
