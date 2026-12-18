import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Statut Marche/Arrêt + bouton Démarrer/Arrêter.
/// L'engrenage tourne quand la machine est en marche.
class MachineStatusChip extends StatefulWidget {
  final bool isRunning;
  final VoidCallback onToggle;

  const MachineStatusChip({
    super.key,
    required this.isRunning,
    required this.onToggle,
  });

  @override
  State<MachineStatusChip> createState() => _MachineStatusChipState();
}

class _MachineStatusChipState extends State<MachineStatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isRunning) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant MachineStatusChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!widget.isRunning) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = widget.isRunning;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          RotationTransition(
            turns: _spin,
            child: Icon(
              Icons.settings,
              size: 44,
              color: running ? AppColors.accent : const Color(0xFF8A9AA8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  running ? 'Machine en marche' : 'Machine à l’arrêt',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  running ? 'Prête à trier' : 'En attente de démarrage',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              // Bleu vif si démarrée, bleu marine sinon (comme la maquette).
              backgroundColor: running ? AppColors.accent : AppColors.accentDark,
              foregroundColor: Colors.white,
            ),
            onPressed: widget.onToggle,
            child: Text(running ? 'Arrêter' : 'Démarrer'),
          ),
        ],
      ),
    );
  }
}