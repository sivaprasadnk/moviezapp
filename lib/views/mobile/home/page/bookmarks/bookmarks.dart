import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/provider/user.provider.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/page.title.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/mobile/home/page/profile/widgets/empty.bookmark.list.container.dart';
import 'package:provider/provider.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.userProvider.loadAllSavedLists(isGuest: context.isGuestUser);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(builder: (_, provider, __) {
      final activeType = provider.selectedListType;
      final moviesList = provider.moviesForList(activeType);
      final showsList = provider.showsForList(activeType);
      final isLoading =
          provider.bookmarkListLoading || provider.bookmarkShowsListLoading;

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageTitle(
              title: 'My Lists',
              showLeadingIcon: false,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _MediaListTabs(
                selected: activeType,
                onChanged: provider.updateSelectedListType,
                provider: provider,
              ),
            ),
            if (context.isGuestUser)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: context.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.devices, size: 16, color: context.primaryColor),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Guest mode: Lists are saved locally and sync to your account upon sign-in.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (moviesList.isEmpty && showsList.isEmpty)
              Center(
                child: EmptyBookmarkListContainer(listName: activeType.label),
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 10, bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (moviesList.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      SectionTitle(title: 'Movies (${moviesList.length})'),
                      const SizedBox(height: 15),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 4,
                          childAspectRatio: 0.58,
                        ),
                        shrinkWrap: true,
                        itemCount: moviesList.length,
                        itemBuilder: (context, index) {
                          final movie = moviesList[index].convertedDetails;
                          return MovieCard(
                            isMovie: true,
                            movie: movie,
                            name: movie.title,
                            poster: movie.posterPath,
                            vote: movie.voteAverage,
                            id: movie.id,
                            isWeb: false,
                            withSize: false,
                            releaseDate: movie.releaseDate,
                          );
                        },
                      ),
                    ],
                    if (showsList.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      SectionTitle(title: 'TV Shows (${showsList.length})'),
                      const SizedBox(height: 15),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 4,
                          childAspectRatio: 0.58,
                        ),
                        shrinkWrap: true,
                        itemCount: showsList.length,
                        itemBuilder: (context, index) {
                          final show = showsList[index].convertedDetails;
                          return MovieCard(
                            isMovie: false,
                            tvShow: show,
                            name: show.name,
                            poster: show.posterPath,
                            vote: show.voteAverage,
                            id: show.id,
                            isWeb: false,
                            withSize: false,
                            releaseDate: show.releaseDate,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _MediaListTabs extends StatelessWidget {
  const _MediaListTabs({
    required this.selected,
    required this.onChanged,
    required this.provider,
  });

  final MediaListType selected;
  final ValueChanged<MediaListType> onChanged;
  final UserProvider provider;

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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: MediaListType.values.map((type) {
          final isSelected = type == selected;
          final count = provider.moviesForList(type).length +
              provider.showsForList(type).length;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              avatar: Icon(
                _iconFor(type),
                size: 16,
                color: isSelected ? Colors.white : context.primaryColor,
              ),
              label: Text('${type.label} ($count)'),
              selected: isSelected,
              selectedColor: context.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : context.highlightColor,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => onChanged(type),
            ),
          );
        }).toList(),
      ),
    );
  }
}
