# Légendes des captures d'écran

Les captures se trouvent dans `captures/`, nommées `fig-NN-description.png`. Elles suivent l'ordre chronologique de l'audit (12 au 15 décembre 2026). Les horodatages affichés sont en UTC.

## État initial et preuves

| Fichier | Légende |
|---|---|
| `fig-01-etat-systeme-temps.png` | Ubuntu 24.04.5 LTS, noyau `6.8.0-155-generic`, horloge synchronisée par NTP (`ntp.ubuntu.com`), fuseau `Etc/UTC` |
| `fig-02-versions-outils.png` | Versions d'AIDE 0.18.6, auditd 3.1.2 et Lynis 3.0.9 installées depuis les dépôts Ubuntu |
| `fig-03-auditd-etat-initial.png` | auditd actif (`enabled 1`), aucune règle (`No rules`), `loginuid_immutable 0 unlocked` |
| `fig-04-droits-regles-et-journal-audit.png` | `/etc/audit/rules.d` refusé sans sudo ; `audit.log` en `0640 root:adm`, lisible par le compte administrateur |

## Test 36 — Rapport Lynis initial

| Fichier | Légende |
|---|---|
| `fig-05-lynis-initial-synthese.png` | Premier passage Lynis avant toute correction : indice 63, 262 tests |
| `fig-06-lynis-initial-archive.png` | Archive du rapport initial : 5 fichiers en lecture seule (`0400 root`) avec empreintes SHA-256 |

## Test 36 — Correction FIRE-4512 (pare-feu)

| Fichier | Légende |
|---|---|
| `fig-07-ufw-actif.png` | UFW actif : entrant refusé par défaut, 22/tcp autorisé depuis `192.168.2.0/24`, règle présente dans nftables |
| `fig-08-port22-autorise.png` | PowerShell : `Test-NetConnection` vers le port 22, `TcpTestSucceeded : True` |

## Test 34 — Référence AIDE de laboratoire

| Fichier | Légende |
|---|---|
| `fig-09-aide-verification-configuration.png` | Vérification de la configuration dédiée `/etc/aide/aide-efm.conf` : code 0 |
| `fig-10-aide-initialisation.png` | Initialisation de la référence de labo (2 entrées), puis activation de `aide.db` |
| `fig-11-aide-copie-figee.png` | Copie figée de la référence : empreinte identique à la base active (`a03c0136…00cd`) |
| `fig-12-aide-controle-initial.png` | Contrôle initial : aucune différence |
| `fig-13-aide-controle-initial-droits.png` | Contrôle initial et droits : base `0600` dans un répertoire `0700`, configuration `0600` |
| `fig-14-aide-code0-avant-modification.png` | Contrôle juste avant la modification : `check code=0` |

## Tests 34 et 35 — Modification unique et détection

| Fichier | Légende |
|---|---|
| `fig-15-auditd-regle-apres-redemarrage.png` | Règle `efm_demo` chargée après redémarrage, UFW actif, `loginuid=1000` |
| `fig-16-aide-detection-code4.png` | Après la modification : 1 entrée modifiée (`f > ... mc..H`), `check code=4` |
| `fig-17-aide-detection-detail.png` | Détail AIDE : taille 87 → 104, mtime, ctime, SHA-512 ; référence inchangée |
| `fig-18-ausearch-interprete-1.png` | Événements `efm_demo` interprétés : chargements de la règle (manuel, puis au démarrage avec `auid=unset`) |
| `fig-19-ausearch-interprete-2.png` | Événement n° 289 : `openat` en ajout, `success=yes`, `auid=oussama`, `euid=root`, `comm=tee` |
| `fig-20-sudo-user-cmd.png` | Événement `USER_CMD` n° 286 : commande `sudo tee -a /etc/efm-audit/demo.conf`, 4 ms avant l'écriture |

## Contrôles du sujet

| Fichier | Légende |
|---|---|
| `fig-21-couverture-auditd.png` | 15 règles chargées et `loginuid_immutable 1 locked` |
| `fig-22-tentative-refusee-tracee.png` | Écriture refusée au compte sans privilège et tracée : `success=no exit=EACCES`, `uid=efm-user`, `auid=oussama` |
| `fig-23-planification-aide.png` | Minuteur `dailyaidecheck` (quotidien, 01:50 + jusqu'à 2 h), base système vide, échecs du service |
| `fig-24-test-cles-auditd.png` | Chaque clé de couverture déclenchée par une action réelle (`success=yes`, `auid=oussama`) |

## Test 36 — Correction FINT-4316 (contrôle AIDE quotidien)

| Fichier | Légende |
|---|---|
| `fig-25-aide-base-systeme.png` | Base AIDE système créée par `aideinit` (`/var/lib/aide/aide.db`) |
| `fig-26-aide-quotidien-succes.png` | Contrôle quotidien exécuté : `status=0/SUCCESS`, rapport `/var/log/aide/aide.log` |

## Test 36 — Vérification du blocage

| Fichier | Légende |
|---|---|
| `fig-27-port80-refuse.png` | PowerShell : port 80 non autorisé, `TcpTestSucceeded : False` |
| `fig-28-ufw-block-journalise.png` | Paquet bloqué et journalisé : `[UFW BLOCK] SRC=192.168.2.1 DPT=80` |

## Test 36 — Passages Lynis 2 et 3

| Fichier | Légende |
|---|---|
| `fig-29-lynis-passage2-synthese-1.png` | Deuxième passage Lynis après corrections (partie 1) |
| `fig-30-lynis-passage2-synthese-2.png` | Deuxième passage Lynis après corrections (partie 2) : indice 60 |
| `fig-31-lynis-diff-1-2-verification.png` | Comparaison des passages 1 et 2 et vérification directe des réglages corrigés |
| `fig-32-lynis-passage3-synthese.png` | Troisième passage Lynis après mise à jour de `sudo` : indice 65 |
| `fig-33-lynis-diff-2-3.png` | Disparition de PKGS-7392 entre les passages 2 et 3 |
| `fig-34-lynis-bilan-initial-final.png` | Bilan Lynis initial → final : 63 → 65, écarts disparus et apparus |

## Méthode

| Fichier | Légende |
|---|---|
| `fig-35-snapshots-vmware.png` | Gestionnaire de snapshots VMware : points de retour arrière de l'audit |

## Captures complémentaires conseillées

| Fichier | Légende | Commande |
|---|---|---|
| `fig-36-compte-ordinaire.png` | Compte sans privilège : 11 tests sur 11 refusés | `sudo cat /var/local/efm-audit/preuves/controle-compte-ordinaire/resultats.txt` |
| `fig-37-groupe-adm.png` | Constat C1 : lecture des journaux sans sudo par le compte membre de `adm` | Sortie du script `23-constat-C1-groupe-adm.sh` |

Avant publication, vérifier sur chaque capture qu'aucun mot de passe, jeton ni information personnelle étrangère au projet n'apparaît.
