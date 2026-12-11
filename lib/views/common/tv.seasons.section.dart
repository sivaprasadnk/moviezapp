import 'package:flutter/material.dart';
import 'package:moviezapp/model/season.episode.model.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/custom.cache.image.dart';
import 'package:moviezapp/views/common/section.title.dart';

class TvSeasonsSection extends StatefulWidget {
  const TvSeasonsSection({
    super.key,
    required this.tvId,
    required this.seasons,
  });

  final int tvId;
  final List<TvSeasonSummary> seasons;

  @override
  State<TvSeasonsSection> createState() => _TvSeasonsSectionState();
}

class _TvSeasonsSectionState extends State<TvSeasonsSection> {
  late int _selectedSeasonNumber;
  TvSeasonDetails? _seasonDetails;
  bool _loading = true;
  final Map<int, TvSeasonDetails> _cache = {};

  @override
  void initState() {
    super.initState();
    final regularSeasons =
        widget.seasons.where((s) => s.seasonNumber > 0).toList();
    _selectedSeasonNumber = regularSeasons.isNotEmpty
        ? regularSeasons.first.seasonNumber
        : (widget.seasons.isNotEmpty ? widget.seasons.first.seasonNumber : 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSeason(_selectedSeasonNumber);
    });
  }

  Future<void> _loadSeason(int seasonNumber) async {
    if (!mounted) return;
    setState(() {
      _selectedSeasonNumber = seasonNumber;
      _loading = true;
    });

    if (_cache.containsKey(seasonNumber)) {
      setState(() {
        _seasonDetails = _cache[seasonNumber];
        _loading = false;
      });
      return;
    }

    final details = await context.moviesProvider
        .getTvSeasonDetails(widget.tvId, seasonNumber);
    if (!mounted) return;
    if (details != null) {
      _cache[seasonNumber] = details;
    }
    setState(() {
      _seasonDetails = details;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.seasons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: 'Seasons & Episodes (${widget.seasons.length})'),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.seasons.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final s = widget.seasons[index];
              final isSelected = s.seasonNumber == _selectedSeasonNumber;
              return ChoiceChip(
                label: Text('${s.name} (${s.episodeCount})'),
                selected: isSelected,
                selectedColor: context.primaryColor,
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : context.highlightColor,
                ),
                onSelected: (_) => _loadSeason(s.seasonNumber),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_seasonDetails == null || _seasonDetails!.episodes.isEmpty)
          const Text(
            'No episode details available for this season.',
            style: TextStyle(color: Colors.grey),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _seasonDetails!.episodes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ep = _seasonDetails!.episodes[index];
              return _EpisodeTile(episode: ep);
            },
          ),
      ],
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode});

  final TvEpisodeModel episode;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.highlightColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.highlightColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (episode.stillPath.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomCacheImage(
                imageUrl: episode.stillPath,
                width: 120,
                height: 72,
                borderRadius: 8,
                cacheKey: 'ep_${episode.id}',
              ),
            )
          else
            Container(
              width: 120,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.tv, color: Colors.grey),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'E${episode.episodeNumber} • ${episode.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  children: [
                    if (episode.airDate.isNotEmpty)
                      Text(
                        episode.airDate,
                        style:
                            const TextStyle(fontSize: 11.5, color: Colors.grey),
                      ),
                    if (episode.runtime > 0)
                      Text(
                        '${episode.runtime}m',
                        style:
                            const TextStyle(fontSize: 11.5, color: Colors.grey),
                      ),
                    if (episode.voteAverage > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: Colors.amber),
                          const SizedBox(width: 2),
                          Text(
                            episode.voteAverage.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (episode.overview.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    episode.overview,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
