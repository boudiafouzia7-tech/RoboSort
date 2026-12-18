import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sort_provider.dart';
import 'screens/home_shell.dart';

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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E56)),
      ),
      home: const HomeShell(),
    );
  }
}