import 'package:flutter/material.dart';
import 'package:moviezapp/model/tvshow.complete.details.model.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/collection.section.dart';
import 'package:moviezapp/views/common/media.gallery.section.dart';
import 'package:moviezapp/views/common/reviews.section.dart';
import 'package:moviezapp/views/common/tv.seasons.section.dart';
import 'package:moviezapp/views/common/watch.providers.section.dart';
import 'package:moviezapp/views/web/details/large/widgets/credit.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/similar.show.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/story.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/streaming.network.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/tvshow.header.details.dart';
import 'package:moviezapp/views/web/details/large/widgets/video.details.dart';
import 'package:moviezapp/views/web/home/widgets/copyright.text.dart';

class TvShowDetailsLarge extends StatelessWidget {
  const TvShowDetailsLarge({
    super.key,
    required this.tvShowDetails,
  });

  final TvShowCompleteDetailsModel tvShowDetails;

  @override
  Widget build(BuildContext context) {
    final show = tvShowDetails.tvShow;
    return Column(
      children: [
        TvShowHeaderDetails(
          tvShowDetails: tvShowDetails,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),
              BoxOfficeInfoStrip(
                certification: show.certification,
                status: show.status,
                tagline: show.tagline,
                language: show.language,
                seasonsCount: show.numberOfSeasons,
                episodesCount: show.numberOfEpisodes,
              ),
              const SizedBox(height: 16),
              StreamingNetworkDetails(
                id: show.id,
                networkPath: show.networkPath,
                networks: show.networks,
              ),
              if (tvShowDetails.provider != null &&
                  tvShowDetails.provider!.hasAnyProviders) ...[
                const SizedBox(height: 30),
                WatchProvidersSection(
                  provider: tvShowDetails.provider,
                  title: show.name,
                  regionName: context.moviesProvider.selectedRegion,
                  regionCode:
                      context.moviesProvider.selectedRegion.regionCode,
                  isWeb: true,
                ),
              ],
              const SizedBox(height: 36),
              OverviewDetails(
                overview: tvShowDetails.overview,
              ),
              if (show.seasons.isNotEmpty) ...[
                const SizedBox(height: 40),
                TvSeasonsSection(
                  tvId: show.id,
                  seasons: show.seasons,
                ),
              ],
              if (tvShowDetails.actorsList.isNotEmpty ||
                  tvShowDetails.crewList.isNotEmpty) ...[
                const SizedBox(height: 40),
                CreditDetails(
                  actorsList: tvShowDetails.actorsList,
                  crewList: tvShowDetails.crewList,
                ),
              ],
              if (tvShowDetails.videoList.isNotEmpty) ...[
                const SizedBox(height: 40),
                VideoDetails(
                  videosList: tvShowDetails.videoList,
                ),
              ],
              if (tvShowDetails.images.hasAny) ...[
                const SizedBox(height: 40),
                MediaGallerySection(
                  images: tvShowDetails.images,
                  mediaTitle: show.name,
                ),
              ],
              if (tvShowDetails.reviews.isNotEmpty) ...[
                const SizedBox(height: 40),
                ReviewsSection(
                  reviews: tvShowDetails.reviews,
                ),
              ],
              const SizedBox(height: 30),
              const SimilarShowDetails(),
              const CopyrightText(),
            ],
          ),
        ),
      ],
    );
  }
}
