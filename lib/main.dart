import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'core/constants.dart';
import 'core/database.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  darkModeNotifier.value = prefs.getBool('dark_mode') ?? false;
  currencyNotifier.value = prefs.getString('currency_symbol') ?? 'Rs. ';

  FinanceRepository.instance;

  runApp(const PennyWiseApp());
}

class PennyWiseApp extends StatelessWidget {
  final bool? isLoggedIn;

  const PennyWiseApp({
    super.key,
    this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDark, child) {
        return MaterialApp(
          title: 'PennyWise',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: PWColors.forest,
              primary: PWColors.forest,
              secondary: PWColors.sage,
              surface: PWColors.paper,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor:
            PWColors.cream.withOpacity(0.3),
            cardColor: PWColors.paper,
            cardTheme: const CardThemeData(
              color: PWColors.paper,
              elevation: 2,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: PWColors.forest,
              foregroundColor: PWColors.paper,
              elevation: 0,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: PWColors.forest,
              primary: PWColors.sage,
              secondary: PWColors.sage,
              surface: PWColors.darkSurface,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: PWColors.darkBackground,
            cardColor: PWColors.darkSurface,
            cardTheme: const CardThemeData(
              color: PWColors.darkSurface,
              elevation: 2,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: PWColors.darkSurface,
              foregroundColor: PWColors.paper,
              elevation: 0,
            ),
          ),

          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasData) {
                return const MainShell();
              }

              return const WelcomeScreen();
            },
          ),
        );
      },
    );
  }
}

class EkezaPennyWiseApp extends PennyWiseApp {
  const EkezaPennyWiseApp({
    super.key,
    super.isLoggedIn,
  });
}