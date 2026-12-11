import 'package:flutter/material.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/actors.list.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/page.title.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/mobile/home/page/search/search.textfield.dart';
import 'package:moviezapp/views/web/search/info.text.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.moviesProvider.loadRecentSearches();
      if (context.moviesProvider.searchQuery.isNotEmpty) {
        _controller.text = context.moviesProvider.searchQuery;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageTitle(title: 'Search'),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: context.primaryColor),
                borderRadius: BorderRadius.circular(6),
              ),
              width: double.infinity,
              child: SearchTextField(controller: _controller),
            ),
            const SizedBox(height: 20),
            Consumer<MoviesProvider>(
              builder: (_, provider, __) {
                final query = provider.searchQuery;
                final movies = provider.searchMoviesList;
                final shows = provider.searchTvShowList;
                final actors = provider.searchActorsList;
                final filter = provider.searchFilter;

                if (query.isEmpty) {
                  return _RecentSearchesView(
                    recentSearches: provider.recentSearches,
                    onSelect: (selected) {
                      _controller.text = selected;
                      _controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: selected.length),
                      );
                      provider.searchAll(selected, saveToHistory: true);
                    },
                    onDelete: provider.removeRecentSearch,
                    onClearAll: provider.clearRecentSearches,
                  );
                }

                if (provider.isSearching) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final totalCount =
                    movies.length + shows.length + actors.length;
                if (totalCount == 0) {
                  return InfoText(
                    message: 'No results found for "$query".',
                  );
                }

                final showActors = (filter == SearchFilterType.all ||
                        filter == SearchFilterType.people) &&
                    actors.isNotEmpty;
                final showMovies = (filter == SearchFilterType.all ||
                        filter == SearchFilterType.movies) &&
                    movies.isNotEmpty;
                final showTv = (filter == SearchFilterType.all ||
                        filter == SearchFilterType.tvShows) &&
                    shows.isNotEmpty;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip(
                            context,
                            label: 'All ($totalCount)',
                            selected: filter == SearchFilterType.all,
                            onTap: () => provider
                                .updateSearchFilter(SearchFilterType.all),
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            context,
                            label: 'Movies (${movies.length})',
                            selected: filter == SearchFilterType.movies,
                            onTap: () => provider
                                .updateSearchFilter(SearchFilterType.movies),
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            context,
                            label: 'TV Shows (${shows.length})',
                            selected: filter == SearchFilterType.tvShows,
                            onTap: () => provider
                                .updateSearchFilter(SearchFilterType.tvShows),
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            context,
                            label: 'People (${actors.length})',
                            selected: filter == SearchFilterType.people,
                            onTap: () => provider
                                .updateSearchFilter(SearchFilterType.people),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (showActors) ...[
                      SectionTitle(title: 'People (${actors.length})'),
                      const SizedBox(height: 14),
                      ActorsList(
                        size: 115,
                        height: 185,
                        actorsList: actors,
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (showMovies) ...[
                      SectionTitle(title: 'Movies (${movies.length})'),
                      const SizedBox(height: 14),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 4,
                          childAspectRatio: 0.58,
                        ),
                        shrinkWrap: true,
                        itemCount: movies.length,
                        itemBuilder: (context, index) {
                          final movie = movies[index];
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
                      const SizedBox(height: 24),
                    ],
                    if (showTv) ...[
                      SectionTitle(title: 'TV Shows (${shows.length})'),
                      const SizedBox(height: 14),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.gridCrossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 4,
                          childAspectRatio: 0.58,
                        ),
                        shrinkWrap: true,
                        itemCount: shows.length,
                        itemBuilder: (context, index) {
                          final show = shows[index];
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
                      const SizedBox(height: 24),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: context.primaryColor,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : context.highlightColor,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _RecentSearchesView extends StatelessWidget {
  const _RecentSearchesView({
    required this.recentSearches,
    required this.onSelect,
    required this.onDelete,
    required this.onClearAll,
  });

  final List<String> recentSearches;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDelete;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    if (recentSearches.isEmpty) {
      return const InfoText(
        message: 'Type to search across Movies, TV Shows & Actors!',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SectionTitle(title: 'Recent Searches'),
            const Spacer(),
            TextButton(
              onPressed: onClearAll,
              child: Text(
                'Clear All',
                style: TextStyle(color: context.primaryColor, fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recentSearches.map((item) {
            return InputChip(
              avatar: const Icon(Icons.history, size: 16),
              label: Text(item),
              onPressed: () => onSelect(item),
              onDeleted: () => onDelete(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}
