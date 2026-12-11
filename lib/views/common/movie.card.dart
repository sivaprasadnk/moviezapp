import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/model/tv.shows.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/utils/extensions/string.extensions.dart';
import 'package:moviezapp/views/common/custom.cache.image.dart';
import 'package:moviezapp/views/common/rating.progress.container.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/movie.details.screen.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/tv.show.details.screen.dart';
import 'package:moviezapp/views/web/details/movie.details.screen.web.dart';
import 'package:moviezapp/views/web/details/tvshow.details.screen.web.dart';
import 'package:provider/provider.dart';

class MovieCard extends StatefulWidget {
  const MovieCard({
    super.key,
    required this.poster,
    required this.name,
    required this.vote,
    required this.id,
    required this.withSize,
    required this.releaseDate,
    this.movie,
    this.tvShow,
    this.isMovie = true,
    this.isWeb = false,
    this.imageHeight = 155,
    this.imageWidth = 100,
  });

  final String poster;
  final String name;
  final String releaseDate;
  final double vote;
  final int id;
  final bool isMovie;
  final bool isWeb;
  final double imageHeight;
  final double imageWidth;
  final Movie? movie;
  final TvShow? tvShow;
  final bool withSize;

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool showRating = false;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(const Duration(milliseconds: 600)).then((value) {
        if (mounted) {
          setState(() {
            showRating = true;
          });
        }
      });
    });
    super.initState();
  }

  Movie _effectiveMovie() {
    return widget.movie ??
        Movie(
          title: widget.name,
          id: widget.id,
          backdropPath: widget.poster,
          posterPath: widget.poster,
          genreIdList: const [],
          voteAverage: widget.vote,
          movieType: MovieType.trending,
          releaseDate: widget.releaseDate,
        );
  }

  TvShow _effectiveTvShow() {
    return widget.tvShow ??
        TvShow(
          name: widget.name,
          id: widget.id,
          backdropPath: widget.poster,
          posterPath: widget.poster,
          genreIdList: const [],
          voteAverage: widget.vote,
          tvShowType: TvShowType.trending,
          releaseDate: widget.releaseDate,
        );
  }

  @override
  Widget build(BuildContext context) {
    var cacheKey = "movie_${widget.id}poster";
    if (!widget.isMovie) {
      cacheKey = "tvshow${widget.id}${widget.name}";
    }

    return Consumer<MoviesProvider>(
      builder: (_, provider, __) {
        return GestureDetector(
          onTap: () async {
            if (!widget.isWeb) {
              if (widget.isMovie) {
                provider.updateMovie(_effectiveMovie());
                Navigator.pushNamed(
                  context,
                  MovieDetailsScreen.routeName,
                  arguments: widget.id,
                );
              } else {
                provider.updateSelectedTvShow(_effectiveTvShow());
                Navigator.pushNamed(
                  context,
                  TvShowDetailsScreen.routeName,
                  arguments: widget.id,
                );
              }
            } else {
              if (widget.isMovie) {
                provider.updateMovie(_effectiveMovie());
                Navigator.pushNamed(
                  context,
                  MovieDetailsScreenWeb.routeName.getRouteWithId(widget.id),
                );
              } else {
                provider.updateSelectedTvShow(_effectiveTvShow());
                Navigator.pushNamed(
                  context,
                  TvShowDetailsScreenWeb.routeName.getRouteWithId(widget.id),
                );
              }
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.withSize
                  ? Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 8),
                          child: CustomCacheImage(
                            borderRadius: 8,
                            height: widget.imageHeight,
                            width: widget.imageWidth,
                            imageUrl: widget.poster,
                            cacheKey: cacheKey,
                          ),
                        ),
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: showRating && widget.vote != 0.0
                                ? RatingProgressContainer(
                                    vote: widget.vote,
                                    isWeb: widget.isWeb,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: CustomCacheImageWithoutSize(
                            borderRadius: 8,
                            imageUrl: widget.poster,
                            cacheKey: cacheKey,
                            aspectRatio: 0.667,
                          ),
                        ),
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 500),
                              child: showRating && widget.vote != 0.0
                                  ? RatingProgressContainer(
                                      vote: widget.vote,
                                      isWeb: widget.isWeb,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ],
                    ),
              const SizedBox(height: 5),
              if (showRating &&
                  widget.releaseDate.isNotEmpty &&
                  widget.releaseDate.split('-').length >= 3)
                Flexible(
                  child: Text(
                    "  ${widget.releaseDate.formatedDateString}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
