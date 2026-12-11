import 'package:moviezapp/repo/movie/end.points.dart';

enum TvShowType {
  trending,
  popular,
  airingToday,
  similar,
  topRated,
  search,
  bookmarks,
  filmography,
  discover,
}

class TvShow {
  String name;
  int id;
  String backdropPath;
  String posterPath;
  List<int> genreIdList;
  double voteAverage;
  TvShowType tvShowType;
  String releaseDate;

  TvShow({
    required this.name,
    required this.id,
    required this.backdropPath,
    required this.posterPath,
    required this.genreIdList,
    required this.voteAverage,
    required this.tvShowType,
    this.releaseDate = "",
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvShow &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;

  factory TvShow.fromJson(Map<String, dynamic> json, TvShowType type) {
    final rawVote = json['vote_average'];
    final double vote = rawVote is num ? rawVote.toDouble() : 0.0;

    final rawBackdrop = (json['backdrop_path'] ?? '').toString();
    final backdropImage = rawBackdrop.isNotEmpty
        ? (rawBackdrop.startsWith('http')
            ? rawBackdrop
            : '$kOriginalImageBaseUrl$rawBackdrop')
        : '';

    final rawPoster = (json['poster_path'] ?? '').toString();
    final posterImage = rawPoster.isNotEmpty
        ? (rawPoster.startsWith('http')
            ? rawPoster
            : '$kImageBaseUrl$rawPoster')
        : '';

    final rawGenres = json['genre_ids'];
    final genreIds = rawGenres is List
        ? rawGenres.whereType<num>().map((e) => e.toInt()).toList()
        : <int>[];

    return TvShow(
      id: (json['id'] as num).toInt(),
      backdropPath: backdropImage,
      posterPath: posterImage,
      genreIdList: genreIds,
      name: (json['name'] ?? json['original_name'] ?? '').toString(),
      voteAverage: vote,
      tvShowType: type,
      releaseDate: (json['first_air_date'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'backdrop_path': backdropPath,
      'poster_path': posterPath,
      'name': name,
      'vote_average': voteAverage,
      'tvshow_type': tvShowType.name,
      'first_air_date': releaseDate,
    };
  }
}

extension TvShowExtension on List<TvShow> {
  List<TvShow> homeScreenList(int limit) {
    List<TvShow> list = [];
    for (var show in this) {
      if (list.length < limit) {
        list.add(show);
      }
    }
    return list;
  }

  List<int> uniqueIdList() {
    List<int> idList = [];
    for (var i in this) {
      for (var id in i.genreIdList) {
        idList.add(id);
      }
    }
    return idList.toSet().toList();
  }

  List<TvShow> trendingShows([int limit = 0]) {
    List<TvShow> list = [];
    for (var show in this) {
      if (show.tvShowType == TvShowType.trending) {
        if (limit != 0) {
          if (list.length < limit) {
            list.add(show);
          }
        } else {
          list.add(show);
        }
      }
    }
    return list;
  }

  List<TvShow> airingTodayShows([int limit = 0]) {
    List<TvShow> list = [];
    for (var show in this) {
      if (show.tvShowType == TvShowType.airingToday) {
        if (limit != 0) {
          if (list.length < limit) {
            list.add(show);
          }
        } else {
          list.add(show);
        }
      }
    }
    return list;
  }

  List<TvShow> popularShows([int limit = 0]) {
    List<TvShow> list = [];
    for (var show in this) {
      if (show.tvShowType == TvShowType.popular) {
        if (limit != 0) {
          if (list.length < limit) {
            list.add(show);
          }
        } else {
          list.add(show);
        }
      }
    }
    return list;
  }

  List<TvShow> topRatedShows([int limit = 0]) {
    List<TvShow> list = [];
    for (var show in this) {
      if (show.tvShowType == TvShowType.topRated) {
        if (limit != 0) {
          if (list.length < limit) {
            list.add(show);
          }
        } else {
          list.add(show);
        }
      }
    }
    return list;
  }
}
