# Rapport de tests — version 1.1.0

Date de validation : 17 juillet 2026.

## Contrôles de contenu

- 707 questions chargées ;
- 707 identifiants uniques ;
- 10 catégories : 9 livres et 1 complément ;
- quatre options par question ;
- index de réponse valide ;
- texte, justification et référence présents ;
- aucun doublon exact détecté dans les sources.

## Tests automatisés

La suite couvre :

- intégrité et sélection de la banque ;
- progression de difficulté du Jackpot ;
- barèmes classique et challenge ;
- jokers 50–50 et Passer ;
- palier garanti du Jackpot ;
- calcul des XP, CIMA Coins et badges ;
- restauration de la persistance locale ;
- démarrage de l’application avec le compte Invité ;
- réponse correcte, affichage de la justification et navigation vers la question suivante ;
- rendu des écrans au format 420 × 900 px sans débordement.
- alignement de 10/20/30 et de Libre/15/30/60 s à 360 px de large ;
- visibilité et zone tactile du bouton de lancement au-dessus de la barre système ;
- rendu des quatre cartes de la boutique sans débordement à 360 px ;
- présence et validité RIFF/WAVE des trois effets audio embarqués.

Commandes de validation :

```powershell
flutter analyze
flutter test --reporter expanded
```

Résultats : analyse statique sans anomalie et **17 tests sur 17 réussis**.

## Validation de l’APK

- compilation release réussie avec Flutter 3.44.4 ;
- signature APK Scheme v2 vérifiée ;
- certificat RSA 2048 bits valide jusqu’au 2 décembre 2053 ;
- package `com.quizcodecima.app` ;
- version `1.1.0` / code 2 ;
- Android minimal API 24 ;
- Android cible API 36 ;
- banque `questions.json` confirmée dans l’APK ;
- trois sons WAV confirmés dans l’APK ;
- aucune permission réseau ;
- SHA-256 : `D19D3F1AB3C4D5333BBE2DE6305AFFAC8B61DEBC4705D52696A8013BF967373B`.

## Test d’installation Android

Le même fichier APK livré a été installé sur un émulateur Android 15 x86_64 avec accélération matérielle. Les contrôles suivants ont réussi :

- mise à jour ADB de la version 1.0.0 vers la 1.1.0 : `Success` ;
- conservation de la date de première installation et de la progression locale (70 XP) ;
- lancement à froid de `com.quizcodecima.app/.MainActivity` : `Status: ok` ;
- processus actif et activité au premier plan ;
- écran d’accueil complet et compte Invité ;
- ouverture d’une partie rapide de 10 questions ;
- affichage d’un énoncé long et de quatre réponses sans débordement ;
- validation d’une bonne réponse, score `1` et message **Bonne réponse !** ;
- affichage de la justification et bouton **Question suivante** ;
- passage effectif de la question 1 à la question 2 ;
- parcours complet des 10 questions et affichage de l’écran de résultats ;
- retour à l’accueil ;
- arrêt forcé, redémarrage à froid et restauration confirmée des 70 XP ;
- affichage sur une ligne de 10/20/30 et Libre/15/30/60 s ;
- bouton or entièrement visible et sélectionnable au-dessus de la barre de navigation Android ;
- affichage complet des quatre thèmes, icônes, prix et actions d’achat ;
- lecture native confirmée du minuteur (5,12 s), du « hoooooo » (1,85 s) et des applaudissements (2,35 s) ;
- aucun `FATAL EXCEPTION`, `E/flutter` ou `Unhandled Exception` dans le journal du processus.

Un essai final sur un téléphone physique représentatif reste conseillé avant une diffusion publique de grande ampleur, notamment pour apprécier vibrations, fluidité et confort de lecture sur le matériel cible.
