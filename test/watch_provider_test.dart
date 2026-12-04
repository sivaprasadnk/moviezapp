import 'package:flutter_test/flutter_test.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/repo/movie/movie.repo.dart';

void main() {
  group('MovieWatchProvider.fromJson', () {
    test('parses Stream, Free/Ads, Rent, and Buy categories sorted by priority',
        () {
      final parsed = MovieWatchProvider.fromJson({
        'link': 'https://www.themoviedb.org/movie/550/watch?locale=IN',
        'flatrate': [
          {
            'logo_path': '/netflix.jpg',
            'provider_id': 8,
            'provider_name': 'Netflix',
            'display_priority': 1,
          },
          {
            'logo_path': '/prime.jpg',
            'provider_id': 119,
            'provider_name': 'Amazon Prime Video',
            'display_priority': 0,
          },
        ],
        'free': [
          {
            'logo_path': '/plex.jpg',
            'provider_id': 538,
            'provider_name': 'Plex',
            'display_priority': 10,
          },
        ],
        'ads': [
          {
            'logo_path': '/plex.jpg',
            'provider_id': 538,
            'provider_name': 'Plex',
            'display_priority': 10,
          },
          {
            'logo_path': '/mx.jpg',
            'provider_id': 515,
            'provider_name': 'MX Player',
            'display_priority': 5,
          },
        ],
        'rent': [
          {
            'logo_path': '/apple.jpg',
            'provider_id': 2,
            'provider_name': 'Apple TV',
            'display_priority': 2,
          },
        ],
        'buy': [
          {
            'logo_path': '/google.jpg',
            'provider_id': 3,
            'provider_name': 'Google Play Movies',
            'display_priority': 3,
          },
        ],
      });

      expect(parsed.hasAnyProviders, isTrue);
      expect(
        parsed.flatRate.map((p) => p.providerName).toList(),
        equals(['Amazon Prime Video', 'Netflix']),
      );

      final categories = parsed.categories;
      expect(
        categories.map((c) => c.label).toList(),
        equals(['Stream', 'Free', 'Rent', 'Buy']),
      );
      // Plex appears in both free and ads and should be deduplicated in Free.
      final freeNames =
          categories[1].providers.map((p) => p.providerName).toList();
      expect(freeNames, equals(['MX Player', 'Plex']));
    });

    test('reports hasAnyProviders false when all buckets are empty', () {
      final parsed = MovieWatchProvider.fromJson({
        'link': 'https://www.themoviedb.org/movie/1/watch',
      });
      expect(parsed.hasAnyProviders, isFalse);
      expect(parsed.categories, isEmpty);
    });
  });

  group('MovieRepo.getWatchProviders', () {
    test('fetches OTT watch providers for a movie in IN', () async {
      final result =
          await MovieRepo.getWatchProviders(550, 'IN', show: 'movie');
      expect(result, isNotNull);
      expect(result!.hasAnyProviders, isTrue);
      expect(result.categories, isNotEmpty);
    });

    test('fetches OTT watch providers for a TV series in IN', () async {
      final result = await MovieRepo.getWatchProviders(1399, 'IN', show: 'tv');
      expect(result, isNotNull);
      expect(result!.hasAnyProviders, isTrue);
      expect(result.categories, isNotEmpty);
    });
  });
}
