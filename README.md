# Projet 12 — Audit d'intégrité et de traçabilité Linux avec AIDE, auditd et Lynis

**EFM — Audit de sécurité** · Réalisation individuelle · Auteur : [IToussama](https://github.com/IToussama) · Décembre 2026
Dépôt : <https://github.com/IToussama/efm-audit-projet12>

Ce dépôt rassemble les éléments techniques du projet 12 : configurations, scripts, extraits de preuves et captures d'écran. Il accompagne le rapport d'audit individuel.

> **Preuves brutes.** Les journaux et rapports complets restent sur la VM auditée, dans `/var/local/efm-audit/preuves` (répertoire `0700 root`, fichiers `0400`, un fichier `SHA256SUMS` par dossier). Ce dépôt n'en publie que des **extraits relus**. Les empreintes SHA-256 publiées dans [`docs/integrite-preuves.md`](docs/integrite-preuves.md) permettent de vérifier que les preuves brutes n'ont pas été modifiées depuis leur collecte.

---

## 1. Finalité et périmètre

**Finalité :** évaluer la capacité d'un système Linux à détecter les modifications non autorisées, à tracer les événements sensibles et à révéler ses faiblesses de configuration.

**Périmètre :** fichiers critiques, base AIDE, règles auditd, journaux système, configuration de sécurité et résultats Lynis, sur une VM de laboratoire dédiée.

| Test du sujet | Réalisation |
|---|---|
| 34 — Modifier un fichier surveillé et vérifier la détection AIDE | Fichier de laboratoire `/etc/efm-audit/demo.conf`, configuration et base AIDE dédiées |
| 35 — Action administrative contrôlée et événement auditd | **Même modification** que le test 34, faite avec `sudo` depuis la session nominative |
| 36 — Lynis, traitement d'écarts, comparaison | 3 passages identiques ; 4 écarts traités et vérifiés directement |

## 2. Environnement et architecture

| Élément | Valeur observée |
|---|---|
| Hyperviseur | VMware Workstation Pro 17 sur Windows |
| Système audité | Ubuntu Server 24.04.5 LTS, noyau `6.8.0-155-generic`, hôte `uball` |
| Réseau | VMnet8 (NAT) `192.168.2.0/24` ; hôte Windows `192.168.2.1` ; VM `192.168.2.198` (DHCP) |
| Temps | Fuseau `Etc/UTC`, synchronisé par NTP (`ntp.ubuntu.com`) |
| Outils (dépôts Ubuntu) | `aide`/`aide-common 0.18.6-2ubuntu0.1`, `auditd 1:3.1.2-2.1ubuntu0.1`, `lynis 3.0.9-1`, `ufw 0.36.2-6` |
| Retour arrière | Snapshots VMware `00-etat-initial`, `01-avant-corrections-et-tests`, `02-avant-mises-a-jour`, `03-fin-partie-technique` |

```
Poste Windows — VMware Workstation Pro 17
  │  VMnet8 (NAT) 192.168.2.0/24 — hôte : 192.168.2.1
  ▼
VM Ubuntu Server 24.04.5 LTS « uball » — 192.168.2.198
  ├─ UFW     : entrant refusé par défaut, 22/tcp autorisé depuis 192.168.2.0/24, journalisation « low »
  ├─ AIDE    : base de labo /var/lib/aide-efm (test 34) + base système /var/lib/aide (contrôle quotidien)
  ├─ auditd  : 15 règles persistantes + auid verrouillé (loginuid_immutable)
  ├─ Lynis   : 3 passages, même commande : lynis audit system --quick --no-colors
  └─ Preuves : /var/local/efm-audit/preuves (0700 root, fichiers 0400, SHA256SUMS)
```

## 3. Méthode

1. **État initial** documenté et snapshot VMware avant toute modification.
2. **Rapport Lynis initial archivé** avant toute correction.
3. **Tests 34 et 35 sur un seul événement** : fichier créé avant la référence AIDE, règle auditd chargée et vérifiée (y compris après redémarrage) avant la modification.
4. **Contrôles du sujet** : couverture auditd, horodatage, rotation, conservation, droits d'accès, compte ordinaire, fréquence de vérification AIDE.
5. **Traitement d'écarts Lynis** : identifiant, risque, correction, retour arrière, vérification directe du réglage, puis nouveau passage Lynis dans les mêmes conditions.
6. **Gestion des preuves** : chaque dossier est figé en lecture seule avec ses empreintes SHA-256 ; l'empreinte de chaque `SHA256SUMS` est conservée hors de la VM.

Pour chaque résultat, le rapport distingue l'**attendu**, l'**observé** et ce qui **reste à vérifier**.

## 4. Résultats

### Test 34 — Détection AIDE

| Étape | Observé |
|---|---|
| Fichier de laboratoire | Créé le 13/12 à 17:19:26 UTC — 87 octets, inode `396076`, `0644 root:root` |
| Configuration dédiée | `/etc/aide/aide-efm.conf` (`0600`) — `--config-check` : code `0` |
| Référence | `/var/lib/aide-efm/aide.db` (`0600`, répertoire `0700`), 2 entrées ; copie figée identique (`a03c0136…00cd`) |
| Contrôles avant modification | Aucune différence, code `0` (13/12 17:33 et 14/12 13:03) |
| Modification | 14/12 à 14:48:44.875 UTC : `echo 'mode=maintenance' \| sudo tee -a /etc/efm-audit/demo.conf` |
| Contrôle après modification | 1 entrée modifiée : `f > ... mc..H` — taille 87 → 104, mtime, ctime, SHA-512 ; inode inchangé ; **code `4`** |
| Référence préservée | Empreinte toujours `a03c0136…00cd` après la comparaison |

Codes de retour AIDE : `0` aucune différence ; sinon somme de `1` (ajout), `2` (suppression), `4` (modification).

### Test 35 — Traçabilité auditd

Règle persistante `/etc/audit/rules.d/50-efm-demo.rules` : `-w /etc/efm-audit/demo.conf -p wa -k efm_demo`.
Persistance prouvée par l'événement `CONFIG_CHANGE` n° 36 : chargement **au démarrage** (`auid=unset`) le 14/12 à 14:19:20, 2 s après le démarrage du noyau.

Événement n° 289 (`msg=audit(1797259724.875:289)`) :

| Champ | Valeur | Interprétation |
|---|---|---|
| Horodatage | `1797259724.875` | 14/12/2026 14:48:44.875 UTC, identique au `ctime` relevé par `stat` et à AIDE |
| Appel système | `openat`, `O_WRONLY\|O_CREAT\|O_APPEND` | Ouverture en écriture en mode ajout |
| Chemin | `/etc/efm-audit/demo.conf`, inode `396076` | Fichier modifié sur place |
| Résultat | `success=yes exit=3` | Réussite (descripteur n° 3) |
| `auid` | `1000` (`oussama`), `ses=3` | Compte de **connexion**, conservé à travers sudo |
| `uid` / `euid` | `0` / `0` (`root`) | Identité **effective** de l'écriture |
| Processus | `tee`, `cwd=/home/oussama`, `key=efm_demo` | — |

Corrélation : l'événement `USER_CMD` n° 286, émis **4 ms avant**, enregistre la commande `sudo tee -a /etc/efm-audit/demo.conf` lancée par `oussama`. L'écart `terminal=pts/0` / `tty=pts1` s'explique par `Defaults use_pty` (`/etc/sudoers:15`).
Complément : une tentative d'écriture par un compte sans privilège a été **refusée et tracée** (`success=no exit=EACCES`, `uid=efm-user`, `auid=oussama`).

### Test 36 — Lynis

| Passage | Date (UTC) | Tests | Indice | Avertissements |
|---|---|---|---|---|
| 1 — initial | 12/12 18:45 | 262 | **63** | FIRE-4512, FINT-4316 |
| 2 — après corrections | 15/12 12:38 | 262 | **60** | PKGS-7392 (nouveau) |
| 3 — après mises à jour | 15/12 16:10 | 262 | **65** | aucun |

| Écart | Risque | Correction | Retour arrière | Vérification directe |
|---|---|---|---|---|
| **FIRE-4512** | Aucun filtrage ; SSH exposé sur toutes les interfaces | UFW : entrant refusé, 22/tcp depuis `192.168.2.0/24` | `ufw disable` puis `ufw --force reset` | `Status: active` ; port 22 joignable, port 80 bloqué et journalisé (`[UFW BLOCK] SRC=192.168.2.1 DPT=80`) |
| **FINT-4316** | Aucune base système : le contrôle quotidien échouait (13, 14 et 15/12) | `aideinit` puis exécution de `dailyaidecheck` | Suppression de `/var/lib/aide/aide.db` | Service `status=0/SUCCESS`, rapport `/var/log/aide/aide.log` |
| **ACCT-9630** | auditd actif sans règle | Règles des tests 35 et de couverture | Suppression des fichiers `rules.d`, `augenrules --load` | 15 règles chargées |
| **PKGS-7392** | `sudo` vulnérable (CVE-2026-150135, CVE-2026-149763) | `sudo` 1.9.15p5-3ubuntu5.24.04.4 → .5 (`noble-security`) | Snapshot `02-avant-mises-a-jour` | Version installée, plus aucune mise à jour en attente |

La baisse temporaire de l'indice (63 → 60) vient d'écarts **nouveaux** (paquet vulnérable publié entre-temps, test pare-feu supplémentaire, compte de test verrouillé). L'indice Lynis est relatif : chaque correction est prouvée par la vérification directe du réglage.

### Contrôles du sujet

| Contrôle | Résultat observé |
|---|---|
| Protection de la référence AIDE | Bases et configurations lisibles par root seulement ; copie figée de la référence de labo ; la base système surveille aussi le dossier de preuves |
| Fréquence de vérification AIDE | `dailyaidecheck.timer` : chaque jour à 01:50 (+ jusqu'à 2 h aléatoires), `Persistent=true`. En échec jusqu'à la correction FINT-4316, puis fonctionnel ; rapport local uniquement (aucun outil de messagerie) |
| Couverture auditd | 15 règles : fichier de labo, identité, `sudoers`, élévation (`euid≠uid`), configuration audit/AIDE/SSH, base AIDE, intervention humaine sur `/var/log/audit`. **Chaque règle a produit au moins un événement réel** |
| Horodatage | UTC partout, synchronisation NTP ; rsyslog au format ISO 8601 à la microseconde ; auditd à la milliseconde ; concordance auditd / `stat` / AIDE |
| Rotation et conservation | auditd : 5 × 8 Mo, `ROTATE` ; rsyslog : hebdomadaire × 4, compressé ; journald persistant (31,1 Mo) sans limite explicite |
| Droits sur les journaux | `audit.log` `0640 root:adm` ; `syslog`/`auth.log` `0640 syslog:adm`. Le groupe `adm` (compte administrateur) lit les traces ; le compte ordinaire est refusé partout |
| Compte ordinaire | 16 tests sur 16 refusés (écriture du fichier surveillé, lecture et écriture des journaux, preuves, bases et configurations AIDE, règles auditd, sudo) |
| Preuves | 0 fichier non verrouillé ; empreintes de tous les dossiers conservées hors de la VM |

Constats détaillés et recommandations : [`docs/constats-recommandations.md`](docs/constats-recommandations.md).

## 5. Limites

- Les preuves brutes sont conservées **sur la VM auditée** : un compte disposant de `sudo` peut les modifier. Les empreintes conservées hors de la VM permettent de le détecter, pas de l'empêcher.
- **Aucun export distant** des journaux (aucun module auditd, aucune règle rsyslog d'envoi).
- Lynis 3.0.9 (version Ubuntu) est plus ancien que la version de l'éditeur ; son indice est relatif.
- Les événements enregistrés pendant les 2 min 14 s précédant la première synchronisation NTP reposent sur l'horloge fournie par VMware.
- Les tests du compte ordinaire ont été exécutés via `sudo -u efm-user` (compte verrouillé, sans connexion directe) : leur `auid` reste celui de l'administrateur.
- La configuration AIDE de laboratoire n'inclut pas les attributs `acl`, `xattrs` et `caps` (changements détectés par `ctime`, sans être caractérisés).
- AUTH-9284 (compte de test verrouillé) a été traité par suppression du compte, vérifiée par `id`, sans quatrième passage Lynis.

## 6. Contenu du dépôt

```
config/              Configurations réellement déployées (AIDE de labo, règles auditd, auditd.conf, état UFW)
scripts/             Scripts reprenant les commandes exécutées (reproduction sur un snapshot neuf)
preuves-extraits/    Extraits relus des preuves brutes, classés par test et par contrôle
captures/            Captures d'écran légendées (voir docs/legendes-captures.md)
docs/                Constats et recommandations, légendes, intégrité des preuves
```

> Les scripts `10` à `32` **modifient le système** : ils ont déjà été exécutés sur la VM auditée et ne doivent être relancés que sur un snapshot antérieur aux tests. Seuls `23` (lecture) et `90` (extraction) sont sans effet sur la configuration.
