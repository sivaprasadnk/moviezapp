import 'package:flutter/material.dart';
import 'package:moviezapp/model/collection.model.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/movie.card.dart';
import 'package:moviezapp/views/common/section.title.dart';

class CollectionSection extends StatelessWidget {
  const CollectionSection({
    super.key,
    required this.collection,
    required this.currentMovieId,
    this.isWeb = false,
  });

  final MovieCollectionDetails collection;
  final int currentMovieId;
  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    if (collection.parts.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(right: isWeb ? 0 : 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.primaryColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: collection.name),
          if (collection.overview.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              collection.overview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: context.highlightColor.withValues(alpha: 0.75),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 205,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: collection.parts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final part = collection.parts[index];
                final isCurrent = part.id == currentMovieId;
                return Opacity(
                  opacity: isCurrent ? 0.65 : 1.0,
                  child: MovieCard(
                    isMovie: true,
                    movie: part,
                    name: part.title,
                    poster: part.posterPath,
                    vote: part.voteAverage,
                    id: part.id,
                    isWeb: isWeb,
                    withSize: true,
                    imageHeight: 160,
                    imageWidth: 108,
                    releaseDate: part.releaseDate,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BoxOfficeInfoStrip extends StatelessWidget {
  const BoxOfficeInfoStrip({
    super.key,
    this.certification = '',
    this.status = '',
    this.tagline = '',
    this.budget = 0,
    this.revenue = 0,
    this.language = '',
    this.seasonsCount = 0,
    this.episodesCount = 0,
  });

  final String certification;
  final String status;
  final String tagline;
  final int budget;
  final int revenue;
  final String language;
  final int seasonsCount;
  final int episodesCount;

  String _formatCurrency(int amount) {
    if (amount >= 1000000000) {
      return '\$${(amount / 1000000000).toStringAsFixed(2)}B';
    }
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(0)}K';
    }
    return '\$$amount';
  }

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    if (certification.isNotEmpty) {
      chips.add(_badge(context, 'Rated $certification', isHighlight: true));
    }
    if (status.isNotEmpty) {
      chips.add(_badge(context, status));
    }
    if (language.isNotEmpty) {
      chips.add(_badge(context, language));
    }
    if (seasonsCount > 0) {
      chips.add(_badge(
        context,
        '$seasonsCount ${seasonsCount == 1 ? "Season" : "Seasons"}'
        '${episodesCount > 0 ? " • $episodesCount Eps" : ""}',
      ));
    }
    if (budget > 0) {
      chips.add(_badge(context, 'Budget: ${_formatCurrency(budget)}'));
    }
    if (revenue > 0) {
      chips.add(_badge(context, 'Box Office: ${_formatCurrency(revenue)}'));
    }

    if (tagline.isEmpty && chips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tagline.isNotEmpty) ...[
            Text(
              '"$tagline"',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: context.highlightColor.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (chips.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: chips,
            ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, String text, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isHighlight
            ? context.primaryColor.withValues(alpha: 0.16)
            : context.highlightColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isHighlight
              ? context.primaryColor
              : context.highlightColor.withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isHighlight ? context.primaryColor : context.highlightColor,
        ),
      ),
    );
  }
}
