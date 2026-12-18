import 'package:flutter/foundation.dart';
import '../models/sort_event.dart';

class SortProvider extends ChangeNotifier {
  static const categories = ['Plastique', 'Métal', 'Papier'];

  bool _isRunning = false;
  String? _selectedCategory;
  bool _confirmationEnabled = false;
  final List<SortEvent> _history = [];

  bool get isRunning => _isRunning;
  String? get selectedCategory => _selectedCategory;
  bool get confirmationEnabled => _confirmationEnabled;
  List<SortEvent> get history => List.unmodifiable(_history);
  SortEvent? get lastEvent => _history.isEmpty ? null : _history.last;
  List<SortEvent> get lastFive => _history.reversed.take(5).toList();
  int get total => _history.length;

  int countOf(String category) =>
      _history.where((e) => e.category == category).length;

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
    _history.add(SortEvent(
      id: _history.length + 1,
      category: _selectedCategory!,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
    return null;
  }

  void reset() {
    _history.clear();
    notifyListeners();
  }
}