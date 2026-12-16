# EFM Audit - Projet 12 : copie et renommage des captures (PowerShell, Windows).
# Les originaux, numerotes de 1 a 35 ("1- ...", "35- ..."), restent intacts dans le dossier source.
param(
  [string]$Source      = "D:\EFM Audit Projet\Screen Projet12",
  [string]$Destination = "D:\EFM Audit Projet\efm-audit-projet12\captures"
)
$noms = @{
  1='fig-01-etat-systeme-temps';             2='fig-02-versions-outils'
  3='fig-03-auditd-etat-initial';            4='fig-04-droits-regles-et-journal-audit'
  5='fig-05-lynis-initial-synthese';         6='fig-06-lynis-initial-archive'
  7='fig-07-ufw-actif';                      8='fig-08-port22-autorise'
  9='fig-09-aide-verification-configuration'; 10='fig-10-aide-initialisation'
  11='fig-11-aide-copie-figee';              12='fig-12-aide-controle-initial'
  13='fig-13-aide-controle-initial-droits';  14='fig-14-aide-code0-avant-modification'
  15='fig-15-auditd-regle-apres-redemarrage'; 16='fig-16-aide-detection-code4'
  17='fig-17-aide-detection-detail';         18='fig-18-ausearch-interprete-1'
  19='fig-19-ausearch-interprete-2';         20='fig-20-sudo-user-cmd'
  21='fig-21-couverture-auditd';             22='fig-22-tentative-refusee-tracee'
  23='fig-23-planification-aide';            24='fig-24-test-cles-auditd'
  25='fig-25-aide-base-systeme';             26='fig-26-aide-quotidien-succes'
  27='fig-27-port80-refuse';                 28='fig-28-ufw-block-journalise'
  29='fig-29-lynis-passage2-synthese-1';     30='fig-30-lynis-passage2-synthese-2'
  31='fig-31-lynis-diff-1-2-verification';   32='fig-32-lynis-passage3-synthese'
  33='fig-33-lynis-diff-2-3';                34='fig-34-lynis-bilan-initial-final'
  35='fig-35-snapshots-vmware'
}

# 1) Lecture et controle des originaux : un seul fichier par numero
$fichiers = Get-ChildItem -LiteralPath $Source -File | Where-Object { $_.Extension -match '^\.(png|jpe?g)$' }
$parNumero = @{}
foreach ($f in $fichiers) {
  if ($f.BaseName -match '^\s*(\d+)\s*-') {
    $n = [int]$Matches[1]
    if ($parNumero.ContainsKey($n)) { Write-Error "Numero $n en double : '$($parNumero[$n].Name)' et '$($f.Name)'. Corriger puis relancer."; exit 1 }
    $parNumero[$n] = $f
  } else { Write-Warning "Nom non reconnu (ignore) : $($f.Name)" }
}
$manquants = $noms.Keys | Where-Object { -not $parNumero.ContainsKey($_) } | Sort-Object
if ($manquants) { Write-Warning "Numeros absents du dossier source : $($manquants -join ', ')" }

# 2) Suppression des anciennes copies fig-01 a fig-35 (pas fig-36, fig-37 ajoutees a la main)
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
Get-ChildItem -LiteralPath $Destination -File |
  Where-Object { $_.BaseName -match '^fig-(\d{2})-' -and [int]$Matches[1] -le 35 } |
  Remove-Item -Force

# 3) Copie avec le nom final ; tableau de correspondance pour controle visuel
$copies = 0
foreach ($n in ($parNumero.Keys | Sort-Object)) {
  $f = $parNumero[$n]
  if (-not $noms.ContainsKey($n)) { Write-Warning "Numero sans legende : $($f.Name)"; continue }
  $cible = $noms[$n] + $f.Extension.ToLower()
  Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $Destination $cible) -Force
  [pscustomobject]@{ Original = $f.Name; Copie = $cible }
  $copies++
}
Write-Host "$copies capture(s) copiee(s) dans $Destination (attendu : 35)"
