# Constats et recommandations

Chaque constat est relié à une preuve identifiable (fichier de `preuves-extraits/` ou capture), à un risque, à une recommandation et, si elle a été appliquée, à son résultat de vérification.

## 1. Registre des constats

| ID | Constat observé | Preuve | Risque | Recommandation | État |
|---|---|---|---|---|---|
| C1 | Le groupe `adm` lit `audit.log`, le journal journald, `syslog`, `auth.log` et `aide.log` ; le compte administrateur `oussama` en est membre | `controles/journaux/observations.txt` (`log_group = adm`, droits) ; `controles/groupe-adm/resultats.txt` | Confidentialité : un attaquant contrôlant la session voit ce qui est surveillé. Aucune altération possible (écriture refusée) | `log_group = root` dans `auditd.conf`, ou retrait de `adm` pour les comptes qui n'en ont pas besoin | Recommandation |
| C2 | Conservation auditd limitée à environ 40 Mo (5 × 8 Mo, `ROTATE`) ; rsyslog environ 4 semaines ; journald sans durée maximale | `controles/journaux/observations.txt` | Perte de traces anciennes ; durée non alignée sur une politique | `max_log_file_action = keep_logs` avec archivage, durées fixées par une politique de journalisation, export distant | Recommandation |
| C3 | Espace disque : `space_left_action = SYSLOG`, puis `SUSPEND` ; journaux sur le même volume que `/` (FILE-6310) ; aucun outil de messagerie | `controles/journaux/observations.txt` ; Lynis FILE-6310 | Audit interrompu sans alerte forte si le disque se remplit | Volume dédié à `/var/log/audit`, action `exec` vers la supervision, `single` ou `halt` selon la criticité | Recommandation |
| C4 | auditd actif sans aucune règle (ACCT-9630) | `test35-auditd/`, Lynis passage 1 | Aucune modification de fichier tracée | Règles persistantes ciblées | **Corrigé** : 15 règles, toutes déclenchées |
| C5 | Aucun filtrage réseau, SSH sur toutes les interfaces (FIRE-4512) | `test36-FIRE-4512/avant.txt` | Exposition complète | UFW, entrant refusé par défaut | **Corrigé** : 22 autorisé, 80 bloqué et journalisé |
| C6 | Configuration SSH par défaut (SSH-7408, 9 options) | Lynis passages 1 à 3 | Surface d'attaque SSH plus large que nécessaire | Fichier dans `sshd_config.d/` : `MaxAuthTries 3`, `X11Forwarding no`, `AllowTcpForwarding no`, `AllowAgentForwarding no`, `LogLevel VERBOSE` | Recommandation |
| C7 | `loginuid_immutable 0 unlocked` | Sortie `auditctl -s` (fig-03, fig-21) | Un processus privilégié peut modifier son `auid` | `--loginuid-immutable` | **Corrigé** : `1 locked` |
| C8 | Contrôle AIDE quotidien en échec faute de base système (FINT-4316) | `controles/journaux/observations.txt` (section 5) ; `test36-FINT-4316/` | Aucune vérification d'intégrité effective | `aideinit`, puis contrôle du service | **Corrigé** : `status=0/SUCCESS` |
| C9 | `sudo` vulnérable (PKGS-7392) | `test36-PKGS-7392/` | Vulnérabilités connues dans le composant d'élévation de privilèges | Mises à jour de sécurité régulières (`unattended-upgrades`) | **Corrigé** : version `…24.04.5` |
| L1 | Preuves et journaux uniquement sur la VM (LOGG-2154) | `controles/journaux/observations.txt` (aucun module, aucun envoi rsyslog) | Un administrateur compromis peut effacer ses traces | Envoi en temps réel vers un serveur de journalisation distant | Limite documentée |

### Précision sur C9

Le journal des modifications officiel de `sudo 1.9.15p5-3ubuntu5.24.04.5` mentionne CVE-2026-150135 et CVE-2026-149763 : déréférencements de pointeur nul dans `sudo_logsrvd`. Aucun service `sudo_logsrvd` n'écoutait sur la VM (voir la liste des ports en écoute dans le rapport). L'exposition réelle était donc faible ; la mise à jour reste justifiée par la politique de correctifs.

## 2. Tri des écarts Lynis initiaux

| Catégorie | Identifiants | Justification |
|---|---|---|
| Corrigés | FIRE-4512, FINT-4316, ACCT-9630, PKGS-7392 | Voir le registre |
| Faux positif | FINT-4402 | La configuration système utilise `Checksums = H`, qui inclut SHA-256 et SHA-512 ; Lynis cherche les chaînes littérales |
| Effet de contexte | LOGG-2190 | Disparu après le redémarrage, sans correction |
| Applicables, recommandés | SSH-7408, AUTH-9328 (umask `022`), KRNL-5820, KRNL-6000, NETW-3200, AUTH-9229/9230/9262/9282/9286, BOOT-5122, PKGS-7370 (debsums, complémentaire d'AIDE), LOGG-2154, FILE-6310 | Constats réels, non traités dans le temps imparti |
| Contextuels | LYNIS (version), DEB-0810 (outil propre à Debian), USB-1000 (VM), NAME-4028, HRDN-7230, TOOL-5002, ACCT-9622/9626, BANN-7126/7130, DEB-0280/0811/0880, PKGS-7394, BOOT-5264, FILE-7524 | Sans enjeu direct pour une VM de laboratoire, ou à arbitrer selon la politique |
| Apparus | FIRE-4513 ; AUTH-9284 | Test exécuté seulement quand un pare-feu est actif ; compte de test verrouillé, supprimé ensuite |

### Détail SSH-7408

| Option | Valeur suggérée | Classement |
|---|---|---|
| `MaxAuthTries` | 6 → 3 | Applicable |
| `X11Forwarding` | yes → no | Applicable |
| `AllowTcpForwarding` | yes → no | Applicable |
| `AllowAgentForwarding` | yes → no | Applicable |
| `LogLevel` | INFO → VERBOSE | Applicable (traçabilité) |
| `ClientAliveCountMax` | 3 → 2 | Mineur |
| `MaxSessions` | 10 → 2 | Contextuel |
| `TCPKeepAlive` | yes → no | Contextuel |
| `Port` | 22 → autre | Contextuel (sécurité par l'obscurité) |

## 3. Autres recommandations

- **Règles auditd immuables** (`-e 2`) en production, une fois les règles stabilisées (toute modification exige alors un redémarrage).
- **Configuration AIDE** : ajouter `acl`, `xattrs`, `caps` et `ftype` au groupe de labo ; réduire le bruit de la configuration système ; valider les changements avant de mettre à jour la référence (`COPYNEWDB=no` conservé).
- **Référence AIDE hors ligne** : copie de la base et de son empreinte sur un support en lecture seule ou un serveur distinct.
- **Écriture des journaux d'audit** : `flush = INCREMENTAL_ASYNC` avec `freq = 50` peut perdre jusqu'à 50 enregistrements en cas d'arrêt brutal ; à arbitrer selon la criticité.
