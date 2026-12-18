import 'package:flutter/material.dart';

/// Carte de compteur (Plastique, Métal, Papier) avec un engrenage en filigrane.
class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const CounterCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFD9E1E8)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            bottom: -16,
            child: Icon(
              Icons.settings,
              size: 72,
              color: const Color(0xFF4C9BD6).withAlpha(26),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 4),
                  Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF26323B),
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF697784)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}