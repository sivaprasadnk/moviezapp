import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:double_tap_to_exit/double_tap_to_exit.dart';
import 'package:flutter/material.dart';
import 'package:moviezapp/provider/app.provider.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/mobile/bottom.nav.bar.dart';
import 'package:moviezapp/views/mobile/home/page/bookmarks/bookmarks.dart';
import 'package:moviezapp/views/mobile/home/page/discover/discover.screen.dart';
import 'package:moviezapp/views/mobile/home/page/movie.list/movie.list.screen.dart';
import 'package:moviezapp/views/mobile/home/page/profile/profile.screen.dart';
import 'package:moviezapp/views/mobile/home/page/search/search.screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class HomeScreenMobile extends StatefulWidget {
  const HomeScreenMobile({super.key});
  static const routeName = '/homeMobile';

  @override
  State<HomeScreenMobile> createState() => _HomeScreenMobileState();
}

class _HomeScreenMobileState extends State<HomeScreenMobile> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isNoNetworkDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      updateData();
      checkNetwork();
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> checkNetwork() async {
    final connectivity = Connectivity();
    final initial = await connectivity.checkConnectivity();
    if (!mounted) return;
    _handleConnectivity(initial, isInitial: true);

    _connectivitySub = connectivity.onConnectivityChanged.listen((results) {
      if (!mounted) return;
      _handleConnectivity(results);
    });
  }

  void _handleConnectivity(
    List<ConnectivityResult> results, {
    bool isInitial = false,
  }) {
    final isOffline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (isOffline) {
      if (!_isNoNetworkDialogOpen) {
        noNetworkDialog();
      }
      return;
    }

    if (_isNoNetworkDialogOpen && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isNoNetworkDialogOpen = false;
    }

    if (!isInitial &&
        (context.moviesProvider.moviesList.isEmpty ||
            context.moviesProvider.updateData)) {
      updateData();
    }
  }

  void updateData() {
    if (!mounted) return;
    if (context.moviesProvider.updateData) {
      Future.wait([
        context.moviesProvider.getMovieGenres(),
        context.moviesProvider.getTVGenres(),
        context.moviesProvider.getMoviesList(),
      ]);
    }
    setVersion();
    context.appProvider.updatedSelectedIndex(0);
  }

  Future<void> noNetworkDialog() async {
    if (!mounted || _isNoNetworkDialogOpen) return;
    _isNoNetworkDialogOpen = true;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return PopScope(
          canPop: false,
          child: const AlertDialog(
            title: Text('No internet connection !'),
            content: Text(
              "Make sure wifi or cellular data is turned on and then try again!",
            ),
          ),
        );
      },
    );
    _isNoNetworkDialogOpen = false;
  }

  Future<void> setVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = packageInfo.version;
    String buildNumber = packageInfo.buildNumber;
    if (mounted) {
      context.appProvider.updateVersion('$version.$buildNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DoubleTapToExit(
      child: SafeArea(
        child: Scaffold(
          extendBodyBehindAppBar: true,
          bottomNavigationBar: const BottomNavBar(),
          body: Consumer<AppProvider>(
            builder: (_, provider, __) {
              switch (provider.selectedIndex) {
                case 0:
                  return const MovieListScreen();
                case 1:
                  return const DiscoverScreenMobile();
                case 2:
                  return const SearchScreen();
                case 3:
                  return const BookmarkScreen();
                case 4:
                  return const ProfileScreen();
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
