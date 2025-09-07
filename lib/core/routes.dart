import 'package:flutter/cupertino.dart';
import 'package:donaduzzi_corrige/features/login/pages/login_page.dart';
import '../core/widgets/tab_scaffold.dart'; // Updated import

class AppRoutes {
  static const login = '/login';
  static const tabs = '/tabs';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return CupertinoPageRoute(builder: (_) => const LoginPage());
      case tabs:
        return CupertinoPageRoute(builder: (_) => const AppNavBar()); // Updated to use AppNavBar
      default:
        return CupertinoPageRoute(
          builder: (_) => const LoginPage(),
        );
    }
  }
}