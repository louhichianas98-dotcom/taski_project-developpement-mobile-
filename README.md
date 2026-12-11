<<<<<<< HEAD
# taski_project

A new Flutter project.by anas et rayen
=======
# TASKI

TASKI est une application mobile de gestion de tâches développée avec **Flutter**. Elle permet de créer, consulter, modifier, terminer ou supprimer des tâches selon différentes catégories et niveaux de priorité.

L’interface est entièrement adaptative et propose une navigation fluide avec Material 3.

## Fonctionnalités

- Ajouter une nouvelle tâche
- Modifier une tâche existante
- Ajouter une description et un lien optionnel
- Choisir une catégorie :
  - Études
  - Travail
  - Personnel
  - Courses
  - Santé
- Définir une priorité : basse, moyenne ou haute
- Ajouter une date et une heure d’échéance
- Suivre les tâches en retard grâce à un indicateur de temps
- Filtrer les tâches :
  - Toutes
  - À faire
  - Terminées
  - En retard
- Marquer une tâche comme terminée ou la rouvrir
- Supprimer une tâche par balayage ou appui long
- Annuler une suppression depuis le message SnackBar
- Partager une tâche par e-mail
- Ouvrir un lien associé depuis l’application

## Aperçu de l’interface

L’application comprend :

- Un tableau de bord avec le nombre total de tâches, le nombre de tâches terminées et la progression
- Des cartes de tâches avec catégorie, échéance, priorité et statut
- Une bannière illustrée pour chaque catégorie
- Un écran détaillé présentant toutes les informations d’une tâche
- Un formulaire de création et de modification
- Une illustration dédiée lorsque aucune tâche ne correspond au filtre

Les ressources graphiques sont disponibles dans [assets/images](/C:/developpement%20mobile/projet%20dev%20mobile/taski_project/assets/images).

## Technologies utilisées

- Flutter
- Dart
- Material 3
- `url_launcher` pour ouvrir les liens et les applications de messagerie
- Assets locaux pour les illustrations

## Structure du projet

```text
lib/
├── main.dart                   # Initialisation de l’application et du thème
├── models/
│   └── task.dart               # Modèle Task, catégories, priorités et fonctions
├── screens/
│   ├── home_screen.dart        # Tableau de bord et filtres
│   ├── add_edit_task_screen.dart
│   └── task_detail_screen.dart
└── widgets/
    ├── category_banner.dart
    ├── category_selector.dart
    ├── empty_state.dart
    ├── priority_selector.dart
    └── task_card.dart
```

## Prérequis

- Flutter SDK récent compatible avec Dart `^3.8.0`
- Un appareil Android/iOS ou un émulateur
- Pour Android : Android Studio et les outils SDK Android
- Pour le développement web ou bureau : les outils nécessaires à la plateforme ciblée

Vérifier l’installation avec :

```bash
flutter doctor
```

## Installation et lancement

1. Cloner le dépôt :

```bash
git clone https://github.com/louhichianas98-dotcom/taski_project-developpement-mobile-.git
cd taski_project
```

2. Installer les dépendances :

```bash
flutter pub get
```

3. Vérifier les appareils disponibles :

```bash
flutter devices
```

4. Lancer l’application :

```bash
flutter run
```

Pour lancer directement sur une plateforme spécifique :

```bash
flutter run -d chrome
flutter run -d windows
flutter run -d android
```

## Commandes utiles

Analyser le code :

```bash
flutter analyze
```

Formater les fichiers Dart :

```bash
dart format lib
```

Construire une application Android :

```bash
flutter build apk
```

Construire une application Android App Bundle :

```bash
flutter build appbundle
```

## Stockage des données

Les tâches sont actuellement stockées **en mémoire** pendant l’exécution de l’application. L’application initialise une liste de tâches d’exemple au démarrage.

Les données ne sont donc pas encore conservées après la fermeture complète de l’application. Pour ajouter une persistance locale, il faudra utiliser une solution comme `shared_preferences`, `Hive` ou SQLite.

## Qualité du code

Les règles du projet sont définies dans [analysis_options.yaml](analysis_options.yaml) à partir de `flutter_lints`.

## Plateformes

Le projet contient les configurations Flutter pour Android, iOS, web, Windows, macOS et Linux.
>>>>>>> 9835adeaa421faa4c1f2b9ab929939b8e4bd25ca
