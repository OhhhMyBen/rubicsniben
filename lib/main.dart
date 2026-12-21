import 'package:flutter/material.dart';
import 'models/app_settings.dart';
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
  final AppSettings _settings = AppSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Rubics ni Ben',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: _settings.themeMode,
          home: SplashScreen(settings: _settings),
        );
      },
    );
  }
}
