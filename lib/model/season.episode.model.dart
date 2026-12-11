import 'package:moviezapp/repo/movie/end.points.dart';

class TvSeasonSummary {
  final int id;
  final int seasonNumber;
  final String name;
  final int episodeCount;
  final String airDate;
  final String posterPath;
  final String overview;
  final double voteAverage;

  const TvSeasonSummary({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.episodeCount,
    required this.airDate,
    required this.posterPath,
    required this.overview,
    required this.voteAverage,
  });

  factory TvSeasonSummary.fromJson(Map<String, dynamic> json) {
    final rawPoster = (json['poster_path'] ?? '').toString();
    final rawVote = json['vote_average'];
    return TvSeasonSummary(
      id: (json['id'] is num) ? (json['id'] as num).toInt() : 0,
      seasonNumber: (json['season_number'] is num)
          ? (json['season_number'] as num).toInt()
          : 0,
      name: (json['name'] ?? 'Season').toString(),
      episodeCount: (json['episode_count'] is num)
          ? (json['episode_count'] as num).toInt()
          : 0,
      airDate: (json['air_date'] ?? '').toString(),
      posterPath: rawPoster.isNotEmpty
          ? (rawPoster.startsWith('http')
              ? rawPoster
              : '$kImageBaseUrl$rawPoster')
          : '',
      overview: (json['overview'] ?? '').toString(),
      voteAverage: rawVote is num ? rawVote.toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'season_number': seasonNumber,
        'name': name,
        'episode_count': episodeCount,
        'air_date': airDate,
        'poster_path': posterPath,
        'overview': overview,
        'vote_average': voteAverage,
      };
}

class TvEpisodeModel {
  final int id;
  final int episodeNumber;
  final int seasonNumber;
  final String name;
  final String overview;
  final String airDate;
  final String stillPath;
  final double voteAverage;
  final int runtime;

  const TvEpisodeModel({
    required this.id,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    required this.airDate,
    required this.stillPath,
    required this.voteAverage,
    required this.runtime,
  });

  factory TvEpisodeModel.fromJson(Map<String, dynamic> json) {
    final rawStill = (json['still_path'] ?? '').toString();
    final rawVote = json['vote_average'];
    return TvEpisodeModel(
      id: (json['id'] is num) ? (json['id'] as num).toInt() : 0,
      episodeNumber: (json['episode_number'] is num)
          ? (json['episode_number'] as num).toInt()
          : 0,
      seasonNumber: (json['season_number'] is num)
          ? (json['season_number'] as num).toInt()
          : 0,
      name: (json['name'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      airDate: (json['air_date'] ?? '').toString(),
      stillPath: rawStill.isNotEmpty ? '$kImageBaseUrl$rawStill' : '',
      voteAverage: rawVote is num ? rawVote.toDouble() : 0.0,
      runtime: (json['runtime'] is num) ? (json['runtime'] as num).toInt() : 0,
    );
  }
}

class TvSeasonDetails {
  final int id;
  final int seasonNumber;
  final String name;
  final String overview;
  final String airDate;
  final String posterPath;
  final List<TvEpisodeModel> episodes;

  const TvSeasonDetails({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    required this.airDate,
    required this.posterPath,
    required this.episodes,
  });

  factory TvSeasonDetails.fromJson(Map<String, dynamic> json) {
    final rawPoster = (json['poster_path'] ?? '').toString();
    final episodes = <TvEpisodeModel>[];
    final rawEpisodes = json['episodes'];
    if (rawEpisodes is List) {
      for (final item in rawEpisodes) {
        if (item is Map) {
          episodes.add(
            TvEpisodeModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return TvSeasonDetails(
      id: (json['id'] is num) ? (json['id'] as num).toInt() : 0,
      seasonNumber: (json['season_number'] is num)
          ? (json['season_number'] as num).toInt()
          : 1,
      name: (json['name'] ?? 'Season').toString(),
      overview: (json['overview'] ?? '').toString(),
      airDate: (json['air_date'] ?? '').toString(),
      posterPath: rawPoster.isNotEmpty ? '$kImageBaseUrl$rawPoster' : '',
      episodes: episodes,
    );
  }
}
