import 'package:flutter/material.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';

class AppRoutes {
  static const login = '/login';
  static const home = '/home';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case home:
        final args = settings.arguments as Map<String, dynamic>?; // userId, userName...
        return MaterialPageRoute(builder: (_) => HomePage(
          userId: args?['userId'],
          userName: args?['userName'],
        ));
      default:
        return MaterialPageRoute(builder: (_) => const LoginPage());
    }
  }
}