import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/home_screen.dart';
import '../screens/difficulty_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/result_screen.dart';
import '../screens/profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String difficulty = '/difficulty';
  static const String quiz = '/quiz';
  static const String result = '/result';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      auth: (context) => const AuthScreen(),
      home: (context) => const HomeScreen(),
      difficulty: (context) => const DifficultyScreen(),
      quiz: (context) => const QuizScreen(),
      result: (context) => const ResultScreen(),
      profile: (context) => const ProfileScreen(),
    };
  }
}
