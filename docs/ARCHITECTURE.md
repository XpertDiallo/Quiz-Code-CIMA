# Architecture technique

## Vue générale

L’application est construite avec Flutter et suit une séparation simple :

- `assets/data/questions.json` : banque normalisée et immuable ;
- `assets/audio` : trois effets WAV originaux utilisables hors ligne ;
- `lib/core/sound_service.dart` : lecture et arrêt isolés des effets audio ;
- `lib/models` : questions, réglages, résultats et progression ;
- `lib/data` : chargement et sélection des questions ;
- `lib/state` : moteur de partie et état persistant ;
- `lib/screens` : écrans et parcours utilisateur ;
- `lib/widgets` : composants visuels réutilisables ;
- `tool/import_questions.dart` : transformation reproductible des dix JSON sources ;
- `tool/generate_sounds.dart` : génération reproductible des sons WAV originaux ;
- `test` : tests de données, logique, persistance et interface.

## Données offline

La banque de 707 questions est chargée depuis un asset JSON. Sa taille ne justifie pas une base SQL et son caractère immuable rend ce choix plus fiable. Les données utilisateur de faible volume sont sérialisées dans `SharedPreferences` :

- XP, niveau et CIMA Coins ;
- statistiques globales et par question ;
- séries quotidiennes et défi du jour ;
- badges, thèmes et réglages ;
- vingt dernières parties.

Aucune permission Internet n’est déclarée dans l’APK.

Les effets courts sont lus par deux lecteurs séparés : un lecteur de retour bonne/mauvaise réponse et un lecteur réservé au décompte. Le second est arrêté dès qu’une réponse est donnée, au changement de question et à la fermeture de l’écran. Toute erreur audio est absorbée afin de ne jamais interrompre une partie.

## Tirage des questions

Pour une partie ordinaire :

1. filtrage par livre si nécessaire ;
2. séparation entre questions jamais vues et déjà vues ;
3. mélange aléatoire de chaque groupe ;
4. sélection des questions jamais vues en priorité ;
5. mélange indépendant des quatre réponses.

Il n’y a jamais de doublon dans une même session.

## Jackpot

Les questions sont ordonnées par un indice de complexité déterministe fondé sur la longueur de l’énoncé, des options, de la justification et la présence de valeurs numériques. La banque est découpée en quinze quantiles ; une question aléatoire est tirée dans chaque quantile. Cela produit une progression sans modifier le contenu juridique.

Une seizième question de réserve est préparée pour le joker Passer mais n’augmente pas le nombre de niveaux.

## Récompenses

La logique de récompense est centralisée dans `AppState.recordGame`. Les résultats du moteur sont enregistrés une seule fois à la fin d’une partie. Les récompenses n’ont aucune valeur monétaire.

## Évolutions possibles

Une V2 online pourra ajouter authentification, synchronisation et duel sans modifier le moteur solo. Les duels devront utiliser un serveur autoritaire ; les scores locaux ne devront jamais attribuer une récompense réelle.
