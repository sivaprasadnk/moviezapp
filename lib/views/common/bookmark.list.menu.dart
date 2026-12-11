import 'package:flutter/material.dart';
import 'package:moviezapp/utils/dialogs.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/mobile/home/page/profile/bookmark.list.screen.dart';
import 'package:moviezapp/views/mobile/home/page/profile/widgets/profile.menu.card.dart';
import 'package:moviezapp/views/web/bookmark/bookmark.screen.web.dart';

class BookmarkListMenu extends StatefulWidget {
  const BookmarkListMenu({super.key});

  @override
  State<BookmarkListMenu> createState() => _BookmarkListMenuState();
}

class _BookmarkListMenuState extends State<BookmarkListMenu> {
  int count = 0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if (!context.isChromeApp) {
        count = await context.userProvider
            .getBookmarksCount(isGuest: context.isGuestUser);
        if (mounted) {
          setState(() {});
        }
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileMenuCard(
      title: 'My Lists (Favs / Watchlist)',
      icon: Icons.bookmarks,
      isCountItem: true,
      count: count,
      isImplemented: true,
      onTap: () async {
        if (context.isChromeApp) {
          context.showErrorToast('Use website / app to view saved lists!');
          return;
        }
        Dialogs.showLoader(context: context);
        await context.userProvider
            .loadAllSavedLists(isGuest: context.isGuestUser);
        if (!context.mounted) return;
        context.pop();
        if (context.isMobileApp) {
          Navigator.pushNamed(context, BookmarkListScreen.routeName);
        } else {
          Navigator.pushNamed(context, BookmarkScreenWeb.routeName);
        }
      },
    );
  }
}
