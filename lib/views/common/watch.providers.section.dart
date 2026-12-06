import 'package:flutter/foundation.dart';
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
    this.title = '',
    this.regionName,
    this.regionCode,
    this.isWeb = false,
  });

  final MovieWatchProvider? provider;
  final String title;
  final String? regionName;
  final String? regionCode;
  final bool isWeb;

  Future<void> _launchTargetUrl(BuildContext context, String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return;

    try {
      bool launched = false;
      if (kIsWeb) {
        launched = await launchUrl(uri, webOnlyWindowName: '_blank');
      } else {
        launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          launched = await launchUrl(
            uri,
            mode: LaunchMode.platformDefault,
          );
        }
      }
      if (!launched && context.mounted) {
        context.showSnackbar('Cannot launch Url !');
      }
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

    final regionLabel = (regionName?.trim() ?? '');
    final fallbackLink = watchData.link;
    final justWatchLink = WatchProvider.justWatchUrl(
      title: title,
      regionCode: regionCode,
      fallbackTmdbLink: fallbackLink,
    );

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
                  onTapProvider: (item) {
                    final targetUrl = item.resolveWatchUrl(
                      title: title,
                      regionCode: regionCode,
                      fallbackTmdbLink: fallbackLink,
                    );
                    _launchTargetUrl(context, targetUrl);
                  },
                ),
              ],
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _launchTargetUrl(context, justWatchLink),
                child: Text(
                  regionLabel.isNotEmpty
                      ? 'Region: $regionLabel • Powered by JustWatch'
                      : 'Powered by JustWatch',
                  style: TextStyle(
                    fontSize: 11,
                    decoration: TextDecoration.underline,
                    color: context.highlightColor.withValues(alpha: 0.55),
                  ),
                ),
              ).addMousePointer,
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
    required this.onTapProvider,
  });

  final WatchProviderCategory category;
  final ValueChanged<WatchProvider> onTapProvider;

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
                  onTap: () => onTapProvider(item),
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
    required this.onTap,
  });

  final WatchProvider item;
  final VoidCallback onTap;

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

    return GestureDetector(
      onTap: onTap,
      child: chip,
    ).addMousePointer;
  }
}
