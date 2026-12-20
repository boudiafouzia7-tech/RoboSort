import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sort_event.dart';
import '../providers/sort_provider.dart';
import '../widgets/event_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const String _allFilter = 'Toutes';
  String _selectedCategory = _allFilter;

  Future<void> _confirmClearHistory(
    BuildContext context,
    SortProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Vider l'historique"),
        content: const Text(
          "Supprimer tous les événements de tri ? Les compteurs resteront inchangés.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Vider'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      provider.clearHistory();
      if (!context.mounted) return;
      setState(() => _selectedCategory = _allFilter);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Historique vidé.')),
      );
    }
  }

  void _showEventDetails(BuildContext context, SortEvent event) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(event.categoryIcon, color: event.categoryColor),
                const SizedBox(width: 10),
                Text(
                  'Événement #${event.id}',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Catégorie : ${event.categoryLabel}'),
            const SizedBox(height: 4),
            Text('Horodatage : ${event.formattedTimestamp}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SortProvider>();

    final List<SortEvent> sortedEvents = List<SortEvent>.from(provider.history)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final filterOptions = <String>[
      _allFilter,
      ...SortProvider.categories,
      ...sortedEvents
          .map((e) => e.category)
          .where((c) => !SortProvider.categories.contains(c)),
    ];

    final filteredEvents = _selectedCategory == _allFilter
        ? sortedEvents
        : sortedEvents.where((e) => e.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: "Vider l'historique",
            icon: const Icon(Icons.delete_outline),
            onPressed: provider.history.isEmpty
                ? null
                : () => _confirmClearHistory(context, provider),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = filterOptions[index];
                final selected = option == _selectedCategory;
                return ChoiceChip(
                  label: Text(option),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = option),
                );
              },
            ),
          ),
          Expanded(
            child: filteredEvents.isEmpty
                ? const Center(
                    child: Text(
                      'Aucun événement de tri pour le moment.',
                      style: TextStyle(color: Color(0xFF475569)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filteredEvents.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      return EventTile(
                        event: event,
                        onTap: () => _showEventDetails(context, event),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}