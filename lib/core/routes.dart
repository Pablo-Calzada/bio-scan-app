import 'package:flutter/material.dart';

// Auth
import '../features/auth/login_page.dart' as auth;
import '../features/auth/register_page.dart' as auth;
import '../features/auth/recover_password_page.dart' as auth;

// Home (prefijo NO choca con AppRoutes.home)
import '../features/home/home_page.dart' as home_page;

// Nutrition
import '../features/nutrition/form_page.dart' as nutrition;

// Pets
import '../features/pets/my_pets_page.dart' as pets;

// Store
import '../features/store/catalog_page.dart' as store;
import '../features/store/cart_page.dart' as store;
import '../features/store/payment_page.dart' as store;

// Other
import '../features/settings/settings_page.dart' as settings_page;
import '../features/support/support_page.dart' as support_page;
import '../features/vet/analisis_vet_page.dart' as vet;

class AppRoutes {
  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String recoverPassword = '/recover-password';

  // Home
  static const String home = '/home';

  // Nutrition
  static const String nutritionForm = '/nutrition/form';

  // Pets
  static const String myPets = '/pets/my';

  // Store
  static const String catalog = '/store/catalog';
  static const String cart = '/store/cart';
  static const String payment = '/store/payment';

  // Other
  static const String settings = '/settings';
  static const String support = '/support';
  static const String vetAnalysis = '/vet/analysis';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    final routeName = routeSettings.name ?? AppRoutes.login;

    switch (routeName) {
      // ---------- AUTH ----------
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const auth.LoginPage());

      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const auth.RegisterPage());

      case AppRoutes.recoverPassword:
        return MaterialPageRoute(builder: (_) => const auth.RecoverPasswordPage());

      // ---------- HOME ----------
      case AppRoutes.home:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => home_page.HomePage(
            userId: args?['userId'],
            userName: args?['userName'],
          ),
        );

      // ---------- NUTRITION ----------
      case AppRoutes.nutritionForm:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => nutrition.FormularioPage(
            userId: args?['userId'],
            userName: args?['userName'],
          ),
        );

      // ---------- PETS ----------
      case AppRoutes.myPets:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final userId = args?['userId'];
        final userName = args?['userName'];

        if (userId == null) {
          return MaterialPageRoute(builder: (_) => const auth.LoginPage());
        }

        return MaterialPageRoute(
          builder: (_) => pets.MyPetsPage(
            userId: userId,
            userName: userName,
          ),
        );

      // ---------- STORE ----------
      case AppRoutes.catalog:
        return MaterialPageRoute(builder: (_) => const store.CatalogPage());

      case AppRoutes.cart:
        return MaterialPageRoute(builder: (_) => const store.CartPage());

      case AppRoutes.payment:
        return MaterialPageRoute(builder: (_) => const store.PaymentPage());

      // ---------- OTHER ----------
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const settings_page.SettingsPage());

      case AppRoutes.support:
        return MaterialPageRoute(builder: (_) => const support_page.SupportPage());

      case AppRoutes.vetAnalysis:
        return MaterialPageRoute(builder: (_) => const vet.AnalisisVetPage());

      // ---------- DEFAULT ----------
      default:
        return MaterialPageRoute(builder: (_) => const auth.LoginPage());
    }
  }
}