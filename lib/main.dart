import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RubicsNiBenApp());
}

class RubicsNiBenApp extends StatefulWidget {
  const RubicsNiBenApp({super.key});

  @override
  State<RubicsNiBenApp> createState() => _RubicsNiBenAppState();
}

class _RubicsNiBenAppState extends State<RubicsNiBenApp> {
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rubics ni Ben',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(
        isDarkMode: _isDarkMode,
        onThemeChanged: (val) => setState(() => _isDarkMode = val),
      ),
    );
  }
}
