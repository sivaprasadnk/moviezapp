import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:moviezapp/config/dynamic.link.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/model/tvshow.complete.details.model.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/string.extensions.dart';
import 'package:moviezapp/views/common/actors.list.dart';
import 'package:moviezapp/views/common/bookmark.button.dart';
import 'package:moviezapp/views/common/collection.section.dart';
import 'package:moviezapp/views/common/crew.list.dart';
import 'package:moviezapp/views/common/media.gallery.section.dart';
import 'package:moviezapp/views/common/reviews.section.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/common/tv.seasons.section.dart';
import 'package:moviezapp/views/common/video.list.dart';
import 'package:moviezapp/views/common/watch.providers.section.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/back.button.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/backdrop.image.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/bg.gradient.container.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/genre.details.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/movie.name.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/movie.rating.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/similar.shows.list.dart';

class TvShowDetailsScreen extends StatefulWidget {
  const TvShowDetailsScreen({super.key});
  static const routeName = "/TvShowDetails";
  @override
  State<TvShowDetailsScreen> createState() => _TvShowDetailsScreenState();
}

class _TvShowDetailsScreenState extends State<TvShowDetailsScreen> {
  bool _isVisible = false;
  bool _isLoading = true;
  TvShowCompleteDetailsModel? _completeDetails;
  TvShowDetails? _show;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final args = ModalRoute.of(context)?.settings.arguments;
      final fallbackId = context.moviesProvider.selectedShowDetails?.id ??
          context.moviesProvider.selectedTvShow.id;
      final id = args is int ? args : fallbackId;
      final details = await context.moviesProvider.getCompleteTvShowDetails(
        id,
        isGuest: context.isGuestUser,
      );
      if (!mounted) return;
      setState(() {
        _completeDetails = details;
        _show = details.tvShow;
        _isLoading = false;
        _isVisible = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        context.moviesProvider.updateCarousalIndex(0);
        context.moviesProvider.updateDataStatus(false);
      },
      child: SafeArea(
        child: Scaffold(
          extendBody: true,
          bottomNavigationBar: AnimatedSlide(
            duration: const Duration(milliseconds: 400),
            offset: _isVisible ? Offset.zero : const Offset(0, 2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: _completeDetails != null && _show != null
                  ? BookMarkButton(
                      width: context.width * 0.9,
                      isMovie: false,
                      tvShow: _show,
                      isBookmarked: _completeDetails!.isFavourite,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          body: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              final ScrollDirection direction = notification.direction;
              if (direction == ScrollDirection.reverse && _isVisible) {
                setState(() => _isVisible = false);
              } else if (direction == ScrollDirection.forward && !_isVisible) {
                setState(() => _isVisible = true);
              }
              return true;
            },
            child: _isLoading || _show == null || _completeDetails == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            BackdropImageMobile(
                              id: _show!.id,
                              isMovie: false,
                              imageUrl: _show!.backdropPath,
                            ),
                            const BgBradientContainerMobile(),
                            MovieName(name: _show!.name),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: IconButton(
                                onPressed: () {
                                  ShareHelper.shareMedia(
                                    context: context,
                                    id: _show!.id,
                                    title: _show!.name,
                                    isMovie: false,
                                    tagline: _show!.tagline,
                                  );
                                },
                                icon: const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    Icons.share,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                            GenreDetails(
                              releaseDate: _show!.releaseDate.contains('-')
                                  ? _show!.releaseDate.formatedDateString
                                  : _show!.releaseDate,
                              genreList: _show!.genreList.displayText,
                              duration: _show!.numberOfSeasons > 0
                                  ? '${_show!.numberOfSeasons} Seasons'
                                  : '',
                            ),
                            MovieRatingDetailsMobile(
                              voteAverage: _show!.voteAverage,
                              voteCount: _show!.voteCount.toString(),
                            ),
                            const BackButtonMobile(),
                          ],
                        ),
                        Container(
                          height: 1,
                          width: double.infinity,
                          color: Colors.black12,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20, bottom: 80),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              BoxOfficeInfoStrip(
                                certification: _show!.certification,
                                status: _show!.status,
                                tagline: _show!.tagline,
                                language: _show!.language,
                                seasonsCount: _show!.numberOfSeasons,
                                episodesCount: _show!.numberOfEpisodes,
                              ),
                              if (_show!.overview.isNotEmpty) ...[
                                const SizedBox(height: 20),
                                const SectionTitle(title: 'Story'),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Text(
                                    _show!.overview,
                                    style: const TextStyle(height: 1.45),
                                  ),
                                ),
                              ],
                              if (_completeDetails!.provider != null &&
                                  _completeDetails!
                                      .provider!.hasAnyProviders) ...[
                                const SizedBox(height: 24),
                                WatchProvidersSection(
                                  provider: _completeDetails!.provider,
                                  title: _show!.name,
                                  regionName:
                                      context.moviesProvider.selectedRegion,
                                  regionCode: context
                                      .moviesProvider.selectedRegion.regionCode,
                                ),
                              ],
                              if (_show!.seasons.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                TvSeasonsSection(
                                  tvId: _show!.id,
                                  seasons: _show!.seasons,
                                ),
                              ],
                              if (_completeDetails!.actorsList.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                const SectionTitle(title: 'Cast'),
                                const SizedBox(height: 16),
                                ActorsList(
                                  size: 120,
                                  height: 185,
                                  actorsList: _completeDetails!.actorsList,
                                ),
                              ],
                              if (_completeDetails!.crewList.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const SectionTitle(title: 'Crew'),
                                const SizedBox(height: 16),
                                CrewList(
                                  size: 110,
                                  height: 175,
                                  crewList: _completeDetails!.crewList,
                                ),
                              ],
                              if (_completeDetails!.videoList.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                const SectionTitle(title: 'Trailers & Videos'),
                                const SizedBox(height: 16),
                                VideoList(
                                  videoList: _completeDetails!.videoList,
                                ),
                              ],
                              if (_completeDetails!.images.hasAny) ...[
                                const SizedBox(height: 28),
                                MediaGallerySection(
                                  images: _completeDetails!.images,
                                  mediaTitle: _show!.name,
                                ),
                              ],
                              if (_completeDetails!.reviews.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                ReviewsSection(
                                  reviews: _completeDetails!.reviews,
                                ),
                              ],
                              if (_completeDetails!
                                  .similarTvShowsList.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                const SectionTitle(title: 'Similar'),
                                const SizedBox(height: 16),
                                const SimilarShowsList(),
                              ],
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
