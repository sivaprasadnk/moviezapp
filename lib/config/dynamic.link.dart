import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/string.constants.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static String buildMovieDeepLink(int movieId) {
    final base = kWebsiteLink.endsWith('/')
        ? kWebsiteLink.substring(0, kWebsiteLink.length - 1)
        : kWebsiteLink;
    return '$base/#/movie/?id=$movieId';
  }

  static String buildTvShowDeepLink(int tvShowId) {
    final base = kWebsiteLink.endsWith('/')
        ? kWebsiteLink.substring(0, kWebsiteLink.length - 1)
        : kWebsiteLink;
    return '$base/#/tvshow/?id=$tvShowId';
  }

  static Future<void> shareMedia({
    required BuildContext context,
    required int id,
    required String title,
    required bool isMovie,
    String? tagline,
  }) async {
    final url =
        isMovie ? buildMovieDeepLink(id) : buildTvShowDeepLink(id);
    final mediaLabel = isMovie ? 'movie' : 'TV series';
    final extra =
        (tagline != null && tagline.trim().isNotEmpty) ? '\n"$tagline"' : '';
    final message = 'Check out the $mediaLabel "$title" on MoviezApp!$extra\n$url';

    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: url));
      if (context.mounted) {
        context.showInfoToast('Share link copied to clipboard!');
      }
      try {
        await SharePlus.instance.share(
          ShareParams(
            text: message,
            title: title,
          ),
        );
      } catch (_) {
        // Clipboard copy already succeeded as primary Web UX.
      }
      return;
    }

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: message,
          title: title,
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: url));
      if (context.mounted) {
        context.showInfoToast('Share link copied to clipboard!');
      }
    }
  }
}
