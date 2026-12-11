import 'package:flutter/material.dart';
import 'package:moviezapp/config/dynamic.link.dart';
import 'package:moviezapp/model/movie.complete.details.model.dart';
import 'package:moviezapp/model/movie.details.dart';
import 'package:moviezapp/model/tv.show.details.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/repo/user/user.repo.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/string.extensions.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/utils/reminder.service.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/common/social.media.links.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class BookMarkButton extends StatefulWidget {
  const BookMarkButton({
    super.key,
    this.completeDetails,
    required this.width,
    required this.isBookmarked,
    this.isMovie = true,
    this.tvShow,
  });

  final MovieCompleteDetailsModel? completeDetails;
  final TvShowDetails? tvShow;
  final double width;
  final bool isBookmarked;
  final bool isMovie;

  @override
  State<BookMarkButton> createState() => _BookMarkButtonState();
}

class _BookMarkButtonState extends State<BookMarkButton> {
  Map<MediaListType, bool> _membership = {
    MediaListType.favourites: false,
    MediaListType.watchlist: false,
    MediaListType.watched: false,
  };
  bool _hasReminder = false;

  int get _mediaId =>
      widget.isMovie ? widget.completeDetails!.movie.id : widget.tvShow!.id;

  String get _mediaTitle => widget.isMovie
      ? widget.completeDetails!.movie.title
      : widget.tvShow!.name;

  String get _releaseDate => widget.isMovie
      ? widget.completeDetails!.movie.releaseDate
      : widget.tvShow!.releaseDate;

  String get _tagline => widget.isMovie
      ? widget.completeDetails!.movie.tagline
      : widget.tvShow!.tagline;

