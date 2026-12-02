import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
import 'services/local_storage_service.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeService.loadTheme();

  runApp(const RestaurantApp());
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Меню ресторану',
          themeMode: currentTheme,

          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF795548),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFFFFBF8),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF795548),
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF795548),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF181513),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF3E302B),
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
            cardTheme: const CardThemeData(
              color: Color(0xFF292421),
            ),
          ),

          home: const StartScreen(),
        );
      },
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: LocalStorageService.isUserRegistered(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == true) {
          return const HomeScreen();
        }

        return const RegisterScreen();
      },
    );
  }
}