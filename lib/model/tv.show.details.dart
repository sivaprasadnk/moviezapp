import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/season.episode.model.dart';
import 'package:moviezapp/model/tv.shows.dart';
import 'package:moviezapp/repo/movie/end.points.dart';

class TvShowDetails {
  String name;
  int id;
  String backdropPath;
  String posterPath;
  List<Genre> genreList;
  double voteAverage;
  int voteCount;
  String releaseDate;
  String overview;
  List networks;
  String networkPath;
  String tagline;
  String status;
  String homepage;
  String language;
  String certification;
  int numberOfSeasons;
  int numberOfEpisodes;
  List<TvSeasonSummary> seasons;

  TvShowDetails({
    required this.name,
    required this.id,
    required this.backdropPath,
    required this.posterPath,
    required this.genreList,
    required this.voteAverage,
    required this.voteCount,
    required this.releaseDate,
    required this.overview,
    required this.networkPath,
    required this.networks,
    this.tagline = '',
    this.status = '',
    this.homepage = '',
    this.language = '',
    this.certification = '',
    this.numberOfSeasons = 0,
    this.numberOfEpisodes = 0,
    this.seasons = const [],
  });

  static String _normalizeImage(dynamic raw, {bool original = false}) {
    final value = (raw ?? '').toString();
    if (value.isEmpty) return '';
    if (value.startsWith('http')) return value;
    return (original ? kOriginalImageBaseUrl : kImageBaseUrl) + value;
  }

  factory TvShowDetails.fromJson(Map<String, dynamic> json) {
    final rawNetworks = json['networks'];
    final networksList = rawNetworks is List ? rawNetworks : <dynamic>[];
    String networkPath = (json['networkPath'] ?? '').toString();
    if (networkPath.isEmpty && networksList.isNotEmpty) {
      final firstNet = networksList.first;
      if (firstNet is Map && firstNet['logo_path'] != null) {
        networkPath = _normalizeImage(firstNet['logo_path']);
      }
    }

    String language = '';
    final spoken = json['spoken_languages'];
    if (spoken is List && spoken.isNotEmpty && spoken.first is Map) {
      language = ((spoken.first as Map)['english_name'] ?? '').toString();
    } else if (json['spoken_language'] != null) {
      language = json['spoken_language'].toString();
    }

    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? rawGenres
            .whereType<Map>()
            .map((e) => Genre.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <Genre>[];

    final rawSeasons = json['seasons'];
    final seasons = rawSeasons is List
        ? rawSeasons
            .whereType<Map>()
            .map((e) => TvSeasonSummary.fromJson(Map<String, dynamic>.from(e)))
            .where((s) => s.episodeCount > 0)
            .toList()
        : <TvSeasonSummary>[];

    final rawVote = json['vote_average'];
    return TvShowDetails(
      id: (json['id'] as num).toInt(),
      backdropPath: _normalizeImage(json['backdrop_path'], original: true),
      posterPath: _normalizeImage(json['poster_path']),
      genreList: genres,
      name: (json['name'] ?? json['title'] ?? '').toString(),
      voteAverage: rawVote is num ? rawVote.toDouble() : 0.0,
      voteCount:
          (json['vote_count'] is num) ? (json['vote_count'] as num).toInt() : 0,
      releaseDate: (json['first_air_date'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      networks: networksList,
      networkPath: networkPath,
      tagline: (json['tagline'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      homepage: (json['homepage'] ?? '').toString(),
      language: language,
      certification: (json['certification'] ?? '').toString(),
      numberOfSeasons: (json['number_of_seasons'] is num)
          ? (json['number_of_seasons'] as num).toInt()
          : seasons.length,
      numberOfEpisodes: (json['number_of_episodes'] is num)
          ? (json['number_of_episodes'] as num).toInt()
          : 0,
      seasons: seasons,
    );
  }

  factory TvShowDetails.fromMap(Map<String, dynamic> map) {
    return TvShowDetails.fromJson(map);
  }

  factory TvShowDetails.fromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> json) {
    return TvShowDetails.fromJson(json.data());
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'genres': genreList.map((e) => e.toJson()).toList(),
      'backdrop_path': backdropPath,
      'poster_path': posterPath,
      'name': name,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'overview': overview,
      'first_air_date': releaseDate,
      'networks': networks,
      'networkPath': networkPath,
      'tagline': tagline,
      'status': status,
      'homepage': homepage,
      'spoken_language': language,
      'certification': certification,
      'number_of_seasons': numberOfSeasons,
      'number_of_episodes': numberOfEpisodes,
      'seasons': seasons.map((s) => s.toMap()).toList(),
    };
  }
}

extension TvShowDetailsExt on TvShowDetails {
  TvShow get convertedDetails => TvShow(
        id: id,
        name: name,
        backdropPath: backdropPath,
        posterPath: posterPath,
        genreIdList: genreList.map((g) => g.id).toList(),
        voteAverage: voteAverage,
        tvShowType: TvShowType.bookmarks,
        releaseDate: releaseDate,
      );
}
