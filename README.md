# Quiz Code CIMA

Application Android de quiz consacrée au Code CIMA des Assurances 2019. La V1 fonctionne entièrement hors connexion avec un compte local **Invité** et embarque exclusivement la banque QCM fournie au projet.

## Installer l’application

Le livrable Android porte le nom `Quiz-Code-CIMA-v1.1.0.apk`. Il est distribué séparément du code source et peut être installé directement par-dessus la version 1.0.0 sans perdre la progression.

1. Copier l’APK sur un smartphone Android 7.0 ou plus récent.
2. Ouvrir le fichier depuis le gestionnaire de fichiers.
3. Autoriser temporairement l’installation d’applications provenant de cette source si Android le demande.
4. Appuyer sur **Installer**, puis ouvrir **Quiz Code CIMA**.

Voir le [guide d’installation détaillé](docs/INSTALLATION.md) en cas de difficulté.

Captures de la version 1.1.0 installée sur Android 15 : [accueil](docs/screenshots/accueil-v110-android15.png), [configuration et bouton or](docs/screenshots/configuration-v110-android15.png), [boutique de thèmes](docs/screenshots/boutique-themes-v110-android15.png) et [bonne réponse](docs/screenshots/question-correcte-v110-android15.png).

## Fonctionnalités de la V1

- 707 questions : les 9 livres du Code CIMA et 30 questions transversales ;
- fonctionnement offline, sans permission Internet ;
- compte local Invité avec nom modifiable ;
- tirage aléatoire sans doublon dans une session et priorité aux questions jamais vues ;
- mélange aléatoire des quatre réponses ;
- parties ordinaires de 10, 20 ou 30 questions ;
- sélection d’un livre ou de tout le Code ;
- barème classique `+1/0` ou challenge `+1/-1/0` ;
- chrono désactivé, 15, 30 ou 60 secondes ;
- jokers 50–50 et Passer ;
- Million Jackpot de 15 niveaux, 45 secondes par question et paliers 5/10 ;
- correction immédiate, justification et référence de l’article ;
- XP, niveaux, CIMA Coins, défi quotidien et séries de jours ;
- 10 badges, quatre thèmes visuels illustrés et boutique virtuelle responsive ;
- statistiques globales, par livre et historique des parties ;
- applaudissements en cas de bonne réponse, réaction « hoooooo » en cas d’erreur et alerte sonore pendant les cinq dernières secondes ;
- mode sombre, sons et vibrations désactivables ;
- sauvegarde automatique de la progression sur l’appareil.

Les CIMA Coins, récompenses et le Jackpot sont exclusivement virtuels et n’ont aucune valeur monétaire.

## Documentation

- [Guide utilisateur](docs/GUIDE_UTILISATEUR.md)
- [Installation et vérification de l’APK](docs/INSTALLATION.md)
- [Architecture technique](docs/ARCHITECTURE.md)
- [Maintenance de la banque QCM](docs/MAINTENANCE_QCM.md)
- [Rapport de tests](docs/RAPPORT_TESTS.md)
- [Confidentialité et données locales](docs/CONFIDENTIALITE.md)

## Développement

Prérequis utilisés pour la livraison : Flutter 3.44.4, Dart 3.12.2, Android SDK 36 et Java 21.

```powershell
flutter pub get
dart run tool/import_questions.dart
dart run tool/generate_sounds.dart
flutter analyze
flutter test
flutter build apk --release
```

L’APK de compilation se trouve alors dans `build/app/outputs/flutter-apk/app-release.apk`.

## Signature Android

La version livrée est signée par la clé `android/quiz-code-cima-release.jks`. Les fichiers `android/quiz-code-cima-release.jks` et `android/key.properties` doivent être sauvegardés dans un emplacement sécurisé : toutes les futures mises à jour installées par-dessus cette V1 devront utiliser la même clé.

- Identifiant Android : `com.quizcodecima.app`
- Version : `1.1.0+2`
- Android minimal : API 24 / Android 7.0

La livraison a également été installée et parcourue avec succès sur un émulateur Android 15.
