import 'package:flutter/material.dart';

class SortEvent {
  final int id;
  final String category;
  final DateTime timestamp;

  const SortEvent({
    required this.id,
    required this.category,
    required this.timestamp,
  });

  String get normalizedCategory => category.trim().toLowerCase();

  String get categoryLabel {
    switch (normalizedCategory) {
      case 'plastic':
      case 'plastique':
        return 'Plastique';
      case 'metal':
      case 'métal':
        return 'Métal';
      case 'paper':
      case 'papier':
        return 'Papier';
      case 'glass':
      case 'verre':
        return 'Verre';
      default:
        if (category.isEmpty) return 'Inconnu';
        return category[0].toUpperCase() + category.substring(1);
    }
  }

  IconData get categoryIcon {
    switch (normalizedCategory) {
      case 'plastic':
      case 'plastique':
        return Icons.local_drink_outlined;
      case 'metal':
      case 'métal':
        return Icons.settings_outlined;
      case 'paper':
      case 'papier':
        return Icons.description_outlined;
      case 'glass':
      case 'verre':
        return Icons.wine_bar_outlined;
      default:
        return Icons.recycling_outlined;
    }
  }

  Color get categoryColor {
    switch (normalizedCategory) {
      case 'plastic':
      case 'plastique':
        return const Color(0xFF2563EB);
      case 'metal':
      case 'métal':
        return const Color(0xFF475569);
      case 'paper':
      case 'papier':
        return const Color(0xFF0D9488);
      case 'glass':
      case 'verre':
        return const Color(0xFF0284C7);
      default:
        return const Color(0xFF64748B);
    }
  }

  String get formattedTimestamp {
    final local = timestamp.toLocal();
    final twoDigitMonth = local.month.toString().padLeft(2, '0');
    final twoDigitDay = local.day.toString().padLeft(2, '0');
    final twoDigitHour = local.hour.toString().padLeft(2, '0');
    final twoDigitMinute = local.minute.toString().padLeft(2, '0');
    return '$twoDigitDay/$twoDigitMonth/${local.year} • $twoDigitHour:$twoDigitMinute';
  }
}