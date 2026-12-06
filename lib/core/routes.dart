import 'package:flutter/material.dart';

import '../screens/exchange_screen.dart';
import '../screens/game_screen.dart';
import '../screens/level_result_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

/// Именованные маршруты приложения AKTAUVEND.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String game = '/game';
  static const String levelResult = '/level-result';
  static const String exchange = '/exchange';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case main:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case exchange:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ExchangeScreen(),
        );
      case game:
        final levelId = (settings.arguments as int?) ?? 1;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => GameScreen(levelId: levelId),
        );
      case levelResult:
        final args = settings.arguments as LevelResultArgs;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => LevelResultScreen(args: args),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
    }
  }
}
