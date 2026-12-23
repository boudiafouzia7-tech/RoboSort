# RoboSort : console de supervision d'une chaîne de tri

## Objectif

RoboSort est une application Flutter (front-end) qui simule la supervision d'une mini-chaîne de tri.

On démarre la machine virtuelle, on choisit une catégorie d'objet (Plastique, Métal ou Papier), puis on appuie sur **Trier**. L'application met à jour les compteurs, le total, le dernier objet trié et l'historique.

Toutes les données sont simulées et locales : aucun capteur, robot physique ou serveur n'est utilisé.

## Lancer le projet

Prérequis : le SDK Flutter installé.

```bash
git clone https://github.com/boudiafouzia7-tech/RoboSort.git
cd RoboSort
flutter pub get
flutter run -d chrome
```

Pour un téléphone ou un émulateur, remplacez `-d chrome` par l'identifiant de l'appareil affiché par `flutter devices`.

## Écrans

| Écran | Rôle |
|---|---|
| Splash | Engrenage d'ouverture : on le touche pour accéder à l'application |
| Dashboard | Statut Marche/Arrêt, compteurs par catégorie, total, dernier objet trié, 5 dernières opérations |
| Simulation | Choix d'une catégorie, bouton Trier, remplissage des paniers |
| Historique | Liste complète des opérations, avec date et heure |
| Réglages | Confirmation avant tri, apparence (mode, couleur, fond), réinitialisation des compteurs et de l'historique (avec dialogue de confirmation) |

## Données simulées et règles

- Catégories : Plastique, Métal, Papier.
- Au départ : machine arrêtée, compteurs à 0, historique vide.
- Une opération (`SortEvent`) contient un identifiant, une catégorie et une date/heure.
- Machine arrêtée : aucun tri n'est accepté.
- Sans catégorie choisie : aucune opération n'est enregistrée.
- Un tri valide ajoute exactement 1 au compteur de la catégorie choisie.
- Total = Plastique + Métal + Papier.

## Architecture (dossier `lib/`)

| Dossier | Contenu |
|---|---|
| `models/` | `SortEvent` |
| `providers/` | `SortProvider` (état partagé via Provider et `notifyListeners()`), `SettingsProvider` (préférences) |
| `screens/` | Les écrans de l'application |
| `widgets/` | Composants réutilisables |
| `theme/` | Couleurs, styles, fond à engrenages |
| `main.dart` | Point d'entrée |

## Répartition des contributions

| Membre | Partie | Fichiers principaux |
|---|---|---|
| BATAL FIRDAOUS | Dashboard et supervision | `dashboard_screen.dart` |
| SARSAR OUMAIMA | Simulation | `simulation_screen.dart` |
| FAYZA BOUGHANDOULA | Historique et modèle | `history_screen.dart`, `sort_event.dart` |
| FOUZIA BOUDIA | Architecture, navigation et Réglages | `main.dart`, `home_shell.dart`, `settings_screen.dart` |