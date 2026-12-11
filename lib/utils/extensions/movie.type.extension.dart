import 'package:moviezapp/model/movie.dart';

extension MovieTyeExt on MovieType {
  String get functionName {
    switch (this) {
      case MovieType.trending:
      case MovieType.nowPlaying:
      case MovieType.topRated:
      case MovieType.upcoming:
      case MovieType.similar:
      case MovieType.search:
      case MovieType.bookmarks:
      case MovieType.filmography:
      case MovieType.discover:
        return 'trendingMovies';
    }
  }

  String get typeValue {
    switch (this) {
      case MovieType.trending:
        return 'trending';
      case MovieType.nowPlaying:
        return 'now_playing';
      case MovieType.topRated:
        return 'top_rated';
      case MovieType.upcoming:
        return 'upcoming';
      case MovieType.similar:
        return 'similar';
      case MovieType.search:
        return 'search';
      case MovieType.bookmarks:
        return 'bookmarks';
      case MovieType.filmography:
        return 'filmography';
      case MovieType.discover:
        return 'discover';
    }
  }
}
