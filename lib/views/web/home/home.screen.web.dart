import 'package:flutter/material.dart';
import 'package:moviezapp/provider/movies.provider.dart';
import 'package:moviezapp/repo/app/app.repo.dart';
import 'package:moviezapp/utils/dialogs.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/utils/extensions/widget.extensions.dart';
import 'package:moviezapp/views/web/discover/discover.screen.web.dart';
import 'package:moviezapp/views/web/home/widgets/carousal/carousal.web.dart';
import 'package:moviezapp/views/web/home/widgets/copyright.text.dart';
import 'package:moviezapp/views/web/home/widgets/section/movie.section.web.dart';
import 'package:moviezapp/views/web/home/widgets/section/search.container.dart';
import 'package:moviezapp/views/web/home/widgets/section/tv.show.section.web.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class HomeScreenWeb extends StatefulWidget {
  const HomeScreenWeb({
    super.key,
    this.isMobileWeb = false,
    this.isChromeApp = false,
  });

  final bool isMobileWeb;
  final bool isChromeApp;

  static const routeName = '/home';
  @override
  State<HomeScreenWeb> createState() => _HomeScreenWebState();
}

class _HomeScreenWebState extends State<HomeScreenWeb> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      context.appProvider.updateMobileApp(false);

      Future.wait([
        context.moviesProvider.getMovieGenres(),
        context.moviesProvider.getTVGenres(),
        context.moviesProvider.getMoviesList(),
      ]);
      context.appProvider.updatedSelectedIndex(0);
      context.appProvider.updateMobileWeb(widget.isMobileWeb);
    });

    super.initState();
  }

  Future<void> checkAndUpdate() async {
    PackageInfo.fromPlatform().then((packageInfo) {
      var currentVersion = int.parse(packageInfo.buildNumber);
      if (mounted) {
        AppRepo.getVersionFromDb().then((version) {
          var versionFromWeb = int.parse(version);
          if (versionFromWeb > currentVersion && mounted) {
            Dialogs.showUpdateAvailableDialog(context);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              margin: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              width: double.infinity,
              height: 54,
              color: context.primaryColor,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const SearchContainer(),
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        DiscoverScreenWeb.routeName,
                      );
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.explore, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text(
                            'Discover & OTT Filters',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).addMousePointer,
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const CarousalWeb(),
            const SizedBox(height: 20),
            Consumer<MoviesProvider>(
              builder: (_, provider, __) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: provider.selectedContentType == Content.movie
                      ? MovieSectionWeb(isMobileWeb: widget.isMobileWeb)
                      : TvShowSectionWeb(isMobileWeb: widget.isMobileWeb),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
              child: const CopyrightText(),
            ),
          ],
        ),
      ),
    );
  }
}
