import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:moviezapp/config/dynamic.link.dart';
import 'package:moviezapp/model/genre.model.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/repo/movie/region.list.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/int.extensions.dart';
import 'package:moviezapp/views/common/actors.list.dart';
import 'package:moviezapp/views/common/bookmark.button.dart';
import 'package:moviezapp/views/common/collection.section.dart';
import 'package:moviezapp/views/common/crew.list.dart';
import 'package:moviezapp/views/common/media.gallery.section.dart';
import 'package:moviezapp/views/common/reviews.section.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/common/video.list.dart';
import 'package:moviezapp/views/common/watch.providers.section.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/back.button.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/backdrop.image.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/bg.gradient.container.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/genre.details.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/loading/loading.movie.details.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/movie.name.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/widgets/movie.rating.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/widgets/movie.list.dart';

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key});
  static const routeName = "/MovieDetails";
  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  bool _isVisible = false;
  bool isLoading = true;

  MovieCompleteDetailsModel? movieDetails;
  MovieDetails? movie;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final args = ModalRoute.of(context)?.settings.arguments;
      final id = args is int ? args : context.moviesProvider.selectedMovie.id;
      final value = await context.moviesProvider.getCompleteMovieDetails(
        id,
        !context.isMobileApp,
        isGuest: context.isGuestUser,
      );
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _isVisible = true;
        movieDetails = value;
        movie = value.movie;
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
              child: movieDetails != null
                  ? BookMarkButton(
                      width: context.width * 0.9,
                      isBookmarked: movieDetails!.isFavourite,
                      completeDetails: movieDetails,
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
            child: SingleChildScrollView(
              child: isLoading
                  ? LoadingMovieDetails(
                      movie: context.moviesProvider.selectedMovie,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            BackdropImageMobile(
                              id: movie!.id,
                              imageUrl: movie!.backdropPath,
                            ),
                            const BgBradientContainerMobile(),
                            MovieName(name: movie!.title),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: IconButton(
                                onPressed: () {
                                  ShareHelper.shareMedia(
                                    context: context,
                                    id: movie!.id,
                                    title: movie!.title,
                                    isMovie: true,
                                    tagline: movie!.tagline,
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
                              duration: movie!.runtime.durationInHrs,
                              genreList: movie!.genreList.displayText,
                              releaseDate: movie!.releaseDate.split('-').first,
                            ),
                            MovieRatingDetailsMobile(
                              voteAverage: movie!.voteAverage,
                              voteCount: movie!.voteCount.toString(),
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
                                certification: movie!.certification,
                                status: movie!.status,
                                tagline: movie!.tagline,
                                budget: movie!.budget,
                                revenue: movie!.revenue,
                                language: movie!.language,
                              ),
                              if (movieDetails!.overview.isNotEmpty) ...[
                                const SizedBox(height: 20),
                                const SectionTitle(title: 'Story'),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Text(
                                    movieDetails!.overview,
                                    style: const TextStyle(height: 1.45),
                                  ),
                                ),
                              ],
                              if (movieDetails!.provider != null &&
                                  movieDetails!.provider!.hasAnyProviders) ...[
                                const SizedBox(height: 24),
                                WatchProvidersSection(
                                  provider: movieDetails!.provider,
                                  title: movie!.title,
                                  regionName:
                                      context.moviesProvider.selectedRegion,
                                  regionCode: context
                                      .moviesProvider.selectedRegion.regionCode,
                                ),
                              ],
                              if (movieDetails!.collectionDetails != null &&
                                  movieDetails!
                                      .collectionDetails!.parts.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                CollectionSection(
                                  collection: movieDetails!.collectionDetails!,
                                  currentMovieId: movie!.id,
                                ),
                              ],
                              if (movieDetails!.actorsList.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const SectionTitle(title: 'Cast'),
                                const SizedBox(height: 16),
                                ActorsList(
                                  size: 120,
                                  height: 190,
                                  actorsList: movieDetails!.actorsList,
                                ),
                              ],
                              if (movieDetails!.crewList.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const SectionTitle(title: 'Crew'),
                                const SizedBox(height: 16),
                                CrewList(
                                  size: 110,
                                  height: 175,
                                  crewList: movieDetails!.crewList,
                                ),
                              ],
                              if (movieDetails!.videoList.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                const SectionTitle(title: 'Related Videos'),
                                const SizedBox(height: 16),
                                VideoList(
                                  videoList: movieDetails!.videoList,
                                ),
                              ],
                              if (movieDetails!.images.hasAny) ...[
                                const SizedBox(height: 28),
                                MediaGallerySection(
                                  images: movieDetails!.images,
                                  mediaTitle: movie!.title,
                                ),
                              ],
                              if (movieDetails!.reviews.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                ReviewsSection(
                                  reviews: movieDetails!.reviews,
                                ),
                              ],
                              if (movieDetails!
                                  .similarMoviesList.isNotEmpty) ...[
                                const SizedBox(height: 28),
                                const SectionTitle(title: 'Similar'),
                                const SizedBox(height: 16),
                                MovieList(
                                  isLoading: false,
                                  movieList: movieDetails!.similarMoviesList,
                                ),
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
