import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sort_provider.dart';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const capacite = 10;
  final Map<String, int> _demandes = {}; // demande par matière

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

    Future<void> _trier(SortProvider sort, int demande) async {
    // 1. Vérifier les règles AVANT de demander confirmation
    if (!sort.isRunning) return _message('La machine est arrêtée.');
    final categorie = sort.selectedCategory;
    if (categorie == null) return _message('Sélectionnez une catégorie.');

    // 2. Confirmation si l'option est activée dans Réglages
    if (sort.confirmationEnabled) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirmer le tri ?'),
          content: Text('Voulez-vous trier un objet de catégorie « $categorie » ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Trier'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return; // Annuler : rien ne change
    }

    // 3. Le code d'origine, inchangé
    final erreur = sort.sort();
    if (erreur != null) return _message(erreur);

    final c = sort.selectedCategory!;
    final n = sort.countOf(c);
    if (n == demande) {
      _message('Demande de $demande produits ($c) terminée !');
    } else if (n % capacite == 0) {
      final p = n ~/ capacite;
      _message('Panier $p ($c) rempli, passage au panier ${p + 1}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sort = context.watch<SortProvider>();
    final cat = sort.selectedCategory;
    final demande = _demandes[cat] ?? 25;
    final fait = cat == null ? 0 : sort.countOf(cat);

    return Scaffold(
      appBar: AppBar(title: const Text('Simulation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: Text(sort.isRunning ? 'Machine en marche' : 'Machine arrêtée'),
            value: sort.isRunning,
            onChanged: (v) => v ? sort.startMachine() : sort.stopMachine(),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final c in SortProvider.categories)
                ChoiceChip(
                  label: Text(c),
                  selected: cat == c,
                  onSelected: (_) => sort.selectCategory(c),
                ),
            ],
          ),
          if (cat != null)
            TextFormField(
              key: ValueKey(cat),
              initialValue: '$demande',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Demande ($cat)'),
              onChanged: (v) =>
                  setState(() => _demandes[cat] = int.tryParse(v) ?? 0),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: cat != null && fait >= demande
                ? null
                : () => _trier(sort, demande),
            child: const Text('Trie'),
          ),
          const SizedBox(height: 16),
          Text('Total trié : ${sort.total}'),
          for (final c in SortProvider.categories)
            Text('$c : ${sort.countOf(c)}'),
          if (cat != null) ...[
            const SizedBox(height: 16),
            Text('Avancement : $fait / $demande'),
            for (var i = 0; i < (demande / capacite).ceil(); i++)
              _panier(i, cat, fait, demande),
          ],
        ],
      ),
    );
  }

  Widget _panier(int i, String cat, int fait, int demande) {
    final q = (fait - i * capacite).clamp(0, capacite);
    final etat = q == capacite
        ? 'Rempli'
        : q == 0
            ? 'En attente'
            : fait >= demande
                ? 'Terminé'
                : 'En cours';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.shopping_basket),
        title: Text('Panier ${i + 1} - $cat'),
        subtitle: LinearProgressIndicator(value: q / capacite),
        trailing: Text('$q/$capacite\n$etat', textAlign: TextAlign.end),
      ),
    );
  }
}