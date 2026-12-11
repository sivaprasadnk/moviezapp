import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/repo/movie/end.points.dart';

class CollectionSummary {
  final int id;
  final String name;
  final String posterPath;
  final String backdropPath;

  const CollectionSummary({
    required this.id,
    required this.name,
    required this.posterPath,
    required this.backdropPath,
  });

  factory CollectionSummary.fromJson(Map<String, dynamic> json) {
    final rawPoster = (json['poster_path'] ?? '').toString();
    final rawBackdrop = (json['backdrop_path'] ?? '').toString();
    return CollectionSummary(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      posterPath: rawPoster.isNotEmpty
          ? (rawPoster.startsWith('http')
              ? rawPoster
              : '$kImageBaseUrl$rawPoster')
          : '',
      backdropPath: rawBackdrop.isNotEmpty
          ? (rawBackdrop.startsWith('http')
              ? rawBackdrop
              : '$kOriginalImageBaseUrl$rawBackdrop')
          : '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
      };
}

class MovieCollectionDetails {
  final int id;
  final String name;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final List<Movie> parts;

  const MovieCollectionDetails({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.parts,
  });

  factory MovieCollectionDetails.fromJson(Map<String, dynamic> json) {
    final rawPoster = (json['poster_path'] ?? '').toString();
    final rawBackdrop = (json['backdrop_path'] ?? '').toString();
    final partsList = <Movie>[];
    final rawParts = json['parts'];
    if (rawParts is List) {
      for (final item in rawParts) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          if (map['poster_path'] != null) {
            partsList.add(Movie.fromJson(map, MovieType.similar));
          }
        }
      }
    }
    partsList.sort((a, b) {
      if (a.releaseDate.isEmpty && b.releaseDate.isEmpty) return 0;
      if (a.releaseDate.isEmpty) return 1;
      if (b.releaseDate.isEmpty) return -1;
      return a.releaseDate.compareTo(b.releaseDate);
    });

    return MovieCollectionDetails(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: rawPoster.isNotEmpty ? '$kImageBaseUrl$rawPoster' : '',
      backdropPath:
          rawBackdrop.isNotEmpty ? '$kOriginalImageBaseUrl$rawBackdrop' : '',
      parts: partsList,
    );
  }
}
