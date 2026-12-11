import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/uri.extensions.dart';
import 'package:moviezapp/views/web/details/large/movie.details.large.new.dart';
import 'package:moviezapp/views/web/details/large/widgets/loading/loading.movie.details.web.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';

class MovieDetailsScreenWeb extends StatefulWidget {
  static const routeName = "/movie/";

  const MovieDetailsScreenWeb({super.key});

  @override
  State<MovieDetailsScreenWeb> createState() => _MovieDetailsScreenWebState();
}

class _MovieDetailsScreenWebState extends State<MovieDetailsScreenWeb> {
  bool isLoading = true;
  MovieCompleteDetailsModel? movie;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final id = resolveMediaIdFromRoute(
        context,
        fallbackId: context.moviesProvider.selectedMovie.id,
      );
      final value = await context.moviesProvider.getCompleteMovieDetails(
        id,
        !context.isMobileApp,
        isGuest: context.isGuestUser,
      );
      if (!mounted) return;
      setState(() {
        movie = value;
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      body: !isLoading && movie != null
          ? SingleChildScrollView(
              child: MovieDetailsLargeNew(
                movieDetails: movie!,
              ),
            )
          : const LoadingMovieDetailsWeb(),
    );
  }
}
