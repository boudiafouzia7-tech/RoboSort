import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'simulation_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    SimulationScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  static const _labels = ['Dashboard', 'Simulation', 'Historique', 'Réglages'];
  static const _icons = [
    Icons.home_outlined,
    Icons.play_arrow_outlined,
    Icons.history,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(index: _index, children: _screens);

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 900) {
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (var i = 0; i < _labels.length; i++)
                NavigationDestination(icon: Icon(_icons[i]), label: _labels[i]),
            ],
          ),
        );
      }
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(
              index: _index,
              labels: _labels,
              icons: _icons,
              onSelect: (i) => setState(() => _index = i),
            ),
            Expanded(child: body),
          ],
        ),
      );
    });
  }
}

class _Sidebar extends StatelessWidget {
  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onSelect;

  const _Sidebar({
    required this.index,
    required this.labels,
    required this.icons,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<SettingsProvider>().accent;

    return Container(
      width: 250,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.recycling, size: 38, color: accent),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RoboSort',
                          style: TextStyle(
                              color: AppColors.onDark,
                              fontSize: 20,
                              fontWeight: FontWeight.w700)),
                      Text('Smart Sorting, Smarter Future.',
                          style: TextStyle(
                              color: AppColors.onDarkMuted, fontSize: 10)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: index == i ? accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onSelect(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Icon(icons[i], color: AppColors.onDark),
                            const SizedBox(width: 14),
                            Text(labels[i],
                                style: const TextStyle(
                                    color: AppColors.onDark, fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              Center(
                child: Icon(Icons.smart_toy_outlined,
                    size: 90, color: accent.withAlpha(200)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}