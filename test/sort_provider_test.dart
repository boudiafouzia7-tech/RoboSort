import 'package:flutter_test/flutter_test.dart';
import 'package:robosort/providers/sort_provider.dart';

void main() {
  test('tri refusé si la machine est arrêtée', () {
    final p = SortProvider();
    p.selectCategory('Métal');
    expect(p.sort(), isNotNull);
    expect(p.total, 0);
  });

  test('tri refusé sans catégorie', () {
    final p = SortProvider();
    p.startMachine();
    expect(p.sort(), isNotNull);
    expect(p.total, 0);
  });

  test('un tri de Métal donne Métal=1 et Total=1', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Métal');
    expect(p.sort(), isNull);
    expect(p.countOf('Métal'), 1);
    expect(p.countOf('Plastique'), 0);
    expect(p.countOf('Papier'), 0);
    expect(p.total, 1);
  });

  test('Plastique x3 après Métal x1 donne Plastique=3 et Total=4', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Métal');
    p.sort();
    p.selectCategory('Plastique');
    for (var i = 0; i < 3; i++) {
      p.sort();
    }
    expect(p.countOf('Plastique'), 3);
    expect(p.total, 4);
  });

  test('lastFive garde 5 éléments, history en garde 7', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Papier');
    for (var i = 0; i < 7; i++) {
      p.sort();
    }
    expect(p.lastFive.length, 5);
    expect(p.history.length, 7);
  });

  test('reset remet tout à zéro', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Papier');
    p.sort();
    p.reset();
    expect(p.total, 0);
    expect(p.history, isEmpty);
  });

  test('reset ne modifie pas le réglage de confirmation', () {
    final p = SortProvider();
    p.setConfirmationEnabled(false);
    p.startMachine();
    p.selectCategory('Papier');
    p.sort();
    p.reset();
    expect(p.confirmationEnabled, false);
  });

  test('resetCounters garde l\'historique', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Métal');
    p.sort();
    p.resetCounters();
    expect(p.total, 0);
    expect(p.history.length, 1);
  });

  test('clearHistory garde les compteurs', () {
    final p = SortProvider();
    p.startMachine();
    p.selectCategory('Métal');
    p.sort();
    p.clearHistory();
    expect(p.history, isEmpty);
    expect(p.countOf('Métal'), 1);
  });
}