  @override
  void initState() {
    super.initState();
    _membership[MediaListType.favourites] = widget.isBookmarked;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshStatus());
  }

  Future<void> _refreshStatus() async {
    if (!mounted) return;
    final isGuest = context.isGuestUser;
    if (widget.isMovie && widget.completeDetails != null) {
      final map = await context.userProvider.getMovieListMembership(
        _mediaId,
        isGuest: isGuest,
      );
      final reminder = await ReleaseReminderService.hasReminder(_mediaId);
      if (mounted) {
        setState(() {
          _membership = map;
          _hasReminder = reminder;
        });
      }
    } else if (!widget.isMovie && widget.tvShow != null) {
      final map = await context.userProvider.getShowListMembership(
        _mediaId,
        isGuest: isGuest,
      );
      if (mounted) {
        setState(() {
          _membership = map;
        });
      }
    }
  }

  Future<void> _toggleList(MediaListType type) async {
    bool nowInList = false;
    if (widget.isMovie && widget.completeDetails != null) {
      nowInList = await context.userProvider.toggleMovieInList(
        widget.completeDetails!.movie,
        type,
        context,
      );
    } else if (!widget.isMovie && widget.tvShow != null) {
      nowInList = await context.userProvider.toggleTvShowInList(
        widget.tvShow!,
        type,
        context,
      );
    }
    if (mounted) {
      setState(() {
        _membership[type] = nowInList;
      });
    }
  }

  Future<void> _toggleReminder() async {
    if (!widget.isMovie || widget.completeDetails == null) return;
    final movie = widget.completeDetails!.movie;
    final scheduled = await ReleaseReminderService.toggleReminder(
      movieId: movie.id,
      title: movie.title,
      releaseDate: movie.releaseDate,
      posterPath: movie.posterPath,
    );
    if (!mounted) return;
    setState(() {
      _hasReminder = scheduled;
    });
    if (scheduled) {
      context.showInfoToast(
        'Release reminder set for ${movie.title} (${movie.releaseDate})!',
      );
    } else {
      context.showInfoToast('Release reminder removed for ${movie.title}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobileApp;
    final topPadding = isMobile ? 6.0 : 120.0;
    final showRemindMe =
        widget.isMovie && ReleaseReminderService.isUpcomingDate(_releaseDate);

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 10 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isMobile
              ? context.bgColor.withValues(alpha: 0.94)
              : Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.primaryColor.withValues(alpha: 0.35),
          ),
          boxShadow: isMobile
              ? const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionPill(
                icon: (_membership[MediaListType.favourites] ?? false)
                    ? Icons.favorite
                    : Icons.favorite_border,
                label: 'Fav',
                active: _membership[MediaListType.favourites] ?? false,
                activeColor: Colors.red,
                isMobile: isMobile,
                onTap: () => _toggleList(MediaListType.favourites),
              ),
              const SizedBox(width: 8),
              _ActionPill(
                icon: (_membership[MediaListType.watchlist] ?? false)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                label: 'Watchlist',
                active: _membership[MediaListType.watchlist] ?? false,
                activeColor: Colors.amber.shade700,
                isMobile: isMobile,
                onTap: () => _toggleList(MediaListType.watchlist),
              ),
              const SizedBox(width: 8),
              _ActionPill(
                icon: (_membership[MediaListType.watched] ?? false)
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                label: 'Watched',
                active: _membership[MediaListType.watched] ?? false,
                activeColor: Colors.green.shade600,
                isMobile: isMobile,
                onTap: () => _toggleList(MediaListType.watched),
              ),
              if (showRemindMe) ...[
                const SizedBox(width: 8),
                _ActionPill(
                  icon: _hasReminder
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                  label: _hasReminder ? 'Reminded' : 'Remind Me',
                  active: _hasReminder,
                  activeColor: Colors.deepOrange,
                  isMobile: isMobile,
                  onTap: _toggleReminder,
                ),
              ],
              const SizedBox(width: 8),
              _ActionPill(
                icon: Icons.share_outlined,
                label: 'Share',
                active: false,
                activeColor: context.primaryColor,
                isMobile: isMobile,
                onTap: () {
                  ShareHelper.shareMedia(
                    context: context,
                    id: _mediaId,
                    title: _mediaTitle,
                    isMovie: widget.isMovie,
                    tagline: _tagline,
                  );
                },
              ),
              const SizedBox(width: 8),
              _ActionPill(
                icon: Icons.info_outline,
                label: 'Info',
                active: false,
                activeColor: context.primaryColor,
                isMobile: isMobile,
                onTap: () {
                  if (widget.isMovie && widget.completeDetails != null) {
                    showMovieDetailsDialog(
                      widget.completeDetails!.movie,
                      context,
                    );
                  } else if (!widget.isMovie && widget.tvShow != null) {
                    showTvDetailsDialog(widget.tvShow!, context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showMovieDetailsDialog(
      MovieDetails movie, BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) {
        return AlertDialog(
          backgroundColor: context.bgColor,
          title: const Column(
            children: [
              SectionTitle(title: 'More details'),
              Divider(indent: 0, endIndent: 0),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (movie.status.isNotEmpty)
                    _infoRow(context, 'Status', movie.status),
                  if (movie.certification.isNotEmpty)
                    _infoRow(context, 'Certification', movie.certification),
                  if (movie.releaseDate.isNotEmpty &&
                      movie.releaseDate.contains('-'))
                    _infoRow(
                      context,
                      'Release Date',
                      movie.releaseDate.formatedDateString,
                    ),
                  if (movie.language.isNotEmpty)
                    _infoRow(context, 'Language', movie.language),
                  if (movie.budget > 0)
                    _infoRow(context, 'Budget', '\$${movie.budget}'),
                  if (movie.revenue > 0)
                    _infoRow(context, 'Box Office', '\$${movie.revenue}'),
                  if (movie.homepage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.tryParse(movie.homepage);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      child: Text(
                        movie.homepage,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: context.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Consumer<MoviesProvider>(
                    builder: (_, provider, __) {
                      final social = provider.socialMediaModel;
                      return social.isLoading
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'External Links:',
                                  style: TextStyle(
                                    color: context.highlightColor
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SocialMediaLinks(
                                  model: social,
                                  isMobile: true,
                                ),
                              ],
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                'Close',
                style: TextStyle(color: context.highlightColor),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> showTvDetailsDialog(
      TvShowDetails show, BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) {
        return AlertDialog(
          backgroundColor: context.bgColor,
          title: const Column(
            children: [
              SectionTitle(title: 'Series Details'),
              Divider(indent: 0, endIndent: 0),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (show.status.isNotEmpty)
                    _infoRow(context, 'Status', show.status),
                  if (show.certification.isNotEmpty)
                    _infoRow(context, 'Content Rating', show.certification),
                  if (show.releaseDate.isNotEmpty &&
                      show.releaseDate.contains('-'))
                    _infoRow(
                      context,
                      'First Air Date',
                      show.releaseDate.formatedDateString,
                    ),
                  if (show.numberOfSeasons > 0)
                    _infoRow(
                        context, 'Seasons', show.numberOfSeasons.toString()),
                  if (show.numberOfEpisodes > 0)
                    _infoRow(
                        context, 'Episodes', show.numberOfEpisodes.toString()),
                  if (show.language.isNotEmpty)
                    _infoRow(context, 'Language', show.language),
                  if (show.homepage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.tryParse(show.homepage);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      child: Text(
                        show.homepage,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: context.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Consumer<MoviesProvider>(
                    builder: (_, provider, __) {
                      final social = provider.socialMediaModel;
                      return social.isLoading
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'External Links:',
                                  style: TextStyle(
                                    color: context.highlightColor
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SocialMediaLinks(
                                  model: social,
                                  isMobile: true,
                                ),
                              ],
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                'Close',
                style: TextStyle(color: context.highlightColor),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: TextStyle(
            color: context.highlightColor.withValues(alpha: 0.65),
            fontSize: 14,
          ),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: context.highlightColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.isMobile,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final bool isMobile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active
        ? Colors.white
        : (isMobile ? context.highlightColor : Colors.white);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? activeColor
              : (isMobile
                  ? context.highlightColor.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.14)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    ).addMousePointer;
  }
}
