import 'package:flutter/material.dart';

typedef RouteBuilder = Widget Function(BuildContext);

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final Map<String, RouteBuilder> _routes = {};

  static void register(String name, RouteBuilder builder) {
    _routes[name] = builder;
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = _routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(
        builder: (context) => builder(context),
        settings: settings,
      );
    }

    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text('Page not found')),
      ),
      settings: settings,
    );
  }

  static void dispose() {}
}
