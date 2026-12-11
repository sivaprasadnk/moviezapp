import 'package:flutter/material.dart';
import 'package:moviezapp/config/error.details.widget.dart';
import 'package:moviezapp/config/generate.route.dart';
import 'package:moviezapp/config/routes.dart';
import 'package:moviezapp/provider/app.provider.dart';
import 'package:moviezapp/provider/providers.dart';
import 'package:moviezapp/views/mobile.web.screen.dart';
import 'package:moviezapp/views/web/home/home.screen.web.dart';
import 'package:provider/provider.dart';

class WebApp extends StatelessWidget {
  const WebApp({
    super.key,
    this.isMobileWeb = false,
  });

  final bool isMobileWeb;

  String _resolveInitialRoute() {
    final defaultRoute =
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    if (defaultRoute.isNotEmpty && defaultRoute != '/') {
      return defaultRoute;
    }
    if (Uri.base.fragment.isNotEmpty && Uri.base.fragment != '/') {
      return Uri.base.fragment;
    }
    return HomeScreenWeb.routeName;
  }

  @override
  Widget build(BuildContext context) {
    return !isMobileWeb
        ? MultiProvider(
            providers: providers,
            child: Consumer<AppProvider>(
              builder: (_, provider, __) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'MoviezApp',
                  routes: routes,
                  onGenerateTitle: (context) => "MoviezApp",
                  onGenerateRoute: generateRoute,
                  initialRoute: _resolveInitialRoute(),
                  onUnknownRoute: (settings) {
                    return MaterialPageRoute(
                      builder: (_) =>
                          HomeScreenWeb(isMobileWeb: isMobileWeb),
                    );
                  },
                  theme: ThemeData(
                    primaryColor: Colors.red,
                    brightness: provider.selectedBrightness,
                  ),
                  builder: (context, widget) {
                    ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
                      return ErrorDetailsWidget(
                        errorDetails: errorDetails,
                        widget: widget!,
                      );
                    };
                    return widget!;
                  },
                );
              },
            ),
          )
        : MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MoviezApp',
            routes: routes,
            theme: ThemeData(
              primaryColor: Colors.red,
            ),
            builder: (context, child) {
              return const MobileWebScreen();
            },
            home: const MobileWebScreen(),
          );
  }
}
