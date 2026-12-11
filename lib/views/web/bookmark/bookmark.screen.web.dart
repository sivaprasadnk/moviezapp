import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/provider/user.provider.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/mobile/home/page/profile/widgets/empty.bookmark.list.container.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';
import 'package:provider/provider.dart';

class BookmarkScreenWeb extends StatefulWidget {
  const BookmarkScreenWeb({super.key});

  static const routeName = '/favourites';

  @override
  State<BookmarkScreenWeb> createState() => _BookmarkScreenWebState();
}

class _BookmarkScreenWebState extends State<BookmarkScreenWeb> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.userProvider.loadAllSavedLists(isGuest: context.isGuestUser);
    });
  }

  IconData _iconFor(MediaListType type) {
    switch (type) {
      case MediaListType.favourites:
        return Icons.favorite;
      case MediaListType.watchlist:
        return Icons.bookmark;
      case MediaListType.watched:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.width * 0.1,
          ),
          child: Consumer<UserProvider>(
            builder: (_, provider, __) {
              final activeType = provider.selectedListType;
              final moviesList = provider.moviesForList(activeType);
              final showsList = provider.showsForList(activeType);
              final isLoading = provider.bookmarkListLoading ||
                  provider.bookmarkShowsListLoading;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  const SectionTitle(
                    title: 'My Saved Lists',
                    withSeeMore: false,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: MediaListType.values.map((type) {
                      final isSelected = type == activeType;
                      final count = provider.moviesForList(type).length +
                          provider.showsForList(type).length;
                      return ChoiceChip(
                        avatar: Icon(
                          _iconFor(type),
                          size: 16,
                          color:
                              isSelected ? Colors.white : context.primaryColor,
                        ),
                        label: Text('${type.label} ($count)'),
                        selected: isSelected,
                        selectedColor: context.primaryColor,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : context.highlightColor,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            provider.updateSelectedListType(type),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 60),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (moviesList.isEmpty && showsList.isEmpty)
                    Center(
                      child: EmptyBookmarkListContainer(
                          listName: activeType.label),
                    )
                  else ...[
                    if (moviesList.isNotEmpty) ...[
                      SectionTitle(
                        title: 'Movies (${moviesList.length})',
                        withSeeMore: false,
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.6,
                        ),
                        shrinkWrap: true,
                        itemCount: moviesList.length,
                        itemBuilder: (context, index) {
                          final movie = moviesList[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: MovieCard(
                              isMovie: true,
                              movie: movie.convertedDetails,
                              name: movie.title,
                              poster: movie.posterPath,
                              vote: movie.voteAverage,
                              id: movie.id,
                              isWeb: true,
                              withSize: false,
                              releaseDate: movie.releaseDate,
                            ),
                          ).addMousePointer;
                        },
                      ),
                      const SizedBox(height: 30),
                    ],
                    if (showsList.isNotEmpty) ...[
                      SectionTitle(
                        title: 'TV Shows (${showsList.length})',
                        withSeeMore: false,
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.6,
                        ),
                        shrinkWrap: true,
                        itemCount: showsList.length,
                        itemBuilder: (context, index) {
                          final show = showsList[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: MovieCard(
                              isMovie: false,
                              tvShow: show.convertedDetails,
                              name: show.name,
                              poster: show.posterPath,
                              vote: show.voteAverage,
                              id: show.id,
                              isWeb: true,
                              withSize: false,
                              releaseDate: show.releaseDate,
                            ),
                          ).addMousePointer;
                        },
                      ),
                      const SizedBox(height: 30),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
