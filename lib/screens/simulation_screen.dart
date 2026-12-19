import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sort_provider.dart';

class SimulationScreen extends StatelessWidget {
  const SimulationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sort = context.watch<SortProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Simulation')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(sort.isRunning ? 'Machine en marche' : 'Machine arrêtée'),
              value: sort.isRunning,
              onChanged: (v) => v ? sort.startMachine() : sort.stopMachine(),
            ),
            const SizedBox(height: 16),
            const Text('Choisir une catégorie'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: SortProvider.categories.map((c) {
                return ChoiceChip(
                  label: Text(c),
                  selected: sort.selectedCategory == c,
                  onSelected: (_) => sort.selectCategory(c),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final error = sort.sort();
                  if (error != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(error)));
                  }
                },
                child: const Text('Trier'),
              ),
            ),
            const SizedBox(height: 16),
                        Text('Total trié : ${sort.total}'),
            const SizedBox(height: 8),
            ...SortProvider.categories.map(
              (c) => Text('$c : ${sort.countOf(c)}'),
            ),
          ],
        ),
      ),
    );
  }
}