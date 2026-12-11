import 'package:flutter/material.dart';
import 'package:moviezapp/model/images.model.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/common/custom.cache.image.dart';
import 'package:moviezapp/views/common/section.title.dart';

class MediaGallerySection extends StatefulWidget {
  const MediaGallerySection({
    super.key,
    required this.images,
    required this.mediaTitle,
  });

  final MediaImagesModel images;
  final String mediaTitle;

  @override
  State<MediaGallerySection> createState() => _MediaGallerySectionState();
}

class _MediaGallerySectionState extends State<MediaGallerySection> {
  bool _showPosters = false;

  @override
  void initState() {
    super.initState();
    if (widget.images.backdrops.isEmpty && widget.images.posters.isNotEmpty) {
      _showPosters = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.images.hasAny) return const SizedBox.shrink();

    final hasBackdrops = widget.images.backdrops.isNotEmpty;
    final hasPosters = widget.images.posters.isNotEmpty;
    final activeList =
        _showPosters ? widget.images.posters : widget.images.backdrops;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            const SectionTitle(title: 'Gallery'),
            if (hasBackdrops && hasPosters) ...[
              ChoiceChip(
                label: Text('Stills (${widget.images.backdrops.length})'),
                selected: !_showPosters,
                selectedColor: context.primaryColor,
                labelStyle: TextStyle(
                  fontSize: 12,
                  color: !_showPosters ? Colors.white : context.highlightColor,
                ),
                onSelected: (_) => setState(() => _showPosters = false),
              ),
              ChoiceChip(
                label: Text('Posters (${widget.images.posters.length})'),
                selected: _showPosters,
                selectedColor: context.primaryColor,
                labelStyle: TextStyle(
                  fontSize: 12,
                  color: _showPosters ? Colors.white : context.highlightColor,
                ),
                onSelected: (_) => setState(() => _showPosters = true),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: _showPosters ? 190 : 145,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: activeList.length > 25 ? 25 : activeList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final img = activeList[index];
              final itemWidth = _showPosters ? 126.0 : 250.0;
              final itemHeight = _showPosters ? 190.0 : 145.0;
              return GestureDetector(
                onTap: () {
                  _openFullscreenGallery(context, activeList, index);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      CustomCacheImage(
                        imageUrl: img.previewUrl,
                        height: itemHeight,
                        width: itemWidth,
                        borderRadius: 10,
                        cacheKey: 'gallery_${img.filePath}',
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.zoom_out_map,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ).addMousePointer;
            },
          ),
        ),
      ],
    );
  }

  void _openFullscreenGallery(
    BuildContext context,
    List<ImageModel> images,
    int initialIndex,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FullscreenGalleryViewer(
          images: images,
          initialIndex: initialIndex,
          title: widget.mediaTitle,
        ),
      ),
    );
  }
}

class _FullscreenGalleryViewer extends StatefulWidget {
  const _FullscreenGalleryViewer({
    required this.images,
    required this.initialIndex,
    required this.title,
  });

  final List<ImageModel> images;
  final int initialIndex;
  final String title;

  @override
  State<_FullscreenGalleryViewer> createState() =>
      _FullscreenGalleryViewerState();
}

class _FullscreenGalleryViewerState extends State<_FullscreenGalleryViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${widget.title} (${_currentIndex + 1}/${widget.images.length})',
          style: const TextStyle(fontSize: 15),
        ),
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, index) {
              final img = widget.images[index];
              return InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Image.network(
                    img.originalUrl.isNotEmpty
                        ? img.originalUrl
                        : img.previewUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.red),
                      );
                    },
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image,
                      color: Colors.white54,
                      size: 48,
                    ),
                  ),
                ),
              );
            },
          ),
          if (_currentIndex > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                },
                icon: const CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.chevron_left, color: Colors.white),
                ),
              ),
            ),
          if (_currentIndex < widget.images.length - 1)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                },
                icon: const CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.chevron_right, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
