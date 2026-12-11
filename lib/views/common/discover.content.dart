import 'package:flutter/material.dart';
import 'package:moviezapp/model/discover.filter.model.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/page.title.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/web/search/info.text.dart';
import 'package:provider/provider.dart';

class DiscoverContent extends StatefulWidget {
  const DiscoverContent({
    super.key,
    required this.isWeb,
  });

  final bool isWeb;

  @override
  State<DiscoverContent> createState() => _DiscoverContentState();
}

class _DiscoverContentState extends State<DiscoverContent> {
  bool _filtersExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.moviesProvider;
      if (provider.discoverMoviesList.isEmpty &&
          provider.discoverTvShowsList.isEmpty &&
          !provider.discoverLoading) {
        provider.fetchDiscoverResults();
      }
    });
  }

  List<int> _buildYearOptions() {
    final currentYear = DateTime.now().year;
    return List<int>.generate(47, (idx) => currentYear - idx);
  }

  @override
  Widget build(BuildContext context) {
    final years = _buildYearOptions();

    return Consumer<MoviesProvider>(
      builder: (_, provider, __) {
        final filter = provider.discoverFilter;
        final genres =
            filter.isMovie ? provider.movieGenreList : provider.tvGenreList;
        final movies = provider.discoverMoviesList;
        final shows = provider.discoverTvShowsList;
        final resultCount = filter.isMovie ? movies.length : shows.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.isWeb)
              const PageTitle(
                title: 'Discover',
                showLeadingIcon: false,
              )
            else
              const SectionTitle(
                title: 'Discover & Filter',
                withSeeMore: false,
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                ChoiceChip(
                  avatar: Icon(
                    Icons.movie_outlined,
                    size: 16,
                    color: filter.isMovie ? Colors.white : context.primaryColor,
                  ),
                  label: const Text('Movies'),
                  selected: filter.isMovie,
                  selectedColor: context.primaryColor,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color:
                        filter.isMovie ? Colors.white : context.highlightColor,
                  ),
                  onSelected: (_) {
                    if (!filter.isMovie) {
                      provider.updateDiscoverFilter(
                        filter.copyWith(isMovie: true, clearGenre: true),
                      );
                    }
                  },
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  avatar: Icon(
                    Icons.tv,
                    size: 16,
                    color:
                        !filter.isMovie ? Colors.white : context.primaryColor,
                  ),
                  label: const Text('TV Shows'),
                  selected: !filter.isMovie,
                  selectedColor: context.primaryColor,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color:
                        !filter.isMovie ? Colors.white : context.highlightColor,
                  ),
                  onSelected: (_) {
                    if (filter.isMovie) {
                      provider.updateDiscoverFilter(
                        filter.copyWith(isMovie: false, clearGenre: true),
                      );
                    }
                  },
                ),
                const Spacer(),
                if (filter.hasActiveFilters)
                  TextButton.icon(
                    onPressed: provider.resetDiscoverFilters,
                    icon: Icon(Icons.refresh,
                        size: 16, color: context.primaryColor),
                    label: Text(
                      'Reset',
                      style: TextStyle(color: context.primaryColor),
                    ),
                  ),
                IconButton(
                  tooltip:
                      _filtersExpanded ? 'Collapse filters' : 'Show filters',
                  onPressed: () =>
                      setState(() => _filtersExpanded = !_filtersExpanded),
                  icon: Icon(
                    _filtersExpanded ? Icons.expand_less : Icons.tune,
                    color: context.highlightColor,
                  ),
                ),
              ],
            ),
            if (_filtersExpanded) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.highlightColor.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.highlightColor.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Streaming Service (${provider.selectedRegion})'),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _pillChip(
                            context,
                            label: 'All Platforms',
                            selected: filter.watchProviderIds == null ||
                                filter.watchProviderIds!.isEmpty,
                            onTap: () => provider.updateDiscoverFilter(
                              filter.copyWith(clearWatchProvider: true),
                            ),
                          ),
                          ...DiscoverFilter.ottProviders.map((ott) {
                            final isSelected =
                                filter.watchProviderIds == ott.idQuery;
                            return _pillChip(
                              context,
                              label: ott.name,
                              selected: isSelected,
                              onTap: () => provider.updateDiscoverFilter(
                                isSelected
                                    ? filter.copyWith(clearWatchProvider: true)
                                    : filter.copyWith(
                                        watchProviderIds: ott.idQuery),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _filterLabel('Original Language'),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: DiscoverFilter.languages.map((lang) {
                          final currentCode = filter.originalLanguage ?? '';
                          final isSelected = currentCode == lang.code;
                          return _pillChip(
                            context,
                            label: lang.name,
                            selected: isSelected,
                            onTap: () => provider.updateDiscoverFilter(
                              lang.code.isEmpty
                                  ? filter.copyWith(clearLanguage: true)
                                  : filter.copyWith(
                                      originalLanguage: lang.code),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (genres.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _filterLabel('Genre'),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _pillChip(
                              context,
                              label: 'All Genres',
                              selected:
                                  filter.genreId == null || filter.genreId == 0,
                              onTap: () => provider.updateDiscoverFilter(
                                filter.copyWith(clearGenre: true),
                              ),
                            ),
                            ...genres.where((g) => g.id != 0).map((genre) {
                              final isSelected = filter.genreId == genre.id;
                              return _pillChip(
                                context,
                                label: genre.name,
                                selected: isSelected,
                                onTap: () => provider.updateDiscoverFilter(
                                  isSelected
                                      ? filter.copyWith(clearGenre: true)
                                      : filter.copyWith(genreId: genre.id),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _filterLabel('Year: '),
                            const SizedBox(width: 6),
                            DropdownButton<int?>(
                              value: filter.releaseYear,
                              underline: const SizedBox.shrink(),
                              hint: const Text('Any Year',
                                  style: TextStyle(fontSize: 13)),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text('Any Year',
                                      style: TextStyle(fontSize: 13)),
                                ),
                                ...years.map(
                                  (y) => DropdownMenuItem<int?>(
                                    value: y,
                                    child: Text(
                                      y.toString(),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (year) {
                                provider.updateDiscoverFilter(
                                  year == null
                                      ? filter.copyWith(clearYear: true)
                                      : filter.copyWith(releaseYear: year),
                                );
                              },
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _filterLabel('Min Rating: '),
                            const SizedBox(width: 6),
                            ...[0.0, 6.0, 7.0, 8.0].map((rating) {
                              final isSelected = filter.minRating == rating;
                              final text = rating == 0.0
                                  ? 'Any'
                                  : '${rating.toInt()}+ ★';
                              return _pillChip(
                                context,
                                label: text,
                                selected: isSelected,
                                onTap: () => provider.updateDiscoverFilter(
                                  filter.copyWith(minRating: rating),
                                ),
                              );
                            }),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _filterLabel('Sort: '),
                            const SizedBox(width: 6),
                            DropdownButton<String>(
                              value: filter.sortBy,
                              underline: const SizedBox.shrink(),
                              items: DiscoverFilter.sortOptions
                                  .where((opt) =>
                                      filter.isMovie ||
                                      opt.value != 'revenue.desc')
                                  .map(
                                    (opt) => DropdownMenuItem<String>(
                                      value: opt.value,
                                      child: Text(
                                        opt.label,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  provider.updateDiscoverFilter(
                                    filter.copyWith(sortBy: val),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (provider.discoverLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (resultCount == 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: InfoText(
                  message:
                      'No titles matched these filters. Try broadening your filter selection!',
                ),
              )
            else ...[
              SectionTitle(
                title:
                    'Results ($resultCount)${provider.discoverHasMore ? "+" : ""}',
                withSeeMore: false,
              ),
              const SizedBox(height: 16),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: context.gridCrossAxisCount,
                  crossAxisSpacing: widget.isWeb ? 15 : 10,
                  mainAxisSpacing: widget.isWeb ? 8 : 4,
                  childAspectRatio: widget.isWeb ? 0.6 : 0.58,
                ),
                shrinkWrap: true,
                itemCount: resultCount,
                itemBuilder: (context, index) {
                  if (filter.isMovie) {
                    final movie = movies[index];
                    final card = MovieCard(
                      isMovie: true,
                      movie: movie,
                      name: movie.title,
                      poster: movie.posterPath,
                      vote: movie.voteAverage,
                      id: movie.id,
                      isWeb: widget.isWeb,
                      withSize: false,
                      releaseDate: movie.releaseDate,
                    );
                    return widget.isWeb ? card.addMousePointer : card;
                  } else {
                    final show = shows[index];
                    final card = MovieCard(
                      isMovie: false,
                      tvShow: show,
                      name: show.name,
                      poster: show.posterPath,
                      vote: show.voteAverage,
                      id: show.id,
                      isWeb: widget.isWeb,
                      withSize: false,
                      releaseDate: show.releaseDate,
                    );
                    return widget.isWeb ? card.addMousePointer : card;
                  }
                },
              ),
              if (provider.discoverHasMore) ...[
                const SizedBox(height: 24),
                Center(
                  child: provider.discoverLoadingMore
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () =>
                              provider.fetchDiscoverResults(loadMore: true),
                          icon: const Icon(Icons.add),
                          label: const Text('Load More'),
                        ),
                ),
              ],
              const SizedBox(height: 30),
            ],
          ],
        );
      },
    );
  }

  Widget _filterLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: Colors.grey,
      ),
    );
  }

  Widget _pillChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: context.primaryColor,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : context.highlightColor,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
