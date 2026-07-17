# Maintenance de la banque QCM

## Sources

Les dix fichiers originaux sont conservés dans `assets/data/source`. Ils proviennent exclusivement du dossier `Banque de QCM CIMA 2019` fourni au projet.

Le fichier consommé par l’application est `assets/data/questions.json`.

## Régénérer la banque

Après modification contrôlée d’un fichier source :

```powershell
dart run tool/import_questions.dart
flutter test test/question_repository_test.dart
```

L’importateur :

- unifie les deux schémas JSON rencontrés ;
- crée des identifiants globaux stables ;
- convertit les réponses A–D en index ;
- vérifie le nombre déclaré dans chaque fichier ;
- rejette les options ou réponses invalides ;
- exige exactement 707 questions et 707 identifiants uniques.

## Règles éditoriales

- ne pas modifier un identifiant existant sans prévoir une migration de progression ;
- conserver exactement quatre options ;
- renseigner l’article, le titre, la justification et la bonne réponse ;
- exécuter toute la suite `flutter test` après une mise à jour ;
- faire valider juridiquement toute correction avant publication.

Une modification des sources n’actualise pas les applications déjà installées : il faut reconstruire et distribuer un nouvel APK signé avec la même clé.
