import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sort_provider.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsProvider();
  await settings.load();

  final sort = SortProvider()
    ..setConfirmationEnabled(settings.confirmationEnabled);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sort),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const RoboSortApp(),
    ),
  );
}

class RoboSortApp extends StatelessWidget {
  const RoboSortApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final base = AppTheme.theme;

    return MaterialApp(
      title: 'RoboSort',
      debugShowCheckedModeBanner: false,
      // On garde le thème de votre collègue et on change uniquement
      // la couleur principale choisie dans les Réglages.
      theme: base.copyWith(
        colorScheme: base.colorScheme.copyWith(primary: settings.accent),
      ),
      // Fond partagé par TOUS les écrans (Engrenages par défaut).
      builder: (context, child) =>
          AppBackground(child: child ?? const SizedBox.shrink()),
      home: const SplashScreen(child: HomeShell()),
    );
  }
}