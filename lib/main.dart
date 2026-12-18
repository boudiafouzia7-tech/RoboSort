import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sort_provider.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'theme/gear_background.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SortProvider(),
      child: const RoboSortApp(),
    ),
  );
}

class RoboSortApp extends StatelessWidget {
  const RoboSortApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoboSort',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // Fond à engrenages partagé par TOUS les écrans.
      builder: (context, child) =>
          GearBackground(child: child ?? const SizedBox.shrink()),
      home: const SplashScreen(child: HomeShell()),
    );
  }
}