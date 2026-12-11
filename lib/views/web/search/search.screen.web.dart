import 'package:flutter/material.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/common/actors.list.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/mobile/home/page/search/search.textfield.dart';
import 'package:moviezapp/views/web/home/widgets/copyright.text.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';
import 'package:moviezapp/views/web/search/info.text.dart';
import 'package:provider/provider.dart';

class SearchScreenWeb extends StatefulWidget {
  const SearchScreenWeb({super.key});

  static const routeName = '/search';

  @override
  State<SearchScreenWeb> createState() => _SearchScreenWebState();
}

class _SearchScreenWebState extends State<SearchScreenWeb> {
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
    return WebScaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              margin: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              width: double.infinity,
              height: 54,
              color: context.primaryColor,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => context.goWebHome(),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                    ),
                  ).addMousePointer,
                  const SizedBox(width: 12),
                  SizedBox(
                    width: context.width * 0.42,
                    child: SearchTextField(controller: _controller),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              child: Consumer<MoviesProvider>(
                builder: (_, provider, __) {
                  final query = provider.searchQuery;
                  final movies = provider.searchMoviesList;
                  final shows = provider.searchTvShowList;
                  final actors = provider.searchActorsList;
                  final filter = provider.searchFilter;

                  if (query.isEmpty) {
                    if (provider.recentSearches.isEmpty) {
                      return SizedBox(
                        height: context.height * 0.4,
                        child: const InfoText(
                          message:
                              'Type to search across Movies, TV Shows & Actors!',
                        ),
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
                              onPressed: provider.clearRecentSearches,
                              child: Text(
                                'Clear All',
                                style: TextStyle(color: context.primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: provider.recentSearches.map((item) {
                            return InputChip(
                              avatar: const Icon(Icons.history, size: 16),
                              label: Text(item),
                              onPressed: () {
                                _controller.text = item;
                                provider.searchAll(item, saveToHistory: true);
                              },
                              onDeleted: () => provider.removeRecentSearch(item),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 60),
                      ],
                    );
                  }

                  if (provider.isSearching) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final total = movies.length + shows.length + actors.length;
                  if (total == 0) {
                    return SizedBox(
                      height: context.height * 0.4,
                      child: InfoText(
                        message: 'No results found for "$query".',
                      ),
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
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _chip(
                            context,
                            'All ($total)',
                            filter == SearchFilterType.all,
                            () => provider
                                .updateSearchFilter(SearchFilterType.all),
                          ),
                          _chip(
                            context,
                            'Movies (${movies.length})',
                            filter == SearchFilterType.movies,
                            () => provider
                                .updateSearchFilter(SearchFilterType.movies),
                          ),
                          _chip(
                            context,
                            'TV Shows (${shows.length})',
                            filter == SearchFilterType.tvShows,
                            () => provider
                                .updateSearchFilter(SearchFilterType.tvShows),
                          ),
                          _chip(
                            context,
                            'People (${actors.length})',
                            filter == SearchFilterType.people,
                            () => provider
                                .updateSearchFilter(SearchFilterType.people),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      if (showActors) ...[
                        SectionTitle(title: 'People (${actors.length})'),
                        const SizedBox(height: 16),
                        ActorsList(
                          size: 140,
                          height: 220,
                          actorsList: actors,
                        ),
                        const SizedBox(height: 30),
                      ],
                      if (showMovies) ...[
                        SectionTitle(title: 'Movies (${movies.length})'),
                        const SizedBox(height: 16),
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: context.gridCrossAxisCount,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.6,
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
                              isWeb: true,
                              withSize: false,
                              releaseDate: movie.releaseDate,
                            ).addMousePointer;
                          },
                        ),
                        const SizedBox(height: 36),
                      ],
                      if (showTv) ...[
                        SectionTitle(title: 'TV Shows (${shows.length})'),
                        const SizedBox(height: 16),
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: context.gridCrossAxisCount,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.6,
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
                              isWeb: true,
                              withSize: false,
                              releaseDate: show.releaseDate,
                            ).addMousePointer;
                          },
                        ),
                        const SizedBox(height: 36),
                      ],
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              child: const CopyrightText(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: context.primaryColor,
      labelStyle: TextStyle(
        color: selected ? Colors.white : context.highlightColor,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
