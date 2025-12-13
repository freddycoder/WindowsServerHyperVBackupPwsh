# Windows Server Hyper-V Backup - PowerShell Script

Ce dépôt contient un script PowerShell conçu pour automatiser la sauvegarde des machines virtuelles Hyper-V sur un serveur Windows. Le script effectue des sauvegardes complètes, gère la rétention des anciennes sauvegardes et envoie des notifications par e-mail en cas de succès ou d’échec.

## Prérequis

- Windows Server avec le rôle Hyper-V installé.
- PowerShell 5.1 ou supérieur.
- Accès administrateur sur le serveur Hyper-V.
- Serveur SMTP pour l’envoi des notifications par e-mail.
- Un emplacement de stockage pour les sauvegardes (disque local, NAS, etc.).
- Permissions suffisantes pour accéder aux machines virtuelles et au stockage de sauvegarde.
- Module PowerShell Hyper-V (généralement inclus avec Windows Server).
- Configuration de l’exécution des scripts PowerShell (Set-ExecutionPolicy).

## Tâche planifiée pour exécuter le script de sauvegarde

✅ Étapes pour créer la tâche planifiée
Ouvrir le Planificateur de tâches

- Menu Démarrer → 
  - tapez Planificateur de tâches → 
  - ouvrez-le.
  - Créer une nouvelle tâche

Cliquez sur Créer une tâche (pas « Créer une tâche basique » pour plus d’options).
- Donnez un nom clair, par exemple : Sauvegarde Complète.
- onfigurer l’exécution avec privilèges élevés

#### Onglet Général :
Cochez Exécuter avec les privilèges les plus élevés.
Choisissez Exécuter que l’utilisateur est connecté ou non (utile pour les scripts nocturnes).
Définir le déclencheur

#### Onglet Déclencheurs
- Nouveau :
  - Choisissez la fréquence (quotidienne, hebdomadaire).
  - Exemple : tous les jours à 23h00.
  - Définir l’action

#### Onglet Actions
- Nouveau :
  - Action : Démarrer un programme.
  - Programme/script : powershell.exe
  - Ajouter des arguments :
    -ExecutionPolicy Bypass -File "C:\WindowsServerHyperVBackupPwsh\backup.ps1"
> (Remplacez le chemin par celui de votre script.)
Conditions et paramètres

#### Onglet Conditions :
décochez « Démarrer uniquement si l’ordinateur est sur secteur » si nécessaire.

#### Onglet Paramètres :
cochez « Exécuter la tâche dès que possible après un émarrage planifié manqué ».
Enregistrer et entrer les identifiants

Cliquez OK → entrez les identifiants administrateur.