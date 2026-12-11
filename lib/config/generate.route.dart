import 'package:flutter/material.dart';
import 'package:moviezapp/utils/extensions/string.extensions.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/movie.details.screen.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/details/tv.show.details.screen.dart';
import 'package:moviezapp/views/web/bookmark/bookmark.screen.web.dart';
import 'package:moviezapp/views/web/details/movie.details.screen.web.dart';
import 'package:moviezapp/views/web/details/tvshow.details.screen.web.dart';
import 'package:moviezapp/views/web/discover/discover.screen.web.dart';
import 'package:moviezapp/views/web/home/home.screen.web.dart';
import 'package:moviezapp/views/web/search/search.screen.web.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  var routingData = (settings.name ?? HomeScreenWeb.routeName).getRoutingData;
  switch (routingData.route) {
    case HomeScreenWeb.routeName:
      return _getPageRoute(const HomeScreenWeb(), settings);
    case MovieDetailsScreen.routeName:
      return _getPageRoute(const MovieDetailsScreen(), settings);
    case TvShowDetailsScreen.routeName:
      return _getPageRoute(const TvShowDetailsScreen(), settings);
    case MovieDetailsScreenWeb.routeName:
      return _getPageRoute(const MovieDetailsScreenWeb(), settings);
    case TvShowDetailsScreenWeb.routeName:
      return _getPageRoute(const TvShowDetailsScreenWeb(), settings);
    case SearchScreenWeb.routeName:
      return _getPageRoute(const SearchScreenWeb(), settings);
    case BookmarkScreenWeb.routeName:
      return _getPageRoute(const BookmarkScreenWeb(), settings);
    case DiscoverScreenWeb.routeName:
      return _getPageRoute(const DiscoverScreenWeb(), settings);
    default:
      return _getPageRoute(const HomeScreenWeb(), settings);
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return _FadeRoute(
    child: child,
    routeName: settings.name ?? HomeScreenWeb.routeName,
    arguments: settings.arguments,
  );
}

class _FadeRoute extends PageRouteBuilder {
  final Widget child;
  final String routeName;
  _FadeRoute({
    required this.child,
    required this.routeName,
    Object? arguments,
  }) : super(
          settings: RouteSettings(name: routeName, arguments: arguments),
          pageBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) =>
              child,
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) =>
              FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
}
