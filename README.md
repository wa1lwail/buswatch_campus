# BusWatch Campus

## 1. Présentation du projet

BusWatch Campus est une application mobile développée avec Flutter. Elle permet aux étudiants de consulter les lignes de bus, leurs arrêts et de partager des informations sur l'état des bus et leur niveau d'affluence.

L'objectif est de faciliter le suivi des transports et le partage d'informations entre les utilisateurs.

## 2. Fonctionnalités principales

- Consultation des lignes de bus.
- Affichage des détails d'une ligne.
- Consultation des arrêts associés à chaque ligne.
- Publication d'un signalement concernant un bus.
- Choix de l'état du bus :
    - PASSAGE
    - COMPLET
    - RETARD
    - PANNE
- Indication du niveau d'affluence :
    - 1 : Faible
    - 2 : Moyen
    - 3 : Élevé
- Protection anti-spam : limitation des signalements à un par ligne pendant deux minutes.

## 3. Technologies utilisées

- Flutter
- Dart
- SQLite
- sqflite
- sqflite_common_ffi_web (configuration pour le Web)

## 4. Architecture du projet

```text
lib/
├── data/
│   ├── bus_repository.dart
│   └── db_helper.dart
├── models/
│   ├── bus_line.dart
│   ├── bus_stop.dart
│   └── report.dart
├── screens/
│   ├── home_screen.dart
│   ├── line_detail_screen.dart
│   └── add_report_screen.dart
├── services/
│   └── anti_spam_service.dart
└── main.dart
```


## 5. Répartition des tâches

| Membre            | Partie | Responsabilités |
|-------------------|---|---|
| Wail Bartal       | P1 | Base de données SQLite, modèles, repository et calcul ETA |
| Douaa Elberouhi   | P2 | Interface d'accueil et détails des lignes |
| Ijlal Elhouloini  | P3 | Formulaire de signalement, service anti-spam et livrables |


## 6. Installation du projet

Cloner le dépôt :

```bash
git clone https://github.com/wa1lwail/buswatch_campus.git
```

Accéder au dossier :

```bash
cd buswatch_campus
```

Installer les dépendances :

```bash
flutter pub get
```

Lancer l'application :

```bash
flutter run
```

## 7. Exécution sur Chrome

Pour tester la version Web :

```bash
flutter run -d chrome
```

Pour tester la version de développement P3 avec la configuration SQLite Web :

```bash
dart run sqflite_common_ffi_web:setup
flutter run -d chrome -t lib/main_test.dart
```

## 8. Génération de l'APK

Pour générer la version Android Release :

```bash
flutter build apk --release
```

Le fichier APK sera disponible dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 9. Dépôt GitHub

Repository : https://github.com/wa1lwail/buswatch_campus

---

Projet réalisé dans le cadre du module de développement mobile avec Flutter.