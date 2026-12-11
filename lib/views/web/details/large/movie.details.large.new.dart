import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/collection.section.dart';
import 'package:moviezapp/views/common/media.gallery.section.dart';
import 'package:moviezapp/views/common/reviews.section.dart';
import 'package:moviezapp/views/common/watch.providers.section.dart';
import 'package:moviezapp/views/web/details/large/widgets/credit.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/movie.header.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/similar.movie.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/story.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/video.details.dart';
import 'package:moviezapp/views/web/home/widgets/copyright.text.dart';

class MovieDetailsLargeNew extends StatelessWidget {
  const MovieDetailsLargeNew({
    super.key,
    required this.movieDetails,
  });
  final MovieCompleteDetailsModel movieDetails;

  @override
  Widget build(BuildContext context) {
    final movie = movieDetails.movie;
    return Column(
      children: [
        MovieHeaderDetails(
          movieDetails: movieDetails,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              BoxOfficeInfoStrip(
                certification: movie.certification,
                status: movie.status,
                tagline: movie.tagline,
                budget: movie.budget,
                revenue: movie.revenue,
                language: movie.language,
              ),
              const SizedBox(height: 20),
              OverviewDetails(overview: movieDetails.overview),
              if (movieDetails.provider != null &&
                  movieDetails.provider!.hasAnyProviders) ...[
                const SizedBox(height: 30),
                WatchProvidersSection(
                  provider: movieDetails.provider,
                  title: movieDetails.movie.title,
                  regionName: context.moviesProvider.selectedRegion,
                  regionCode:
                      context.moviesProvider.selectedRegion.regionCode,
                  isWeb: true,
                ),
              ],
              if (movieDetails.collectionDetails != null &&
                  movieDetails.collectionDetails!.parts.isNotEmpty) ...[
                const SizedBox(height: 36),
                CollectionSection(
                  collection: movieDetails.collectionDetails!,
                  currentMovieId: movie.id,
                  isWeb: true,
                ),
              ],
              if (movieDetails.actorsList.isNotEmpty ||
                  movieDetails.crewList.isNotEmpty) ...[
                const SizedBox(height: 40),
                CreditDetails(
                  actorsList: movieDetails.actorsList,
                  crewList: movieDetails.crewList,
                ),
              ],
              if (movieDetails.videoList.isNotEmpty) ...[
                const SizedBox(height: 40),
                VideoDetails(
                  videosList: movieDetails.videoList,
                ),
              ],
              if (movieDetails.images.hasAny) ...[
                const SizedBox(height: 40),
                MediaGallerySection(
                  images: movieDetails.images,
                  mediaTitle: movie.title,
                ),
              ],
              if (movieDetails.reviews.isNotEmpty) ...[
                const SizedBox(height: 40),
                ReviewsSection(
                  reviews: movieDetails.reviews,
                ),
              ],
              if (movieDetails.similarMoviesList.isNotEmpty) ...[
                const SizedBox(height: 40),
                SimilarMovieDetails(
                  movies: movieDetails.similarMoviesList,
                ),
              ],
              const CopyrightText(),
            ],
          ),
        ),
      ],
    );
  }
}
