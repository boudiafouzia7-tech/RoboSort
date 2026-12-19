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