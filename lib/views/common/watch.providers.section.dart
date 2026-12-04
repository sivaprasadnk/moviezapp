import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.watch.provider.dart';
import 'package:moviezapp/model/watch.provider.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/common/custom.cache.image.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:url_launcher/url_launcher.dart';

class WatchProvidersSection extends StatelessWidget {
  const WatchProvidersSection({
    super.key,
    required this.provider,
    this.regionName,
    this.isWeb = false,
  });

  final MovieWatchProvider? provider;
  final String? regionName;
  final bool isWeb;

  Future<void> _openWatchLink(BuildContext context) async {
    final rawLink = provider?.link?.trim() ?? '';
    if (rawLink.isEmpty) return;
    final uri = Uri.tryParse(rawLink);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        context.showSnackbar('Cannot launch Url !');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final watchData = provider;
    if (watchData == null || !watchData.hasAnyProviders) {
      return const SizedBox.shrink();
    }

    final categories = watchData.categories;
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    final hasLink = (watchData.link?.trim() ?? '').isNotEmpty;
    final regionLabel = (regionName?.trim() ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Where to Watch'),
        const SizedBox(height: 14),
        Padding(
          padding: EdgeInsets.only(right: isWeb ? 0 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < categories.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                _CategoryGroup(
                  category: categories[i],
                  onTapProvider:
                      hasLink ? () => _openWatchLink(context) : null,
                ),
              ],
              const SizedBox(height: 10),
              Text(
                regionLabel.isNotEmpty
                    ? 'Region: $regionLabel • Powered by JustWatch'
                    : 'Powered by JustWatch',
                style: TextStyle(
                  fontSize: 11,
                  color: context.highlightColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryGroup extends StatelessWidget {
  const _CategoryGroup({
    required this.category,
    this.onTapProvider,
  });

  final WatchProviderCategory category;
  final VoidCallback? onTapProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: context.primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            category.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: context.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: category.providers
              .map(
                (item) => _ProviderChip(
                  item: item,
                  onTap: onTapProvider,
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _ProviderChip extends StatelessWidget {
  const _ProviderChip({
    required this.item,
    this.onTap,
  });

  final WatchProvider item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final logoUrl = item.logoPath ?? '';
    final name = item.providerName ?? '';

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.highlightColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.highlightColor.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (logoUrl.isNotEmpty)
            CustomCacheImage(
              imageUrl: logoUrl,
              height: 32,
              width: 32,
              borderRadius: 7,
              cacheKey: 'ott_${item.providerId}_$name',
            )
          else
            Icon(
              Icons.play_circle_outline,
              size: 28,
              color: context.primaryColor,
            ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return chip;
    }

    return GestureDetector(
      onTap: onTap,
      child: chip,
    ).addMousePointer;
  }
}
