# Variables
$BackupDestination = "\\<ip-or-name>\<shared-folder>" # Dossier de destination des sauvegardes, normalement un lecteur réseau
$VMNames = @("VM1", "VM2", "VM3")
$Date = (Get-Date -Format "yyyy-MM-dd_HH-mm")
$BackupFolder = Join-Path $BackupDestination "Backup_$Date"
$RetentionDays = 7
$LogFile = Join-Path $BackupDestination "BackupLog.txt"

# Paramètres pour la notification
$SMTPServer = "smtp.votre-serveur.com"
$SMTPPort = 587
$From = "backup@votre-domaine.com"
$To = "admin@votre-domaine.com"
$Subject = "Rapport de sauvegarde Hyper-V"
$User = "admin@votre-domaine.com" # Ou un utilisateur du domaine
$PWord = ConvertTo-SecureString "votre-mot-de-passe" -AsPlainText -Force
$credentialParams = @{
    TypeName = 'System.Management.Automation.PSCredential'
    ArgumentList = $User, $PWord
}
$Credential = New-Object @credentialParams

# Fonction pour écrire dans le log
function Write-Log {
    param([string]$Message)
    $timestamp = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
    Add-Content -Path $LogFile -Value "$timestamp - $Message"
}

# Début du processus
Write-Log "=== Début de la sauvegarde $Date ==="

# Créer le dossier de sauvegarde
New-Item -ItemType Directory -Path $BackupFolder -Force
Write-Log "Dossier de sauvegarde créé : $BackupFolder"

# --- Rotation des sauvegardes ---
Write-Log "Suppression des sauvegardes plus anciennes que $RetentionDays jours..."
Get-ChildItem -Path $BackupDestination -Directory |
    Where-Object { $_.CreationTime -lt (Get-Date).AddDays(-$RetentionDays) } |
    ForEach-Object {
        Write-Log "Suppression : $($_.FullName)"
        Remove-Item -Recurse -Force $_.FullName
    }

# --- Sauvegarde des VM avec compression ---
foreach ($VM in $VMNames) {
    try {
        Write-Log "Création d'un checkpoint pour $VM"
        Checkpoint-VM -Name $VM -SnapshotName "Backup_$Date"

        Write-Log "Exportation de la VM $VM"
        $ExportPath = Join-Path $BackupFolder $VM
        Export-VM -Name $VM -Path $ExportPath

        Write-Log "Compression de la VM $VM"
        $ZipFile = "$ExportPath.zip"
        Compress-Archive -Path $ExportPath -DestinationPath $ZipFile -Force

        Remove-Item -Path $ExportPath -Recurse -Force
        Write-Log "VM $VM sauvegardée et compressée avec succès"
    }
    catch {
        Write-Log "Erreur lors de la sauvegarde de $VM : $_"
    }
}

# --- Sauvegarde du serveur hôte ---
Write-Log "Sauvegarde du serveur hôte en cours..."
wbadmin start backup `
    -backupTarget:$BackupDestination `
    -include:C: `
    -allCritical `
    -quiet
Write-Log "Sauvegarde du serveur terminée"

# --- Notification par courriel ---
$Body = "La sauvegarde du serveur et des VM est terminée avec succès le $Date.`nDossier: $BackupFolder"
try {
    Send-MailMessage -From $From -To $To -Subject $Subject -Body $Body `
        -SmtpServer $SMTPServer -Port $SMTPPort -UseSsl -Credential $Credential
    Write-Log "Notification envoyée à $To"
}
catch {
    Write-Log "Erreur lors de l'envoi du courriel : $_"
}

Write-Log "=== Fin de la sauvegarde $Date ==="