
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sort_event.dart';
import '../providers/sort_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/counter_card.dart';
import '../widgets/machine_status_chip.dart';

// Couleurs et icônes, dans l'ordre de SortProvider.categories
// (Plastique, Métal, Papier).
const _catColors = [Color(0xFF4C9BD6), Color(0xFF7C8A96), Color(0xFF8DBBE0)];
const _catIcons = [Icons.local_drink, Icons.build, Icons.description];

Color _colorAt(int i) => i >= 0 && i < _catColors.length ? _catColors[i] : Colors.grey;
IconData _iconAt(int i) =>
    i >= 0 && i < _catIcons.length ? _catIcons[i] : Icons.help_outline;

String _time(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}

/// Personne 1 — Écran Dashboard & Supervision.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SortProvider>();
    final cats = SortProvider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.settings, color: AppColors.onDarkMuted),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RoboSort',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onDark)),
                Text('Supervision de la chaîne de tri',
                    style: TextStyle(fontSize: 12, color: AppColors.onDarkMuted)),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                MachineStatusChip(
                  isRunning: state.isRunning,
                  onToggle: state.isRunning ? state.stopMachine : state.startMachine,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < cats.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: CounterCard(
                          label: cats[i],
                          value: state.countOf(cats[i]),
                          icon: _iconAt(i),
                          color: _colorAt(i),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                _TotalCard(
                  total: state.total,
                  parts: [
                    for (var i = 0; i < cats.length; i++)
                      (state.countOf(cats[i]), _colorAt(i)),
                  ],
                ),
                const SizedBox(height: 10),
                _LastSortedCard(last: state.lastEvent),
                const SizedBox(height: 14),
                const Text(
                  '5 dernières opérations',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onDark),
                ),
                const SizedBox(height: 8),
                _RecentList(events: state.lastFive),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Total + fine barre de répartition par matière.
class _TotalCard extends StatelessWidget {
  final int total;
  final List<(int, Color)> parts;

  const _TotalCard({required this.total, required this.parts});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Total d’objets triés', style: TextStyle(fontSize: 14)),
              ),
              Text(
                '$total',
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: Color.fromARGB(255, 2, 15, 26)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              width: double.infinity,
              child: total == 0
                  ? const ColoredBox(color: Color(0xFFC9D6E2))
                  : Row(
                      children: [
                        for (final p in parts)
                          if (p.$1 > 0)
                            Expanded(flex: p.$1, child: ColoredBox(color: p.$2)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LastSortedCard extends StatelessWidget {
  final SortEvent? last;

  const _LastSortedCard({required this.last});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.history, color: AppColors.accent),
        title: const Text('Dernier objet trié', style: TextStyle(fontSize: 14)),
        subtitle: Text(
          last == null
              ? 'Aucun objet trié'
              : '${last!.category} • n°${last!.id} à ${_time(last!.timestamp)}',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  final List<SortEvent> events;

  const _RecentList({required this.events});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: events.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(14),
              child: Text('Aucune opération pour le moment.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
            )
          : Column(
              children: [
                for (var i = 0; i < events.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: Color(0xFFC9D6E2)),
                  _EventRow(event: events[i]),
                ],
              ],
            ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final SortEvent event;

  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final i = SortProvider.categories.indexOf(event.category);
    return ListTile(
      dense: true,
      leading: Icon(Icons.settings, size: 20, color: _colorAt(i)),
      title: Text(event.category),
      trailing: Text(
        'n°${event.id} • ${_time(event.timestamp)}',
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
      ),
    );
  }
}