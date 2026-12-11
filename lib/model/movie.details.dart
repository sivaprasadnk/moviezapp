import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:moviezapp/model/actors.model.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/repo/movie/end.points.dart';

class MovieDetails {
  String title;
  int id;
  String backdropPath;
  String posterPath;
  List<Genre> genreList;
  double voteAverage;
  int voteCount;
  int runtime;
  String releaseDate;
  String overview;
  String language;
  String homepage;
  String tagline;
  String status;
  String originalLanguage;
  int budget;
  int revenue;
  String certification;
  CollectionSummary? belongsToCollection;
  List<Actor>? actorsList;

  MovieDetails({
    required this.title,
    required this.id,
    required this.backdropPath,
    required this.posterPath,
    required this.genreList,
    required this.voteAverage,
    required this.voteCount,
    required this.runtime,
    required this.releaseDate,
    required this.overview,
    required this.language,
    required this.homepage,
    this.tagline = '',
    this.status = '',
    this.originalLanguage = '',
    this.budget = 0,
    this.revenue = 0,
    this.certification = '',
    this.belongsToCollection,
    this.actorsList,
  });

  static String _normalizeImage(dynamic raw, {bool original = false}) {
    final value = (raw ?? '').toString();
    if (value.isEmpty) return '';
    if (value.startsWith('http')) return value;
    return (original ? kOriginalImageBaseUrl : kImageBaseUrl) + value;
  }

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    String language = '';
    final languageList = json['spoken_languages'];
    if (languageList is List && languageList.isNotEmpty) {
      final first = languageList.first;
      if (first is Map) {
        language = (first['english_name'] ?? '').toString();
      }
    } else if (json['spoken_language'] != null) {
      language = json['spoken_language'].toString();
    }

    CollectionSummary? collection;
    if (json['belongs_to_collection'] is Map) {
      collection = CollectionSummary.fromJson(
        Map<String, dynamic>.from(json['belongs_to_collection'] as Map),
      );
    }

    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? rawGenres
            .whereType<Map>()
            .map((e) => Genre.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <Genre>[];

    final rawVote = json['vote_average'];
    return MovieDetails(
      id: (json['id'] as num).toInt(),
      backdropPath: _normalizeImage(json['backdrop_path'], original: true),
      posterPath: _normalizeImage(json['poster_path']),
      genreList: genres,
      title: (json['title'] ?? '').toString(),
      voteAverage: rawVote is num ? rawVote.toDouble() : 0.0,
      voteCount:
          (json['vote_count'] is num) ? (json['vote_count'] as num).toInt() : 0,
      runtime: (json['runtime'] is num) ? (json['runtime'] as num).toInt() : 0,
      releaseDate: (json['release_date'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      language: language,
      homepage: (json['homepage'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      originalLanguage: (json['original_language'] ?? '').toString(),
      budget: (json['budget'] is num) ? (json['budget'] as num).toInt() : 0,
      revenue: (json['revenue'] is num) ? (json['revenue'] as num).toInt() : 0,
      certification: (json['certification'] ?? '').toString(),
      belongsToCollection: collection,
    );
  }

  factory MovieDetails.fromMap(Map<String, dynamic> map) {
    return MovieDetails.fromJson(map);
  }

  factory MovieDetails.fromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> json) {
    return MovieDetails.fromJson(json.data());
  }

  factory MovieDetails.fromBookmarkDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> json) {
    return MovieDetails.fromJson(json.data());
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'genres': genreList.map((e) => e.toJson()).toList(),
      'backdrop_path': backdropPath,
      'poster_path': posterPath,
      'title': title,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'runtime': runtime,
      'overview': overview,
      'release_date': releaseDate,
      'homepage': homepage,
      'spoken_language': language,
      'tagline': tagline,
      'status': status,
      'original_language': originalLanguage,
      'budget': budget,
      'revenue': revenue,
      'certification': certification,
      if (belongsToCollection != null)
        'belongs_to_collection': belongsToCollection!.toMap(),
    };
  }
}

extension MOvieDetailsExt on MovieDetails {
  Movie get convertedDetails => Movie(
        backdropPath: backdropPath,
        genreIdList: genreList.map((g) => g.id).toList(),
        id: id,
        movieType: MovieType.bookmarks,
        posterPath: posterPath,
        releaseDate: releaseDate,
        title: title,
        voteAverage: voteAverage,
        character: "",
      );
}
