import 'package:flutter/material.dart';
import 'package:moviezapp/model/tvshow.complete.details.model.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/uri.extensions.dart';
import 'package:moviezapp/views/web/details/large/widgets/loading/loading.tvshow.details.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';

import 'large/tvshow.details.large.dart';

class TvShowDetailsScreenWeb extends StatefulWidget {
  static const routeName = "/tvshow/";

  const TvShowDetailsScreenWeb({super.key});

  @override
  State<TvShowDetailsScreenWeb> createState() => _TvShowDetailsScreenWebState();
}

class _TvShowDetailsScreenWebState extends State<TvShowDetailsScreenWeb> {
  bool isLoading = true;
  TvShowCompleteDetailsModel? show;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final id = resolveMediaIdFromRoute(
        context,
        fallbackId: context.moviesProvider.selectedTvShow.id,
      );
      final value = await context.moviesProvider.getCompleteTvShowDetails(
        id,
        isGuest: context.isGuestUser,
      );
      if (!mounted) return;
      setState(() {
        show = value;
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      body: !isLoading && show != null
          ? SingleChildScrollView(
              child: TvShowDetailsLarge(
                tvShowDetails: show!,
              ),
            )
          : const LoadingTvShowDetails(),
    );
  }
}
