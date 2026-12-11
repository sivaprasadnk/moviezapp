import 'package:flutter/material.dart';
import 'package:moviezapp/model/movie.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/string.extensions.dart';
import 'package:moviezapp/utils/reminder.service.dart';
import 'package:moviezapp/views/common/custom.cache.image.dart';
import 'package:moviezapp/views/common/section.title.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/movie.details.screen.dart';
import 'package:moviezapp/views/web/details/movie.details.screen.web.dart';

class ReleaseRemindersDialog extends StatefulWidget {
  const ReleaseRemindersDialog({
    super.key,
    required this.isWeb,
  });

  final bool isWeb;

  static Future<void> show(BuildContext context, {required bool isWeb}) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => ReleaseRemindersDialog(isWeb: isWeb),
    );
  }

  @override
  State<ReleaseRemindersDialog> createState() => _ReleaseRemindersDialogState();
}

class _ReleaseRemindersDialogState extends State<ReleaseRemindersDialog> {
  List<ReleaseReminderItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await ReleaseReminderService.getReminders();
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _remove(ReleaseReminderItem item) async {
    await ReleaseReminderService.toggleReminder(
      movieId: item.movieId,
      title: item.title,
      releaseDate: item.releaseDate,
      posterPath: item.posterPath,
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.bgColor,
      title: const SectionTitle(title: 'Release Reminders'),
      content: SizedBox(
        width: widget.isWeb ? 420 : context.width * 0.85,
        child: _loading
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : _items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'No upcoming release reminders set yet.\nOpen any Upcoming Movie and tap "Remind Me" to get notified on release day!',
                      style: TextStyle(fontSize: 13.5, color: Colors.grey),
                    ),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 380),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: item.posterPath.isNotEmpty
                              ? CustomCacheImage(
                                  imageUrl: item.posterPath,
                                  width: 44,
                                  height: 64,
                                  borderRadius: 6,
                                  cacheKey: 'reminder_${item.movieId}',
                                )
                              : const Icon(Icons.movie),
                          title: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            'Releases: ${item.releaseDate.contains("-") ? item.releaseDate.formatedDateString : item.releaseDate}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: IconButton(
                            tooltip: 'Cancel reminder',
                            icon: const Icon(
                              Icons.notifications_off_outlined,
                              color: Colors.red,
                            ),
                            onPressed: () => _remove(item),
                          ),
                          onTap: () {
                            context.pop();
                            final movieStub = Movie(
                              title: item.title,
                              id: item.movieId,
                              backdropPath: item.posterPath,
                              posterPath: item.posterPath,
                              genreIdList: const [],
                              voteAverage: 0,
                              movieType: MovieType.upcoming,
                              releaseDate: item.releaseDate,
                            );
                            context.moviesProvider.updateMovie(movieStub);
                            if (widget.isWeb) {
                              Navigator.pushNamed(
                                context,
                                MovieDetailsScreenWeb.routeName
                                    .getRouteWithId(item.movieId),
                              );
                            } else {
                              Navigator.pushNamed(
                                context,
                                MovieDetailsScreen.routeName,
                                arguments: item.movieId,
                              );
                            }
                          },
                        );
                      },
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
  }
}
