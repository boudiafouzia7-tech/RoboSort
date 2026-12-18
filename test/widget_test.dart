import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:robosort/main.dart';
import 'package:robosort/providers/sort_provider.dart';

void main() {
  testWidgets('RoboSort affiche la navigation à 4 onglets', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SortProvider(),
        child: const RoboSortApp(),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Simulation'), findsWidgets);
    expect(find.text('Historique'), findsWidgets);
    expect(find.text('Réglages'), findsWidgets);
  });
}