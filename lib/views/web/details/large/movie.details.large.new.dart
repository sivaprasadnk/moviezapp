import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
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
    return Column(
      children: [
        MovieHeaderDetails(
          movieDetails: movieDetails,
        ),
        FutureBuilder(
          future: Future.delayed(const Duration(seconds: 1)),
          builder: (context, snapshot) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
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
                  if (movieDetails.actorsList.isNotEmpty &&
                      movieDetails.crewList.isNotEmpty)
                    const SizedBox(height: 40),
                  if (movieDetails.actorsList.isNotEmpty &&
                      movieDetails.crewList.isNotEmpty)
                    CreditDetails(
                      actorsList: movieDetails.actorsList,
                      crewList: movieDetails.crewList,
                    ),
                  if (movieDetails.videoList.isNotEmpty)
                    const SizedBox(height: 40),
                  if (movieDetails.videoList.isNotEmpty)
                    VideoDetails(
                      videosList: movieDetails.videoList,
                    ),
                  if (movieDetails.similarMoviesList.isNotEmpty)
                    const SizedBox(height: 40),
                  if (movieDetails.similarMoviesList.isNotEmpty)
                    SimilarMovieDetails(
                      movies: movieDetails.similarMoviesList,
                    ),
                  const CopyrightText(),
                ],
              ),
            );
          },
          // child: Padding(
          //   padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       const SizedBox(height: 15),
          //       OverviewDetails(overview: movieDetails.overview),
          //       const SizedBox(height: 40),
          //       CreditDetails(
          //         actorsList: movieDetails.actorsList,
          //         crewList: movieDetails.crewList,
          //       ),
          //       const SizedBox(height: 40),
          //       VideoDetails(
          //         videosList: movieDetails.videoList,
          //       ),
          //       const SizedBox(height: 40),
          //       SimilarMovieDetails(
          //         movies: movieDetails.similarMoviesList,
          //       ),
          //       const CopyrightText(),
          //     ],
          //   ),
          // ),
        ),
      ],
    );
  }
}
