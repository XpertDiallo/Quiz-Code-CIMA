# Installation de l’APK

## Prérequis

- smartphone ou tablette sous Android 7.0 minimum ;
- environ 100 Mo d’espace libre pour l’installation ;
- fichier `Quiz-Code-CIMA-v1.1.0.apk` copié sur l’appareil.

## Installation directe

1. Télécharger ou copier l’APK sur le smartphone.
2. Ouvrir **Fichiers**, **Mes fichiers** ou le gestionnaire de téléchargements.
3. Appuyer sur `Quiz-Code-CIMA-v1.1.0.apk`.
4. Si Android bloque l’opération, ouvrir le réglage proposé et autoriser **Installer des applications inconnues** pour le gestionnaire de fichiers utilisé.
5. Revenir à l’installation et appuyer sur **Installer**.
6. Après installation, désactiver de nouveau l’autorisation des sources inconnues si elle n’est plus nécessaire.

L’application n’a pas besoin d’Internet après installation.

## Mettre à jour plus tard

Installer le nouvel APK par-dessus l’ancien sans désinstaller l’application. La mise à jour doit conserver l’identifiant `com.quizcodecima.app` et être signée avec la clé de cette V1. Une désinstallation préalable effacerait la progression locale.

## Vérifier le fichier

- taille : 51 832 149 octets ;
- SHA-256 : `D19D3F1AB3C4D5333BBE2DE6305AFFAC8B61DEBC4705D52696A8013BF967373B` ;
- nom système : Quiz Code CIMA ;
- version : 1.1.0 (code 2) ;
- package : `com.quizcodecima.app`.

Sous PowerShell :

```powershell
Get-FileHash -Algorithm SHA256 .\Quiz-Code-CIMA-v1.1.0.apk
```

## Problèmes fréquents

- **Application non installée** : vérifier qu’une ancienne version portant le même package mais signée avec une autre clé n’est pas déjà installée.
- **Fichier endommagé** : recalculer le SHA-256 et le comparer à la valeur ci-dessus.
- **Android trop ancien** : la V1 nécessite Android 7.0 ou plus récent.
- **Progression perdue** : la progression est locale ; elle est supprimée lors de la désinstallation ou de l’effacement des données de l’application.
