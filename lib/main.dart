import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/auth_provider.dart';
import 'providers/quiz_provider.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Wrap Firebase initialization in a try-catch block.
  // This allows the application to compile and run without immediate crashes
  // if the firebase config files (google-services.json or GoogleService-Info.plist)
  // have not yet been added to the platform folders.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('------------------------------------------------------------');
    debugPrint('WARNING: Firebase Core initialization failed!');
    debugPrint('Ensure you have added google-services.json (Android) or');
    debugPrint('GoogleService-Info.plist (iOS) to connect to your project.');
    debugPrint('Error: $e');
    debugPrint('------------------------------------------------------------');
  }

  runApp(const TechQuizApp());
}

class TechQuizApp extends StatelessWidget {
  const TechQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<QuizProvider>(
          create: (_) => QuizProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'TechQuiz AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.routes,
      ),
    );
  }
}
