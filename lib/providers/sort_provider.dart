import 'package:flutter/foundation.dart';
import '../models/sort_event.dart';

class SortProvider extends ChangeNotifier {
  static const categories = ['Plastique', 'Métal', 'Papier','inconnu'];

  bool _isRunning = false;
  String? _selectedCategory;
  bool _confirmationEnabled = true;
  final List<SortEvent> _history = [];
  final Map<String, int> _counts = {
    for (final c in categories) c: 0,
  };

  bool get isRunning => _isRunning;
  String? get selectedCategory => _selectedCategory;
  bool get confirmationEnabled => _confirmationEnabled;
  List<SortEvent> get history => List.unmodifiable(_history);
  SortEvent? get lastEvent => _history.isEmpty ? null : _history.last;
  List<SortEvent> get lastFive => _history.reversed.take(5).toList();
  int get total => _counts.values.fold(0, (a, b) => a + b);

  int countOf(String category) => _counts[category] ?? 0;

  void startMachine() {
    _isRunning = true;
    notifyListeners();
  }

  void stopMachine() {
    _isRunning = false;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setConfirmationEnabled(bool value) {
    _confirmationEnabled = value;
    notifyListeners();
  }

  /// Retourne null si le tri a réussi, sinon le message d'erreur.
  String? sort() {
    if (!_isRunning) return 'La machine est arrêtée.';
    if (_selectedCategory == null) return 'Sélectionnez une catégorie.';
    final category = _selectedCategory!;
    _history.add(SortEvent(
      id: _history.length + 1,
      category: category,
      timestamp: DateTime.now(),
    ));
    _counts[category] = countOf(category) + 1;
    notifyListeners();
    return null;
  }

  /// Remet les compteurs à zéro, sans toucher à l'historique.
  void resetCounters() {
    for (final c in categories) {
      _counts[c] = 0;
    }
    notifyListeners();
  }

  /// Vide l'historique, sans toucher aux compteurs.
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  /// Compteurs ET historique (réinitialisation complète du cahier des charges).
  void reset() {
    _history.clear();
    for (final c in categories) {
      _counts[c] = 0;
    }
    notifyListeners();
  }
}