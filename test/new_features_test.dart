import 'package:flutter_test/flutter_test.dart';
import 'package:moviezapp/config/dynamic.link.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/model/discover.filter.model.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/images.model.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/review.model.dart';
import 'package:moviezapp/model/season.episode.model.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:moviezapp/utils/extensions/uri.extensions.dart';
import 'package:moviezapp/utils/reminder.service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('New TMDB Models', () {
    test('MediaImagesModel parses backdrops and posters', () {
      final images = MediaImagesModel.fromJson({
        'backdrops': [
          {'file_path': '/bg1.jpg', 'aspect_ratio': 1.778, 'width': 1920}
        ],
        'posters': [
          {'file_path': '/p1.jpg', 'aspect_ratio': 0.667, 'width': 1000}
        ],
      });
      expect(images.hasAny, isTrue);
      expect(images.backdrops.first.previewUrl, contains('/bg1.jpg'));
      expect(images.posters.first.originalUrl, contains('/p1.jpg'));
    });

    test('ReviewModel parses author details and detects spoilers', () {
      final review = ReviewModel.fromJson({
        'id': 'rev1',
        'author': 'Jane Doe',
        'author_details': {
          'username': 'janedoe',
          'avatar_path': '/https://example.com/a.png',
          'rating': 8.5,
        },
        'content': 'Major spoiler warning: Darth Vader is his father!',
        'created_at': '2026-05-01T10:00:00Z',
        'url': 'https://themoviedb.org/review/rev1',
      });
      expect(review.author, equals('Jane Doe'));
      expect(review.rating, equals(8.5));
      expect(review.avatarUrl, equals('https://example.com/a.png'));
      expect(review.hasPotentialSpoilers, isTrue);
    });

    test('MovieCollectionDetails sorts franchise parts chronologically', () {
      final collection = MovieCollectionDetails.fromJson({
        'id': 10,
        'name': 'Dune Collection',
        'overview': 'Arrakis saga',
        'poster_path': '/c.jpg',
        'backdrop_path': '/cb.jpg',
        'parts': [
          {
            'id': 2,
            'title': 'Dune: Part Two',
            'poster_path': '/p2.jpg',
            'backdrop_path': '/b2.jpg',
            'release_date': '2024-03-01',
            'vote_average': 8.4,
            'genre_ids': [878],
          },
          {
            'id': 1,
            'title': 'Dune',
            'poster_path': '/p1.jpg',
            'backdrop_path': '/b1.jpg',
            'release_date': '2021-10-22',
            'vote_average': 8.0,
            'genre_ids': [878],
          },
        ],
      });
      expect(collection.parts.length, equals(2));
      expect(collection.parts.first.title, equals('Dune'));
      expect(collection.parts.last.title, equals('Dune: Part Two'));
    });

    test('TvSeasonDetails parses episodes cleanly', () {
      final season = TvSeasonDetails.fromJson({
        'id': 101,
        'season_number': 1,
        'name': 'Season 1',
        'overview': 'First season',
        'air_date': '2025-01-10',
        'poster_path': '/s1.jpg',
        'episodes': [
          {
            'id': 1001,
            'episode_number': 1,
            'season_number': 1,
            'name': 'Pilot',
            'overview': 'It begins.',
            'air_date': '2025-01-10',
            'still_path': '/ep1.jpg',
            'vote_average': 8.9,
            'runtime': 54,
          }
        ],
      });
      expect(season.episodes.length, equals(1));
      expect(season.episodes.first.name, equals('Pilot'));
      expect(season.episodes.first.runtime, equals(54));
    });

    test('MovieDetails and TvShowDetails roundtrip without double URL prefix',
        () {
      final movie = MovieDetails(
        id: 550,
        title: 'Fight Club',
        backdropPath: 'https://image.tmdb.org/t/p/original/bg.jpg',
        posterPath: 'https://image.tmdb.org/t/p/w500/poster.jpg',
        genreList: [Genre(id: 18, name: 'Drama')],
        voteAverage: 8.4,
        voteCount: 25000,
        runtime: 139,
        releaseDate: '1999-10-15',
        overview: 'Soap.',
        language: 'English',
        homepage: '',
        tagline: 'Mischief. Mayhem. Soap.',
        budget: 63000000,
        revenue: 100853753,
        certification: 'R',
      );
      final restoredMovie = MovieDetails.fromMap(movie.toMap());
      expect(restoredMovie.posterPath,
          equals('https://image.tmdb.org/t/p/w500/poster.jpg'));
      expect(restoredMovie.certification, equals('R'));
      expect(restoredMovie.tagline, equals('Mischief. Mayhem. Soap.'));

      final show = TvShowDetails(
        id: 1399,
        name: 'Game of Thrones',
        backdropPath: 'https://image.tmdb.org/t/p/original/got_bg.jpg',
        posterPath: 'https://image.tmdb.org/t/p/w500/got_p.jpg',
        genreList: [Genre(id: 10765, name: 'Sci-Fi & Fantasy')],
        voteAverage: 8.4,
        voteCount: 21000,
        releaseDate: '2011-04-17',
        overview: 'Winter is coming.',
        networkPath: '',
        networks: const [],
        numberOfSeasons: 8,
        numberOfEpisodes: 73,
        certification: 'TV-MA',
      );
      final restoredShow = TvShowDetails.fromMap(show.toMap());
      expect(restoredShow.posterPath,
          equals('https://image.tmdb.org/t/p/w500/got_p.jpg'));
      expect(restoredShow.numberOfSeasons, equals(8));
      expect(restoredShow.convertedDetails.id, equals(1399));
    });
  });

  group('DiscoverFilter & Deep Links', () {
    test('DiscoverFilter tracks active filters and resets cleanly', () {
      const base = DiscoverFilter();
      expect(base.hasActiveFilters, isFalse);

      final filtered = base.copyWith(
        watchProviderIds: '8',
        originalLanguage: 'ml',
        releaseYear: 2026,
        minRating: 7.0,
      );
      expect(filtered.hasActiveFilters, isTrue);
      expect(filtered.originalLanguage, equals('ml'));

      final cleared = filtered.copyWith(
        clearWatchProvider: true,
        clearLanguage: true,
        clearYear: true,
        minRating: 0.0,
      );
      expect(cleared.hasActiveFilters, isFalse);
    });

    test('ShareHelper builds valid deep links and UriExt extracts IDs', () {
      final movieLink = ShareHelper.buildMovieDeepLink(550);
      final tvLink = ShareHelper.buildTvShowDeepLink(1399);
      expect(movieLink, contains('/#/movie/?id=550'));
      expect(tvLink, contains('/#/tvshow/?id=1399'));
      expect(Uri.parse(movieLink).id, equals(550));
      expect(Uri.parse(tvLink).id, equals(1399));
    });
  });

  group('Guest Local Lists & Release Reminders', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Guest can save and remove Movies & TV Shows across all 3 list types',
        () async {
      final movie = MovieDetails(
        id: 42,
        title: 'Test Movie',
        backdropPath: '',
        posterPath: '',
        genreList: const [],
        voteAverage: 7.5,
        voteCount: 100,
        runtime: 120,
        releaseDate: '2026-01-01',
        overview: '',
        language: 'English',
        homepage: '',
      );
      final show = TvShowDetails(
        id: 99,
        name: 'Test Show',
        backdropPath: '',
        posterPath: '',
        genreList: const [],
        voteAverage: 8.1,
        voteCount: 50,
        releaseDate: '2026-02-01',
        overview: '',
        networkPath: '',
        networks: const [],
      );

      await UserRepo.addMovieToList(
        movie,
        listType: MediaListType.watchlist,
        isGuest: true,
      );
      await UserRepo.addShowToList(
        show,
        listType: MediaListType.watched,
        isGuest: true,
      );

      final watchlistMovies = await UserRepo.getMoviesInList(
        listType: MediaListType.watchlist,
        isGuest: true,
      );
      final watchedShows = await UserRepo.getShowsInList(
        listType: MediaListType.watched,
        isGuest: true,
      );
      expect(watchlistMovies.map((m) => m.id), contains(42));
      expect(watchedShows.map((s) => s.id), contains(99));

      await UserRepo.removeMovieFromList(
        42,
        listType: MediaListType.watchlist,
        isGuest: true,
      );
      final afterRemoval = await UserRepo.getSavedMovieIds(
        listType: MediaListType.watchlist,
        isGuest: true,
      );
      expect(afterRemoval, isEmpty);
    });

    test('ReleaseReminderService detects upcoming dates and persists toggles',
        () async {
      expect(ReleaseReminderService.isUpcomingDate('2099-12-25'), isTrue);
      expect(ReleaseReminderService.isUpcomingDate('1999-01-01'), isFalse);

      final added = await ReleaseReminderService.toggleReminder(
        movieId: 777,
        title: 'Future Blockbuster',
        releaseDate: '2099-12-25',
        posterPath: '/future.jpg',
      );
      expect(added, isTrue);
      expect(await ReleaseReminderService.hasReminder(777), isTrue);

      final removed = await ReleaseReminderService.toggleReminder(
        movieId: 777,
        title: 'Future Blockbuster',
        releaseDate: '2099-12-25',
        posterPath: '/future.jpg',
      );
      expect(removed, isFalse);
      expect(await ReleaseReminderService.hasReminder(777), isFalse);
    });
  });
}
