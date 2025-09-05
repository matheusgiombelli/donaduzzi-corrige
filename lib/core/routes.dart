import 'package:flutter/cupertino.dart';
import '../pages/login_page.dart';
import '../pages/tabs_scaffold.dart';

class AppRoutes {
  static const login = '/login';
  static const tabs = '/tabs';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return CupertinoPageRoute(builder: (_) => const LoginPage());
      case tabs:
        return CupertinoPageRoute(builder: (_) => const TabsScaffold());
      default:
        return CupertinoPageRoute(
          builder: (_) => const LoginPage(),
        );
    }
  }
}