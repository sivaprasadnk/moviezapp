import 'package:flutter_test/flutter_test.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/repo/movie/end.points.dart';
import 'package:moviezapp/repo/movie/movie.repo.dart';

void main() {
  test('getMovieResultsList with kDefaultMoviesUrl returns trending movies',
      () async {
    final movies = await MovieRepo.getMovieResultsList(
      kDefaultMoviesUrl,
      MovieType.trending,
      region: 'IN',
    );
    expect(movies, isNotEmpty);
  });

  test('getMovieResultsList falls back to TMDB when Cloud Function URL fails',
      () async {
    final movies = await MovieRepo.getMovieResultsList(
      'https://invalid.local/fail',
      MovieType.trending,
      region: 'IN',
    );
    expect(movies, isNotEmpty);
  });

  test('getGenreList returns movie genres via Cloud Function HTTP GET',
      () async {
    final genres = await MovieRepo.getGenreList('movie');
    expect(genres, isNotEmpty);
  });

  test('getGenreListFromTmdb returns movie genres', () async {
    final genres = await MovieRepo.getGenreListFromTmdb('movie');
    expect(genres, isNotEmpty);
  });

  test('getMovieDetails returns valid movie details', () async {
    final movies = await MovieRepo.getMovieResultsList(
      kDefaultMoviesUrl,
      MovieType.trending,
      region: 'IN',
    );
    expect(movies, isNotEmpty);
    final details = await MovieRepo.getMovieDetails(movies.first.id);
    expect(details, isNotNull);
    expect(details!.id, equals(movies.first.id));
  });
}
